/**
 * Structured one-glance suggestion returned by Live Agent Assist.
 */
public class AssistSuggestion {
    @AuraEnabled public String suggestedReply;
    @AuraEnabled public String nextAction;
    @AuraEnabled public String citationTitle;
    @AuraEnabled public String confidence;

    public static AssistSuggestion empty() {
        AssistSuggestion s = new AssistSuggestion();
        s.suggestedReply = '';
        s.nextAction = '';
        s.citationTitle = '';
        s.confidence = 'low';
        return s;
    }

    public Boolean isActionable() {
        return !String.isBlank(suggestedReply) && confidence != 'low';
    }
}
