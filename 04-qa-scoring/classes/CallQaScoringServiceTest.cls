@IsTest
private class CallQaScoringServiceTest {
    private class CapturingGateway implements PromptGateway {
        public String lastTemplate;
        private final String payload;

        CapturingGateway(String payload) {
            this.payload = payload;
        }

        public String invoke(String templateName, Map<String, Object> inputs) {
            this.lastTemplate = templateName;
            return payload;
        }
    }

    @IsTest
    static void routesHumanAndAiAgentTemplatesAndComputesOverallDeterministically() {
        // Intentionally pass wrong overallScore (999) from LLM to verify Apex recomputes 80
        String jsonPayload = '{"empathyScore":4,"resolutionScore":5,"policyScore":3,'
            + '"overallScore":999,"coachingNote":"Verify identity before order status."}';
        CapturingGateway stub = new CapturingGateway(jsonPayload);
        PromptGatewayRegistry.overrideGateway = stub;
        try {
            QaScorecard humanCard = CallQaScoringService.scoreCall(
                null,
                CallQaScoringService.HandlerType.HUMAN,
                'Agent: Happy to help...'
            );
            Assert.areEqual('Voice_QA_Human_Rubric', stub.lastTemplate);
            Assert.isTrue(humanCard.valid);
            Assert.areEqual(80, humanCard.overallScore, 'Apex must compute (4+5+3)/15*100 = 80');

            CallQaScoringService.scoreCall(
                null,
                CallQaScoringService.HandlerType.AI_AGENT,
                'AI: Your order shipped...'
            );
            Assert.areEqual('Voice_QA_AI_Rubric', stub.lastTemplate);
        } finally {
            PromptGatewayRegistry.reset();
        }
    }

    @IsTest
    static void clampsOutOfRangeScoresAndRejectsMissingSubscores() {
        QaScorecard clamped = QaScorecardParser.parse(
            '{"empathyScore":7,"resolutionScore":-2,"policyScore":5,"coachingNote":"Clamped"}'
        );
        Assert.isTrue(clamped.valid);
        Assert.areEqual(5, clamped.empathyScore);
        Assert.areEqual(1, clamped.resolutionScore);
        Assert.areEqual(5, clamped.policyScore);
        Assert.areEqual(73, clamped.overallScore);

        QaScorecard missing = QaScorecardParser.parse('{"empathyScore":4,"policyScore":3}');
        Assert.isFalse(missing.valid, 'Missing resolutionScore must return invalid fallback');
    }

    @IsTest
    static void queueableExecutesPostCallScoring() {
        CapturingGateway stub = new CapturingGateway(
            '{"empathyScore":5,"resolutionScore":5,"policyScore":5,"coachingNote":"Great call."}'
        );
        PromptGatewayRegistry.overrideGateway = stub;
        try {
            Test.startTest();
            System.enqueueJob(new CallQaQueueable(
                null,
                CallQaScoringService.HandlerType.AI_AGENT,
                'Transcript...'
            ));
            Test.stopTest();
            Assert.areEqual('Voice_QA_AI_Rubric', stub.lastTemplate);
        } finally {
            PromptGatewayRegistry.reset();
        }
    }
}
