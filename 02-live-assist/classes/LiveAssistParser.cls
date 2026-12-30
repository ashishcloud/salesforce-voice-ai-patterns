/**
 * Pure defensive parser for Live Agent Assist JSON responses.
 * Strips markdown fences and degrades cleanly to AssistSuggestion.empty()
 * so the agent console never flashes a red toast mid-call.
 */
public with sharing class LiveAssistParser {
    public static AssistSuggestion parse(String raw) {
        if (String.isBlank(raw)) {
            return AssistSuggestion.empty();
        }
        try {
            String cleaned = stripCodeFences(raw);
            AssistSuggestion s = (AssistSuggestion) JSON.deserialize(cleaned, AssistSuggestion.class);
            if (s == null || String.isBlank(s.suggestedReply)) {
                return AssistSuggestion.empty();
            }
            s.confidence = normalizeConfidence(s.confidence);
            if (s.confidence == 'low') {
                return AssistSuggestion.empty();
            }
            return s;
        } catch (Exception e) {
            return AssistSuggestion.empty();
        }
    }

    @TestVisible
    private static String stripCodeFences(String raw) {
        return raw.trim()
            .replaceAll('^```json\\s*', '')
            .replaceAll('^```\\s*', '')
            .replaceAll('\\s*```$', '')
            .trim();
    }

    private static String normalizeConfidence(String raw) {
        if (String.isBlank(raw)) return 'low';
        String lower = raw.trim().toLowerCase();
        if (lower == 'high' || lower == 'medium' || lower == 'low') {
            return lower;
        }
        return 'low';
    }
}
