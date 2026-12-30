/**
 * Production PromptGateway backed by Salesforce Prompt Builder (ConnectApi.EinsteinLLM).
 */
public with sharing class EinsteinPromptGateway implements PromptGateway {
    public String invoke(String templateName, Map<String, Object> inputs) {
        if (String.isBlank(templateName)) {
            throw new IllegalArgumentException('templateName is required');
        }

        ConnectApi.EinsteinPromptTemplateGenerationsInput promptInput =
            new ConnectApi.EinsteinPromptTemplateGenerationsInput();
        promptInput.isPreview = false;

        Map<String, ConnectApi.WrappedValue> valueMap = new Map<String, ConnectApi.WrappedValue>();
        if (inputs != null) {
            for (String key : inputs.keySet()) {
                ConnectApi.WrappedValue wrapped = new ConnectApi.WrappedValue();
                wrapped.value = inputs.get(key);
                valueMap.put(key, wrapped);
            }
        }
        promptInput.inputParams = valueMap;

        ConnectApi.EinsteinPromptTemplateGenerationsRepresentation response =
            ConnectApi.EinsteinLLM.generateMessagesForPromptTemplate(templateName, promptInput);

        if (response == null || response.generations == null || response.generations.isEmpty()) {
            return '';
        }
        return response.generations[0].text;
    }
}
