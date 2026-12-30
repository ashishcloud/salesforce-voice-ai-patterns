/**
 * Invokes Prompt Builder through PromptGatewayRegistry with four bounded inputs
 * and returns a safe, one-glance AssistSuggestion.
 */
public with sharing class LiveAssistService {
    public static final String TEMPLATE_NAME = 'Live_Agent_Assist';

    @AuraEnabled
    public static AssistSuggestion suggest(
        Id caseId,
        String latestLine,
        List<String> recentTurns,
        String knowledgeSnippets
    ) {
        if (String.isBlank(latestLine)) {
            return AssistSuggestion.empty();
        }
        Map<String, Object> inputs = LiveAssistContextBuilder.build(
            caseId,
            latestLine,
            recentTurns,
            knowledgeSnippets
        );
        String raw = PromptGatewayRegistry.current().invoke(TEMPLATE_NAME, inputs);
        return LiveAssistParser.parse(raw);
    }
}
