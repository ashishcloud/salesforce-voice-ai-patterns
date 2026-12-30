/**
 * Thin boundary between Apex business logic and the underlying LLM runtime
 * (Prompt Builder, Models API, or deterministic test stubs).
 */
public interface PromptGateway {
    String invoke(String templateName, Map<String, Object> inputs);
}
