@IsTest
private class LiveAssistServiceTest {
    private class StubGateway implements PromptGateway {
        private final String response;
        public Map<String, Object> capturedInputs;

        StubGateway(String response) {
            this.response = response;
        }

        public String invoke(String templateName, Map<String, Object> inputs) {
            this.capturedInputs = inputs;
            return response;
        }
    }

    @IsTest
    static void capsInputsAndParsesHighConfidenceSuggestion() {
        StubGateway stub = new StubGateway(
            '```json\n{"suggestedReply":"Yes, you can upgrade within 30 days.","nextAction":"Open Warranty Upgrade flow","citationTitle":"Warranty Upgrades","confidence":"high"}\n```'
        );
        PromptGatewayRegistry.overrideGateway = stub;
        try {
            String longLine = 'x'.repeat(500);
            AssistSuggestion s = LiveAssistService.suggest(
                null,
                longLine,
                new List<String>{ 'Customer: hi', 'Agent: hello' },
                'Warranty upgrades are allowed within 30 days of purchase.'
            );
            Assert.isTrue(s.isActionable(), 'High-confidence reply should be actionable');
            Assert.areEqual('Warranty Upgrades', s.citationTitle);
            String sentLine = (String) stub.capturedInputs.get('Input:LatestLine');
            Assert.isTrue(sentLine.length() <= LiveAssistContextBuilder.MAX_LATEST_LINE + 3);
        } finally {
            PromptGatewayRegistry.reset();
        }
    }

    @IsTest
    static void staysQuietOnLowConfidenceOrMalformedJson() {
        PromptGatewayRegistry.overrideGateway = new StubGateway('{"suggestedReply":"Not sure","confidence":"low"}');
        try {
            AssistSuggestion low = LiveAssistService.suggest(null, 'Where is my order?', null, '');
            Assert.isFalse(low.isActionable(), 'Low confidence must hide suggestion');

            PromptGatewayRegistry.overrideGateway = new StubGateway('{"suggestedReply":"truncated');
            AssistSuggestion broken = LiveAssistService.suggest(null, 'Where is my order?', null, '');
            Assert.isFalse(broken.isActionable(), 'Malformed JSON must degrade quietly');
        } finally {
            PromptGatewayRegistry.reset();
        }
    }
}
