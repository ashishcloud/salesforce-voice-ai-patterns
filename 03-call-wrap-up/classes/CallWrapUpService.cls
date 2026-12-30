/**
 * One-click human-in-the-loop Call Wrap-Up service.
 * Drafts structured fields via PromptGatewayRegistry, diffs before DML,
 * and atomically saves VoiceCall + linked Case status inside a Savepoint.
 */
public with sharing class CallWrapUpService {
    public static final String TEMPLATE_NAME = 'Voice_Call_Wrap_Up';

    @AuraEnabled
    public static WrapUpDraft draftWrapUp(String transcript) {
        if (String.isBlank(transcript)) {
            return WrapUpDraft.empty();
        }
        String raw = PromptGatewayRegistry.current().invoke(
            TEMPLATE_NAME,
            new Map<String, Object>{ 'Input:Transcript' => transcript }
        );
        return WrapUpParser.parse(raw);
    }

    @AuraEnabled
    public static WrapUpSaveResult saveAndSync(Id voiceCallId, WrapUpDraft draft) {
        if (voiceCallId == null || draft == null) {
            throw new IllegalArgumentException('voiceCallId and draft are required');
        }
        VoiceCall vc = [
            SELECT Id, Call_Summary__c, Issue_Category__c, Resolution_Notes__c, RelatedRecordId
            FROM VoiceCall
            WHERE Id = :voiceCallId
            WITH USER_MODE
            LIMIT 1
        ];

        Boolean changed = hasChanges(vc, draft);
        Savepoint sp = Database.setSavepoint();
        try {
            if (changed) {
                vc.Call_Summary__c = draft.summary;
                vc.Issue_Category__c = draft.issue;
                vc.Resolution_Notes__c = draft.resolution;
                update as user vc;
            }
            Boolean caseSynced = syncLinkedCase(vc.RelatedRecordId, draft.isResolved == true);
            return new WrapUpSaveResult(changed, caseSynced);
        } catch (Exception e) {
            Database.rollback(sp);
            throw e;
        }
    }

    @TestVisible
    private static Boolean hasChanges(VoiceCall vc, WrapUpDraft draft) {
        return vc.Call_Summary__c != draft.summary
            || vc.Issue_Category__c != draft.issue
            || vc.Resolution_Notes__c != draft.resolution;
    }

    @TestVisible
    private static Boolean syncLinkedCase(Id relatedId, Boolean isResolved) {
        if (relatedId == null || relatedId.getSObjectType() != Case.SObjectType) {
            return false;
        }
        Case c = [
            SELECT Id, Status
            FROM Case
            WHERE Id = :relatedId
            WITH USER_MODE
            LIMIT 1
        ];
        String targetStatus = isResolved ? 'Closed' : 'On Hold';
        if (c.Status == targetStatus) {
            return false;
        }
        c.Status = targetStatus;
        update as user c;
        return true;
    }
}
