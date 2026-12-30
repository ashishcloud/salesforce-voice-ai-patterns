-- Parameterized Soft-AND ranking query.
-- Hard constraints (must) live in WHERE; preferences (prefer) are scored in ORDER BY.
--
-- Example bind values:
--   :category        = 'dining table'
--   :budget_mode     = 'strict' | 'flexible'
--   :max_price       = 800
--   :price_tolerance = 100.0
--   :pref_footprint  = 'compact'
--   :w_footprint     = 4
--   :pref_wood       = 'oak'
--   :w_wood          = 2

SELECT
  id,
  name,
  wood,
  footprint,
  price_usd,
  (
    CASE WHEN footprint = :pref_footprint THEN :w_footprint ELSE 0 END +
    CASE WHEN wood = :pref_wood THEN :w_wood ELSE 0 END +
    GREATEST(0, 1 - GREATEST(0, price_usd - :max_price) / :price_tolerance)
  ) AS soft_score
FROM candidates
WHERE category = :category
  AND in_stock = true
  AND (
    :budget_mode = 'flexible' OR price_usd < :max_price
  )
ORDER BY soft_score DESC, hybrid_score DESC
LIMIT 10;
