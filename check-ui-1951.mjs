// Run with Node from PowerShell. Uses the public demo buttons, never a saved browser profile.
import { spawnSync } from 'node:child_process';
import { existsSync } from 'node:fs';
import { createRequire } from 'node:module';
import { delimiter, dirname, join } from 'node:path';
import { fileURLToPath } from 'node:url';

const site = 'https://student-management-kohl-zeta.vercel.app';
const api = 'https://tungstudentdemo.alwaysdata.net/api';
const version = '1.58.2';
const script = fileURLToPath(import.meta.url);
const roles = [
  ['Admin', 'admin1', 'Administrator', 'School directory', 'reports, activity (28), pending (0)'],
  ['Teacher', 'gv001', 'Teacher', 'Teaching schedule', 'courses, grades, attendance, history'],
  ['Student', 'sv0001', 'Student', 'Weekly schedule', 'registration, schedule, grades, attendance'],
];

// npm exec puts its temporary node_modules/.bin on PATH. No package changes to the app.
function loadBrowser() {
  const require = createRequire(import.meta.url);
  for (const bin of process.env.PATH.split(delimiter)) {
    if (!bin.endsWith('.bin')) continue;
    const pkg = join(dirname(bin), 'playwright-core');
    const manifest = join(pkg, 'package.json');
    if (existsSync(manifest) && require(manifest).version === version) return require(pkg).chromium;
  }
  throw new Error('Cannot find playwright-core in npm exec.');
}

async function checkRole(browser, [role, account, label, heading, features]) {
  const context = await browser.newContext({
    viewport: { width: 1440, height: 960 }, serviceWorkers: 'block', acceptDownloads: false,
  });
  const page = await context.newPage();
  page.setDefaultTimeout(20000);
  let step = 'login', problem = '', signedIn = false;
  const issues = new Set();
  const visible = loc => loc.first().waitFor({ state: 'visible' });
  const show = css => visible(page.locator(css));
  const button = name => page.getByRole('button', { name, exact: true });
  const waitApi = (path, method = 'GET') => page.waitForResponse(r =>
    r.request().method() === method && r.url().split('?')[0] === api + path);
  const nav = async path => {
    step = path;
    await page.locator('#workspace-nav nav a[href="' + path + '"]').click();
    await page.waitForURL(site + path);
  };
  const refresh = async css => {
    step += ' (F5)';
    const url = page.url();
    const [me] = await Promise.all([waitApi('/me'), page.reload({ waitUntil: 'domcontentloaded' })]);
    if (!me.ok() || (await me.json()).role !== role.toLowerCase()) throw new Error('Wrong session');
    await show(css);
    if (page.url() !== url) throw new Error('Unexpected redirect after F5');
  };
  const logout = async () => {
    const menu = page.locator('details.account-menu');
    if (!await menu.isVisible()) await page.goto(site + '/workspace', { waitUntil: 'domcontentloaded' });
    await menu.locator('summary').click();
    const [result] = await Promise.all([waitApi('/logout', 'POST'), button('Log out').click()]);
    if (!result.ok()) throw new Error('Logout refused');
    signedIn = false;
    await page.waitForURL(site + '/login');
    await show('#login-email');
  };

  try {
    await context.route('**/*', route => {
      const req = route.request();
      const method = req.method();
      const url = new URL(req.url());
      const read = ['GET', 'HEAD', 'OPTIONS'].includes(method);
      const session = method === 'POST' && [api + '/login', api + '/logout'].includes(req.url());
      const allowedOrigin = url.origin === site || req.url().startsWith(api + '/');
      if (session || (read && allowedOrigin)) return route.continue();
      if (read && ['image', 'font', 'stylesheet'].includes(req.resourceType())) return route.continue();
      issues.add('blocked ' + method + ' ' + url.pathname);
      return route.abort();
    });
    page.on('pageerror', () => issues.add('JavaScript error'));
    page.on('response', r => {
      if (!r.url().startsWith(api + '/')) return;
      if (!r.ok()) issues.add('HTTP ' + r.status() + ' ' + new URL(r.url()).pathname);
      if (r.url() === api + '/login' && r.ok() && r.request().method() === 'POST') signedIn = true;
    });

    await page.goto(site + '/login', { waitUntil: 'domcontentloaded' });
    await button(role).click();
    if (await page.inputValue('#login-email') !== account + '@school.test') throw new Error('Wrong demo account');
    await button('Sign in').click();
    await show('.pub-main .sec-title');
    await page.locator('.portal-workspace').click();
    step = 'workspace';
    await page.waitForURL(site + '/workspace');
    await visible(page.getByRole('heading', { name: heading, exact: true }));
    await show('.account-menu summary[aria-label$=", ' + label + ' account menu"]');
    for (const [other] of roles) {
      if (other !== role && await page.locator('#workspace-nav a[href^="/' + other.toLowerCase() + '/"]').count()) {
        throw new Error('Wrong role menu');
      }
    }

    if (role === 'Admin') {
      await nav('/admin/reports');
      await show('main .stats .stat');
      await refresh('main .stats .stat');
      const [review] = await Promise.all([waitApi('/grade-review'), nav('/admin/activity')]);
      const pending = await review.json();
      if (!Array.isArray(pending) || pending.length !== 0) throw new Error('Expected 0 pending reviews');
      await page.getByLabel('Filter activity').selectOption({ label: 'Exam ban review' });
      await visible(page.locator('.pager').filter({ hasText: /of 28 records/ }));
      await visible(page.locator('tbody tr').filter({ hasText: 'Exam ban review' }).filter({ hasText: 'Demo 19.39' }));
    } else if (role === 'Teacher') {
      await nav('/teacher/courses');
      const section = page.locator('tbody tr').filter({
        has: page.locator('td[data-label="Enrolled"]', { hasText: /^[1-9]\d*\// }),
      }).first();
      await section.getByRole('link', { name: 'Grades', exact: true }).click();
      step = 'grades';
      await show('input[aria-label^="Midterm for "]');
      await refresh('input[aria-label^="Final for "]');
      step = 'attendance';
      await button('Attendance').click();
      await show('input[aria-label="Attendance date"]');
      await show('select.att-select');
      step = 'history';
      await button('History').click();
      await show('td[data-label="When"], main td.empty');
      await visible(page.getByRole('columnheader', { name: 'Changed by' }));
    } else {
      await nav('/student/registration');
      await visible(page.getByRole('progressbar', { name: 'Credits registered' })
        .or(page.getByText('No semester is currently open for registration.', { exact: true })));
      await nav('/student/courses');
      await visible(page.locator('td[data-label="Schedule"]').filter({ hasText: 'periods' }));
      await nav('/student/grades');
      await show('td[data-label="Final"]');
      await nav('/student/attendance');
      await show('td[data-label="Date"]');
      await refresh('td[data-label="Date"]');
    }

    step = 'logout';
    await logout();
    await page.goto(site + '/workspace', { waitUntil: 'domcontentloaded' });
    await page.waitForURL(site + '/login');
    await show('#login-email');
  } catch (err) {
    problem = step + ' - ' + err.message.split('\n')[0];
  } finally {
    if (signedIn) await logout().catch(() => issues.add('logout not confirmed'));
    await context.close();
  }
  if (issues.size || problem) throw new Error([problem, ...issues].filter(Boolean).join(' | '));
  console.log('OK ' + role + ' - login, workspace, ' + features + ', F5, logout');
}

async function main() {
  const chromium = loadBrowser();
  let browser;
  for (const channel of ['chrome', 'msedge']) {
    try {
      browser = await chromium.launch({ channel, headless: true });
      console.log('19.51 - ' + channel + ' - ' + site);
      break;
    } catch (error) {
      console.error(channel + ' - ' + error.message.split('\n')[0]);
    }
  }
  if (!browser) throw new Error('Cannot start Chrome or Edge.');
  let passed = 0;
  try {
    for (const role of roles) {
      try {
        await checkRole(browser, role);
        passed++;
      } catch (err) {
        console.error('FAIL ' + role[0] + ' - ' + err.message);
      }
    }
  } finally {
    await browser.close();
  }
  if (passed !== roles.length) throw new Error(passed + '/3 roles passed');
  console.log('OK 19.51 - 3/3 UI CHECKS PASSED');
}

if (process.argv[2] === '--run') {
  main().catch(err => { console.error('STOP 19.51 - ' + err.message); process.exitCode = 1; });
} else {
  const npm = join(dirname(process.execPath), 'node_modules', 'npm', 'bin', 'npm-cli.js');
  const run = spawnSync(process.execPath, [npm, 'exec', '--yes', '--ignore-scripts',
    '--package=playwright-core@' + version, '--', 'node', script, '--run'],
  { cwd: dirname(script), stdio: 'inherit' });
  process.exitCode = run.status ?? 1;
}
