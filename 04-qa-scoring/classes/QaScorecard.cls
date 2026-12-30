/**
 * Unified QA scorecard stored on VoiceCall for both human-handled
 * and AI-agent-handled call legs.
 */
public class QaScorecard {
    @AuraEnabled public Integer empathyScore;
    @AuraEnabled public Integer resolutionScore;
    @AuraEnabled public Integer policyScore;
    @AuraEnabled public Integer overallScore;
    @AuraEnabled public String coachingNote;
    @AuraEnabled public Boolean valid;

    public static QaScorecard invalidFallback() {
        QaScorecard card = new QaScorecard();
        card.empathyScore = null;
        card.resolutionScore = null;
        card.policyScore = null;
        card.overallScore = null;
        card.coachingNote = '';
        card.valid = false;
        return card;
    }
}
