import test from 'node:test';
import assert from 'node:assert/strict';
import {
  computeSoftScore,
  rankCandidates,
  findBorderlineOption,
} from '../softAndScorer.mjs';

const CATALOG = [
  {
    id: 'tbl-walnut',
    name: 'Compact Walnut Dining Table',
    category: 'dining table',
    footprint: 'compact',
    wood: 'walnut',
    price_usd: 760,
    in_stock: true,
    hybrid_score: 0.88,
  },
  {
    id: 'tbl-oak-820',
    name: 'Compact Oak Dining Table',
    category: 'dining table',
    footprint: 'compact',
    wood: 'oak',
    price_usd: 820,
    in_stock: true,
    hybrid_score: 0.94,
  },
  {
    id: 'tbl-8seat',
    name: 'Eight-Seater Oak Dining Table',
    category: 'dining table',
    footprint: 'large',
    wood: 'oak',
    price_usd: 740,
    in_stock: true,
    hybrid_score: 0.85,
  },
];

test('strict budget under $800 excludes $820 oak and ranks compact walnut (5.0) over eight-seater oak (3.0)', () => {
  const intent = {
    must: {
      category: 'dining table',
      in_stock: true,
      max_price_usd: 800,
      budget_mode: 'strict',
    },
    prefer: {
      footprint: 'compact',
      wood: 'oak',
    },
  };

  const results = rankCandidates(CATALOG, intent);
  assert.equal(results.length, 2);
  assert.equal(results[0].id, 'tbl-walnut');
  assert.equal(results[0].soft_score, 5.0);
  assert.equal(results[1].id, 'tbl-8seat');
  assert.equal(results[1].soft_score, 3.0);
});

test('flexible budget around $800 scores $820 compact oak (6.8) over $760 compact walnut (5.0)', () => {
  const intent = {
    must: {
      category: 'dining table',
      in_stock: true,
      max_price_usd: 800,
      budget_mode: 'flexible',
    },
    prefer: {
      footprint: 'compact',
      wood: 'oak',
    },
  };

  const results = rankCandidates(CATALOG, intent);
  assert.equal(results.length, 3);
  assert.equal(results[0].id, 'tbl-oak-820');
  assert.equal(results[0].soft_score, 6.8);
  assert.equal(results[1].id, 'tbl-walnut');
  assert.equal(results[1].soft_score, 5.0);
  assert.equal(results[2].id, 'tbl-8seat');
  assert.equal(results[2].soft_score, 3.0);
});

test('in-stock $790 compact oak scores 7.0 and jumps straight to #1', () => {
  const intent = {
    must: {
      category: 'dining table',
      in_stock: true,
      max_price_usd: 800,
      budget_mode: 'strict',
    },
    prefer: {
      footprint: 'compact',
      wood: 'oak',
    },
  };
  const perfectMatch = {
    id: 'tbl-oak-790',
    name: 'Compact Oak Dining Table (Promo)',
    category: 'dining table',
    footprint: 'compact',
    wood: 'oak',
    price_usd: 790,
    in_stock: true,
    hybrid_score: 0.92,
  };

  assert.equal(computeSoftScore(perfectMatch, intent), 7.0);
  const results = rankCandidates([...CATALOG, perfectMatch], intent);
  assert.equal(results[0].id, 'tbl-oak-790');
  assert.equal(results[0].soft_score, 7.0);
});

test('honest fallback surfaces borderline $820 oak when strict search has zero rows', () => {
  const onlyOverBudget = CATALOG.filter((item) => item.id === 'tbl-oak-820');
  const intent = {
    must: {
      category: 'dining table',
      in_stock: true,
      max_price_usd: 800,
      budget_mode: 'strict',
    },
    prefer: {
      footprint: 'compact',
      wood: 'oak',
    },
  };

  const borderline = findBorderlineOption(onlyOverBudget, intent);
  assert.ok(borderline);
  assert.equal(borderline.id, 'tbl-oak-820');
  assert.equal(borderline.soft_score, 6.8);
});
