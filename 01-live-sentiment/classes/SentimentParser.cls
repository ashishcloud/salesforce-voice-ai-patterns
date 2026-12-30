/**
 * Pure defensive parser for Live Call Sentiment JSON + rolling sparkline timeline.
 * Zero SOQL, zero DML, zero callouts — trivially unit-testable on ugly LLM output.
 */
public with sharing class SentimentParser {
    private static final Set<String> VALID_LABELS = new Set<String>{ 'Positive', 'Neutral', 'Negative' };
    private static final Set<String> VALID_TRENDS = new Set<String>{ 'rising', 'steady', 'falling' };

    public static SentimentResult parse(String raw) {
        if (String.isBlank(raw)) {
            return SentimentResult.neutralFallback();
        }
        try {
            String cleaned = stripCodeFences(raw);
            SentimentResult parsed = (SentimentResult) JSON.deserialize(cleaned, SentimentResult.class);
            if (parsed == null || parsed.score == null) {
                return SentimentResult.neutralFallback();
            }
            parsed.score = Math.max(0, Math.min(100, parsed.score));
            parsed.label = VALID_LABELS.contains(parsed.label)
                ? parsed.label
                : deriveLabel(parsed.score);
            parsed.trend = VALID_TRENDS.contains(parsed.trend) ? parsed.trend : 'steady';
            parsed.reason = parsed.reason == null ? '' : parsed.reason.trim();
            parsed.tip = parsed.tip == null ? '' : parsed.tip.trim();
            parsed.source = 'llm';
            parsed.timeline = new List<Integer>();
            return parsed;
        } catch (Exception ex) {
            return SentimentResult.neutralFallback();
        }
    }

    public static List<Integer> appendPoint(String serializedTimeline, Integer nextScore, Integer maxPoints) {
        List<Integer> points = new List<Integer>();
        if (!String.isBlank(serializedTimeline)) {
            try {
                List<Object> rawList = (List<Object>) JSON.deserializeUntyped(serializedTimeline);
                for (Object item : rawList) {
                    if (item instanceof Integer) {
                        points.add((Integer) item);
                    } else if (item instanceof Decimal) {
                        points.add(((Decimal) item).intValue());
                    }
                }
            } catch (Exception ignored) {
                points.clear();
            }
        }
        if (nextScore != null) {
            points.add(Math.max(0, Math.min(100, nextScore)));
        }
        Integer cap = (maxPoints == null || maxPoints < 1) ? 24 : maxPoints;
        while (points.size() > cap) {
            points.remove(0);
        }
        return points;
    }

    private static String stripCodeFences(String raw) {
        return raw.trim()
            .replaceAll('^```json\\s*', '')
            .replaceAll('^```\\s*', '')
            .replaceAll('\\s*```$', '')
            .trim();
    }

    private static String deriveLabel(Integer score) {
        if (score >= 62) return 'Positive';
        if (score <= 38) return 'Negative';
        return 'Neutral';
    }
}
