/**
 * BLL service for debounced Live Call Sentiment refinement + capped sparkline persistence.
 * Uses WITH USER_MODE and update as user so FLS and sharing are always enforced.
 */
public with sharing class LiveSentimentService {
    @TestVisible
    private static final String DEFAULT_TEMPLATE_NAME = 'Live_Call_Sentiment';
    private static final Integer MAX_TRANSCRIPT_CHARS = 1800;
    private static final Integer MAX_SPARKLINE_POINTS = 24;

    public static SentimentResult evaluate(Id voiceCallId, String recentTranscript) {
        return evaluate(voiceCallId, recentTranscript, DEFAULT_TEMPLATE_NAME);
    }

    public static SentimentResult evaluate(Id voiceCallId, String recentTranscript, String templateName) {
        if (String.isBlank(recentTranscript)) {
            return SentimentResult.neutralFallback();
        }

        String resolvedTemplate = String.isBlank(templateName) ? DEFAULT_TEMPLATE_NAME : templateName.trim();
        String bounded = recentTranscript.length() > MAX_TRANSCRIPT_CHARS
            ? recentTranscript.substring(recentTranscript.length() - MAX_TRANSCRIPT_CHARS)
            : recentTranscript;

        String raw = PromptGatewayRegistry.current().invoke(
            resolvedTemplate,
            new Map<String, Object>{ 'Input:RecentTranscript' => bounded }
        );

        SentimentResult result = SentimentParser.parse(raw);

        if (voiceCallId != null) {
            result.timeline = persistSparklinePoint(voiceCallId, result.score);
        }
        return result;
    }

    private static List<Integer> persistSparklinePoint(Id voiceCallId, Integer score) {
        List<VoiceCall> rows = [
            SELECT Id, Sentiment_Score__c, Sentiment_Timeline__c
            FROM VoiceCall
            WHERE Id = :voiceCallId
            WITH USER_MODE
            LIMIT 1
        ];
        if (rows.isEmpty()) {
            return new List<Integer>{ score };
        }
        VoiceCall vc = rows[0];
        List<Integer> points = SentimentParser.appendPoint(
            (String) vc.get('Sentiment_Timeline__c'),
            score,
            MAX_SPARKLINE_POINTS
        );
        vc.put('Sentiment_Score__c', score);
        vc.put('Sentiment_Timeline__c', JSON.serialize(points));
        update as user vc;
        return points;
    }
}
