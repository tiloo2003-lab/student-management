import test from 'node:test';
import assert from 'node:assert/strict';
import { matchesSearch } from './utils.js';

test('roster search supports Vietnamese with or without diacritics', () => {
  assert.equal(matchesSearch('  ĐỖ thị  ', 'SV0003', 'Đỗ Thị Mai'), true);
  assert.equal(matchesSearch('do THI', 'SV0003', 'Đỗ Thị Mai'), true);
  assert.equal(matchesSearch('THI sv00', 'SV0003', 'Đỗ Thị Mai'), true);
});

test('section search requires all words, including across fields', () => {
  assert.equal(matchesSearch(' LHP003   lab1 ', 'LHP003', 'Database Systems', undefined, 'Lab1'), true);
  assert.equal(matchesSearch('LHP004 lab1', 'LHP003', 'Database Systems', 'Lab1'), false);
  assert.equal(matchesSearch('  ', null), true);
});
