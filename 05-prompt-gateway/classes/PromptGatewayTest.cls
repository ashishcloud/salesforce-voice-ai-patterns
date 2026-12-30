@IsTest
private class PromptGatewayTest {
    private class StubGateway implements PromptGateway {
        private final String payload;
        public String lastTemplate;
        public Map<String, Object> lastInputs;

        StubGateway(String payload) {
            this.payload = payload;
        }

        public String invoke(String templateName, Map<String, Object> inputs) {
            this.lastTemplate = templateName;
            this.lastInputs = inputs;
            return payload;
        }
    }

    @IsTest
    static void returnsOverrideWhenSetAndResetsCleanly() {
        StubGateway stub = new StubGateway('{"ok":true}');
        PromptGatewayRegistry.overrideGateway = stub;

        String result = PromptGatewayRegistry.current().invoke(
            'Sample_Template',
            new Map<String, Object>{ 'Input:Text' => 'hello' }
        );

        Assert.areEqual('{"ok":true}', result);
        Assert.areEqual('Sample_Template', stub.lastTemplate);
        Assert.areEqual('hello', stub.lastInputs.get('Input:Text'));

        PromptGatewayRegistry.reset();
        Assert.isInstanceOfType(PromptGatewayRegistry.current(), EinsteinPromptGateway.class);
    }

    @IsTest
    static void rejectsBlankTemplateName() {
        try {
            new EinsteinPromptGateway().invoke('', null);
            Assert.fail('Expected IllegalArgumentException for blank templateName');
        } catch (IllegalArgumentException ex) {
            Assert.isTrue(ex.getMessage().contains('templateName'));
        }
    }
}
