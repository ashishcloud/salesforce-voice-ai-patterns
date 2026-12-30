/**
 * Thin AuraEnabled controller delegating straight to LiveSentimentService.
 */
public with sharing class LiveSentimentController {
    @AuraEnabled
    public static SentimentResult evaluateSentiment(
        Id voiceCallId,
        String recentTranscript,
        String templateName
    ) {
        try {
            return LiveSentimentService.evaluate(voiceCallId, recentTranscript, templateName);
        } catch (Exception ex) {
            throw new AuraHandledException('Unable to evaluate live sentiment: ' + ex.getMessage());
        }
    }
}
