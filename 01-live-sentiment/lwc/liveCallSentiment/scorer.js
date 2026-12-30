const POSITIVE = new Set(['great', 'thanks', 'thank', 'helpful', 'resolved', 'happy', 'perfect', 'appreciate']);
const NEGATIVE = new Set(['angry', 'frustrated', 'broken', 'delayed', 'cancel', 'terrible', 'unacceptable', 'worst']);
const NEGATORS = new Set(['not', 'no', 'never', 'hardly', "don't", "isn't", "can't", "won't"]);

/**
 * Speed 1 (0ms): Negation-aware local sentiment heuristic for live transcript chunks.
 */
export function scoreLocally(utterance) {
  if (!utterance || !utterance.trim()) {
    return { score: 50, label: 'Neutral', source: 'local' };
  }
  const words = utterance.toLowerCase().replace(/[^a-z'\s]/g, ' ').split(/\s+/).filter(Boolean);
  let delta = 0;

  for (let i = 0; i < words.length; i++) {
    const negated = i > 0 && NEGATORS.has(words[i - 1]);
    if (POSITIVE.has(words[i])) delta += negated ? -15 : 12;
    if (NEGATIVE.has(words[i])) delta += negated ? 8 : -15;
  }

  const score = Math.max(0, Math.min(100, 50 + delta));
  const label = score >= 62 ? 'Positive' : score <= 38 ? 'Negative' : 'Neutral';
  return { score, label, source: 'local' };
}

/**
 * Pure helper converting up to 24 scores (0-100) into an SVG polyline points string.
 */
export function buildSparklinePoints(scores, width = 220, height = 44) {
  if (!Array.isArray(scores) || scores.length === 0) return '';
  if (scores.length === 1) {
    const y = Math.round(height - (scores[0] / 100) * (height - 8) - 4);
    return `0,${y} ${width},${y}`;
  }
  const stepX = width / (scores.length - 1);
  return scores
    .map((s, idx) => {
      const clamped = Math.max(0, Math.min(100, Number(s) || 50));
      const x = Math.round(idx * stepX);
      const y = Math.round(height - (clamped / 100) * (height - 8) - 4);
      return `${x},${y}`;
    })
    .join(' ');
}
