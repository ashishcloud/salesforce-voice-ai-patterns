@IsTest
private class LiveSentimentServiceTest {
    private class StubGateway implements PromptGateway {
        private final String payload;
        StubGateway(String payload) {
            this.payload = payload;
        }
        public String invoke(String templateName, Map<String, Object> inputs) {
            return payload;
        }
    }

    @IsTest
    static void parsesValidJsonWrappedInMarkdownFences() {
        PromptGatewayRegistry.overrideGateway = new StubGateway(
            '```json\n{"label":"Negative","score":28,"trend":"falling","reason":"Repeat delay","tip":"Offer expedited shipping"}\n```'
        );

        SentimentResult res = LiveSentimentService.evaluate(null, 'Customer: Third delay on my order.');

        Assert.areEqual('Negative', res.label);
        Assert.areEqual(28, res.score);
        Assert.areEqual('falling', res.trend);
        Assert.areEqual('llm', res.source);
        PromptGatewayRegistry.reset();
    }

    @IsTest
    static void degradesCleanlyOnTruncatedJson() {
        PromptGatewayRegistry.overrideGateway = new StubGateway('{"label":"Negative","score":2');

        SentimentResult res = LiveSentimentService.evaluate(null, 'Customer: Still broken.');

        Assert.areEqual('Neutral', res.label);
        Assert.areEqual(50, res.score);
        Assert.areEqual('fallback', res.source);
        PromptGatewayRegistry.reset();
    }

    @IsTest
    static void clampsOutOfRangeScoreAndCapsTimelineAt24Points() {
        SentimentResult parsed = SentimentParser.parse('{"label":"Weird","score":140,"trend":"moon"}');
        Assert.areEqual(100, parsed.score);
        Assert.areEqual('Positive', parsed.label);
        Assert.areEqual('steady', parsed.trend);

        String existing = '[1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22,23,24]';
        List<Integer> next = SentimentParser.appendPoint(existing, 88, 24);
        Assert.areEqual(24, next.size());
        Assert.areEqual(2, next[0]);
        Assert.areEqual(88, next[23]);
    }
}
