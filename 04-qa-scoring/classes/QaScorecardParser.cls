/**
 * Defensive parser for Voice QA scorecards.
 * Clamps each 1-5 subscore and computes overallScore deterministically in Apex
 * instead of trusting LLM arithmetic.
 */
public with sharing class QaScorecardParser {
    public static QaScorecard parse(String raw) {
        if (String.isBlank(raw)) {
            return QaScorecard.invalidFallback();
        }
        try {
            String cleaned = raw.trim()
                .replaceAll('^```json\\s*', '')
                .replaceAll('^```\\s*', '')
                .replaceAll('\\s*```$', '')
                .trim();
            QaScorecard card = (QaScorecard) JSON.deserialize(cleaned, QaScorecard.class);
            if (card == null
                || card.empathyScore == null
                || card.resolutionScore == null
                || card.policyScore == null) {
                return QaScorecard.invalidFallback();
            }
            card.empathyScore = clampScore(card.empathyScore);
            card.resolutionScore = clampScore(card.resolutionScore);
            card.policyScore = clampScore(card.policyScore);
            card.overallScore = computeOverallScore(
                card.empathyScore,
                card.resolutionScore,
                card.policyScore
            );
            card.coachingNote = card.coachingNote == null ? '' : card.coachingNote.trim();
            card.valid = true;
            return card;
        } catch (Exception e) {
            return QaScorecard.invalidFallback();
        }
    }

    @TestVisible
    private static Integer clampScore(Integer value) {
        return Math.max(1, Math.min(5, value));
    }

    @TestVisible
    private static Integer computeOverallScore(Integer empathy, Integer resolution, Integer policy) {
        Decimal ratio = Decimal.valueOf(empathy + resolution + policy) / Decimal.valueOf(15);
        return (ratio * 100).round().intValue();
    }
}
