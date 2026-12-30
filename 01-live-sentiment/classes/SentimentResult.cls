/**
 * Strongly typed DTO returned to LWC and persisted on VoiceCall.
 */
public with sharing class SentimentResult {
    @AuraEnabled public String label;
    @AuraEnabled public Integer score;
    @AuraEnabled public String trend;
    @AuraEnabled public String reason;
    @AuraEnabled public String tip;
    @AuraEnabled public String source;
    @AuraEnabled public List<Integer> timeline;

    public static SentimentResult neutralFallback() {
        SentimentResult r = new SentimentResult();
        r.label = 'Neutral';
        r.score = 50;
        r.trend = 'steady';
        r.reason = 'Awaiting enough transcript context.';
        r.tip = '';
        r.source = 'fallback';
        r.timeline = new List<Integer>();
        return r;
    }
}
