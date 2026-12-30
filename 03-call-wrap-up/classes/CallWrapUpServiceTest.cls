@IsTest
private class CallWrapUpServiceTest {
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
    static void parsesFencedWrapUpJson() {
        String fenced = '```json\n'
            + '{"summary":"Duplicate charge refunded.","issue":"Duplicate billing charge",'
            + '"resolution":"Issued full refund","isResolved":true}\n```';
        PromptGatewayRegistry.overrideGateway = new StubGateway(fenced);
        try {
            WrapUpDraft draft = CallWrapUpService.draftWrapUp('Customer: duplicate charge on invoice #4821');
            Assert.areEqual('Duplicate billing charge', draft.issue);
            Assert.isTrue(draft.isResolved);
        } finally {
            PromptGatewayRegistry.reset();
        }
    }

    @IsTest
    static void malformedJsonDefaultsIsResolvedToFalse() {
        WrapUpDraft draft = WrapUpParser.parse('{"summary":"truncated');
        Assert.areEqual('', draft.summary);
        Assert.isFalse(draft.isResolved, 'Bad JSON must never auto-close a Case');
    }

    @IsTest
    static void syncLinkedCaseIgnoresNonCaseIds() {
        Account acc = new Account(Name = 'Northwind Retail');
        insert acc;
        Assert.isFalse(
            CallWrapUpService.syncLinkedCase(acc.Id, true),
            'Polymorphic RelatedRecordId pointing to Account must be skipped'
        );
    }

    @IsTest
    static void syncLinkedCaseUpdatesStatusOnlyWhenChanged() {
        Case c = new Case(Subject = 'Duplicate charge', Status = 'New');
        insert c;

        Boolean firstSync = CallWrapUpService.syncLinkedCase(c.Id, true);
        Assert.isTrue(firstSync, 'Case status should transition to Closed');

        Boolean secondSync = CallWrapUpService.syncLinkedCase(c.Id, true);
        Assert.isFalse(secondSync, 'Second identical sync must be a no-op');
    }
}
