/**
 * Assembles exactly four character-capped inputs for Live Agent Assist
 * so prompt payloads stay under ~3.5 KB for sub-2s time-to-first-token.
 */
public with sharing class LiveAssistContextBuilder {
    public static final Integer MAX_LATEST_LINE = 300;
    public static final Integer MAX_TRANSCRIPT_TAIL = 1200;
    public static final Integer MAX_CASE_BRIEF = 400;
    public static final Integer MAX_KNOWLEDGE_SNIPPETS = 1500;

    public static Map<String, Object> build(
        Id caseId,
        String latestLine,
        List<String> recentTurns,
        String knowledgeSnippets
    ) {
        String caseBrief = buildCaseBrief(caseId);
        List<String> tailTurns = recentTurns == null ? new List<String>() : sliceLast(recentTurns, 6);

        return new Map<String, Object>{
            'Input:LatestLine'        => truncate(latestLine, MAX_LATEST_LINE),
            'Input:TranscriptTail'    => truncate(String.join(tailTurns, '\n'), MAX_TRANSCRIPT_TAIL),
            'Input:CaseBrief'         => truncate(caseBrief, MAX_CASE_BRIEF),
            'Input:KnowledgeSnippets' => truncate(knowledgeSnippets, MAX_KNOWLEDGE_SNIPPETS)
        };
    }

    private static String buildCaseBrief(Id caseId) {
        if (caseId == null) return '';
        List<Case> rows = [
            SELECT Subject, Status, Priority
            FROM Case
            WHERE Id = :caseId
            WITH USER_MODE
            LIMIT 1
        ];
        if (rows.isEmpty()) return '';
        Case c = rows[0];
        return 'Subject: ' + safe(c.Subject) + ' | Status: ' + safe(c.Status) + ' | Priority: ' + safe(c.Priority);
    }

    @TestVisible
    private static List<String> sliceLast(List<String> items, Integer maxCount) {
        if (items.size() <= maxCount) return items;
        List<String> result = new List<String>();
        for (Integer i = items.size() - maxCount; i < items.size(); i++) {
            result.add(items[i]);
        }
        return result;
    }

    @TestVisible
    private static String truncate(String value, Integer maxLen) {
        if (String.isBlank(value)) return '';
        if (value.length() <= maxLen) return value;
        return value.substring(0, maxLen) + '...';
    }

    private static String safe(String value) {
        return value == null ? '' : value;
    }
}
