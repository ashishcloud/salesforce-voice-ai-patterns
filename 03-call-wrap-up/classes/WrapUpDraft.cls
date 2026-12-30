/**
 * Editable human-in-the-loop call wrap-up draft returned by Prompt Builder
 * and confirmed by the rep before DML.
 */
public class WrapUpDraft {
    @AuraEnabled public String summary;
    @AuraEnabled public String issue;
    @AuraEnabled public String resolution;
    @AuraEnabled public Boolean isResolved;

    public static WrapUpDraft empty() {
        WrapUpDraft d = new WrapUpDraft();
        d.summary = '';
        d.issue = '';
        d.resolution = '';
        d.isResolved = false;
        return d;
    }
}
