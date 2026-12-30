/**
 * Reference implementation of Soft-AND candidate filtering and scoring.
 * Separates hard eligibility (must) from weighted ranking (prefer)
 * and provides an honest borderline-option fallback when strict search returns 0 rows.
 */

export const DEFAULT_WEIGHTS = Object.freeze({
  footprint: 4,
  wood: 2,
  priceTolerance: 100.0,
});

/**
 * Compute the Soft-AND score for a single candidate item.
 * @param {object} item
 * @param {object} intent - { must: { category, in_stock, max_price_usd, budget_mode }, prefer: { footprint?, wood? } }
 * @param {object} [weights]
 * @returns {number}
 */
export function computeSoftScore(item, intent, weights = DEFAULT_WEIGHTS) {
  const prefer = intent.prefer || {};
  const maxPrice = intent.must.max_price_usd;
  const tolerance = weights.priceTolerance ?? DEFAULT_WEIGHTS.priceTolerance;

  const footprintPts = prefer.footprint && item.footprint === prefer.footprint
    ? (weights.footprint ?? DEFAULT_WEIGHTS.footprint)
    : 0;
  const woodPts = prefer.wood && item.wood === prefer.wood
    ? (weights.wood ?? DEFAULT_WEIGHTS.wood)
    : 0;
  const overage = Math.max(0, item.price_usd - maxPrice);
  const pricePts = Math.max(0, 1 - overage / tolerance);

  return Number((footprintPts + woodPts + pricePts).toFixed(4));
}

/**
 * Filter by hard `must` constraints and rank by Soft-AND score descending,
 * breaking ties by `hybrid_score` descending.
 */
export function rankCandidates(catalog, intent, weights = DEFAULT_WEIGHTS) {
  const { category, in_stock, max_price_usd, budget_mode } = intent.must;
  if (budget_mode !== 'strict' && budget_mode !== 'flexible') {
    throw new Error(`Unsupported budget_mode: ${budget_mode}`);
  }

  return catalog
    .filter((item) => {
      if (item.category !== category) return false;
      if (in_stock && !item.in_stock) return false;
      if (budget_mode === 'strict' && !(item.price_usd < max_price_usd)) return false;
      return true;
    })
    .map((item) => ({
      ...item,
      soft_score: computeSoftScore(item, intent, weights),
    }))
    .sort((a, b) => {
      if (b.soft_score !== a.soft_score) return b.soft_score - a.soft_score;
      return (b.hybrid_score ?? 0) - (a.hybrid_score ?? 0);
    });
}

/**
 * When a strict search returns zero rows, check whether a borderline in-stock
 * item exists within `priceTolerance` so the assistant can ask honestly.
 */
export function findBorderlineOption(catalog, intent, weights = DEFAULT_WEIGHTS) {
  const strictResults = rankCandidates(catalog, intent, weights);
  if (strictResults.length > 0) return null;

  const flexibleIntent = {
    ...intent,
    must: { ...intent.must, budget_mode: 'flexible' },
  };
  const tolerance = weights.priceTolerance ?? DEFAULT_WEIGHTS.priceTolerance;
  const maxAllowed = intent.must.max_price_usd + tolerance;

  const borderline = rankCandidates(catalog, flexibleIntent, weights)
    .filter((item) => item.price_usd <= maxAllowed);

  return borderline[0] || null;
}
