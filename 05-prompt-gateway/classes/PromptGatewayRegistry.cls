/**
 * Lightweight service locator with a @TestVisible override seam so services
 * never need Test.isRunningTest() branches.
 */
public with sharing class PromptGatewayRegistry {
    @TestVisible
    private static PromptGateway overrideGateway;

    public static PromptGateway current() {
        return overrideGateway != null ? overrideGateway : new EinsteinPromptGateway();
    }

    @TestVisible
    private static void reset() {
        overrideGateway = null;
    }
}
