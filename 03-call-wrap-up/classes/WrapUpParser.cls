/**
 * Pure defensive parser for Call Wrap-Up JSON responses.
 * Strips markdown fences and defaults isResolved to false so a malformed
 * LLM response never auto-closes a Case.
 */
public with sharing class WrapUpParser {
    public static WrapUpDraft parse(String raw) {
        if (String.isBlank(raw)) {
            return WrapUpDraft.empty();
        }
        try {
            String cleaned = raw.trim()
                .replaceAll('^```json\\s*', '')
                .replaceAll('^```\\s*', '')
                .replaceAll('\\s*```$', '')
                .trim();
            WrapUpDraft draft = (WrapUpDraft) JSON.deserialize(cleaned, WrapUpDraft.class);
            if (draft == null) {
                return WrapUpDraft.empty();
            }
            draft.summary = draft.summary == null ? '' : draft.summary.trim();
            draft.issue = draft.issue == null ? '' : draft.issue.trim();
            draft.resolution = draft.resolution == null ? '' : draft.resolution.trim();
            draft.isResolved = draft.isResolved == true;
            return draft;
        } catch (Exception e) {
            return WrapUpDraft.empty();
        }
    }
}
