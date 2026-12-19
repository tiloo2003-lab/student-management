import test from 'node:test';
import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import { resolveApiUrl, showDemoRoles } from './portalConfig.js';
import { attendanceWindow } from './pages/teacher/attendanceDates.js';

const api = 'https://tungstudentdemo.alwaysdata.net/api';
const host = 'student-management-kohl-zeta.vercel.app';

test('the existing Vercel variable selects Alwaysdata and enables the demo in a build', () => {
  const url = resolveApiUrl({ VITE_API_URL: api + '/' }, true);
  assert.equal(url, api);
  assert.equal(showDemoRoles(url, undefined, false, host), true);
  assert.equal(showDemoRoles(url, 'false', false, host), false);
});

test('explicit production API takes priority and other sites do not advertise demo accounts', () => {
  const remote = 'https://school.example.org/api';
  const url = resolveApiUrl({ VITE_API_URL: api, VITE_PRODUCTION_API_URL: remote }, true);
  assert.equal(url, remote);
  assert.equal(showDemoRoles(url, undefined, false, host), false);
  assert.equal(showDemoRoles('/api', undefined, false, 'school.example.org'), false);
  assert.equal(showDemoRoles('/api', 'true', false, 'demo.example.org'), true);
});

test('local overrides stay in development and builds reject unsafe production URLs', () => {
  const local = { VITE_API_URL: 'http://127.0.0.1:8001/api' };
  assert.equal(resolveApiUrl(local, false), local.VITE_API_URL);
  assert.equal(resolveApiUrl(local, true), '/api');
  assert.equal(resolveApiUrl({}, true), '/api');
  assert.equal(showDemoRoles('/api', undefined, true, 'localhost'), true);
  for (const value of ['http://example.org/api', 'https://localhost/api', 'https://user@example.org/api', 'https://example.org/api?key=test']) {
    assert.throws(() => resolveApiUrl({ VITE_PRODUCTION_API_URL: value }, true));
  }
  assert.throws(() => resolveApiUrl({ VITE_API_URL: 'http://example.org/api' }, true));
});

test('Vercel skips Git deployments only for the main branch', () => {
  const config = JSON.parse(readFileSync(new URL('../vercel.json', import.meta.url), 'utf8'));
  assert.deepEqual(config.git?.deploymentEnabled, { main: false });
});

test('the Vercel demo forwards API and uploads before the React fallback', () => {
  const { rewrites } = JSON.parse(readFileSync(new URL('../vercel.json', import.meta.url), 'utf8'));
  assert.equal(showDemoRoles('/api', undefined, false, host), true);
  for (const path of ['api', 'uploads']) {
    const index = rewrites.findIndex(rule => rule.source === '/' + path + '/:path*');
    assert.ok(index >= 0 && index < rewrites.findIndex(rule => rule.destination === '/index.html'));
    assert.equal(rewrites[index].destination, new URL(api).origin + '/' + path + '/:path*');
    assert.deepEqual(rewrites[index].has, [{ type: 'host', value: host }]);
  }
});

test('teacher attendance works with the earlier Alwaysdata response and respects upgraded semester bounds', () => {
  const course = { semester: { is_current: true }, day_of_week: 2 };
  const now = new Date('2026-12-13T18:00:00Z');
  assert.equal(attendanceWindow({ course }, now).latest, '2026-12-14');
  course.semester = { start_date: '2026-12-01', end_date: '2026-12-10' };
  assert.equal(attendanceWindow({ course, school_today: '2026-12-14' }).latest, '2026-12-07');
  assert.equal(attendanceWindow({ course, school_today: '2026-12-03' }).latest, '');
});
