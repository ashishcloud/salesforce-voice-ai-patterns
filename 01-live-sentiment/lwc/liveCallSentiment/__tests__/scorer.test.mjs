import test from 'node:test';
import assert from 'node:assert/strict';
import { scoreLocally, buildSparklinePoints } from '../scorer.js';

test('scores negation ("not happy") as Negative instead of Positive', () => {
  const res = scoreLocally("This is the third delay and I'm not happy.");
  assert.equal(res.label, 'Negative');
  assert.ok(res.score <= 38, `expected <= 38, got ${res.score}`);
});

test('scores clear positive gratitude as Positive', () => {
  const res = scoreLocally('Thanks, that was really helpful and resolved my issue!');
  assert.equal(res.label, 'Positive');
  assert.ok(res.score >= 62, `expected >= 62, got ${res.score}`);
});

test('builds bounded SVG polyline coordinates for sparkline', () => {
  const pts = buildSparklinePoints([50, 28, 72], 200, 40);
  const pairs = pts.split(' ');
  assert.equal(pairs.length, 3);
  assert.ok(pairs[0].startsWith('0,'));
  assert.ok(pairs[2].startsWith('200,'));
});
