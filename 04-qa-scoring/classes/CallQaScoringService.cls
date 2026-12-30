/**
 * Unified QA scoring service that routes HUMAN and AI_AGENT VoiceCall legs
 * to tailored Prompt Builder templates and persists one shared scorecard.
 */
public with sharing class CallQaScoringService {
    public enum HandlerType { HUMAN, AI_AGENT }

    public static QaScorecard scoreCall(Id voiceCallId, HandlerType handler, String transcript) {
        if (handler == null) {
            throw new IllegalArgumentException('HandlerType is required');
        }
        String templateName = resolveTemplate(handler);
        String raw = PromptGatewayRegistry.current().invoke(
            templateName,
            new Map<String, Object>{ 'Input:Transcript' => transcript }
        );

        QaScorecard card = QaScorecardParser.parse(raw);
        if (card.valid && voiceCallId != null) {
            persistScorecard(voiceCallId, handler, card);
        }
        return card;
    }

    @TestVisible
    private static String resolveTemplate(HandlerType handler) {
        switch on handler {
            when HUMAN    { return 'Voice_QA_Human_Rubric'; }
            when AI_AGENT { return 'Voice_QA_AI_Rubric'; }
            when else     { throw new IllegalArgumentException('Unsupported handler type: ' + handler); }
        }
    }

    private static void persistScorecard(Id voiceCallId, HandlerType handler, QaScorecard card) {
        VoiceCall vc = [
            SELECT Id, QA_Empathy__c, QA_Resolution__c, QA_Policy__c,
                   QA_Overall__c, QA_Coaching_Note__c, Handled_By__c
            FROM VoiceCall
            WHERE Id = :voiceCallId
            WITH USER_MODE
            LIMIT 1
        ];
        vc.QA_Empathy__c = card.empathyScore;
        vc.QA_Resolution__c = card.resolutionScore;
        vc.QA_Policy__c = card.policyScore;
        vc.QA_Overall__c = card.overallScore;
        vc.QA_Coaching_Note__c = card.coachingNote;
        vc.Handled_By__c = handler == HandlerType.HUMAN ? 'Human' : 'AI Agent';
        update as user vc;
    }
}
