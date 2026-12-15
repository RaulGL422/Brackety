// Screenshots of only the screens a change touches. Usage in docs/08-ejecucion-local.md («Capturas»).
// node tools/ui_check.cjs --user club1 [--password x] --path /events/<id>/podiums --wait "Podios" [--sizes 360x800,1440x900] [--dark]
const { parseArgs } = require('node:util');
const { mkdirSync } = require('node:fs');

const { values: a } = parseArgs({
  options: {
    user: { type: 'string' },
    password: { type: 'string' },
    path: { type: 'string', multiple: true },
    wait: { type: 'string' },
    sizes: { type: 'string', default: '360x800,800x1280,1440x900' },
    dark: { type: 'boolean', default: false },
    url: { type: 'string', default: 'http://localhost:5000' },
    out: { type: 'string', default: 'build/ui-check' },
  },
});
if (!a.user || !a.path) throw new Error('--user and --path are required');
const { chromium } = require(process.env.PWC || 'playwright-core');
const BROKEN = /overflow|EXCEPTION|Another exception|was thrown|RangeError|Null check|TypeError/i;

async function signIn(p, user) {
  await p.goto(a.url);
  await p.waitForURL(/\/login/, { timeout: 30000 });
  // Flutter web only builds its semantics tree once asked, unless the build already enabled it.
  const placeholder = p.locator('flt-semantics-placeholder');
  if (await placeholder.count()) await placeholder.click({ force: true });
  const field = p.getByRole('textbox', { name: 'Email o usuario' });
  await field.waitFor({ timeout: 15000 });
  const testAccount = p.getByRole('checkbox', { name: user, exact: true });
  if (await testAccount.count()) {
    await testAccount.click();
  } else {
    // fill() does not reach Flutter's text fields: focus and type like a person.
    await field.click();
    await p.keyboard.type(user);
    await p.getByRole('textbox', { name: 'Contraseña' }).click();
    await p.keyboard.type(a.password || user);
  }
  await p.keyboard.press('Enter');
  await p.waitForURL((u) => !['/login', '/loading'].includes(u.pathname), { timeout: 15000 });
}

async function show(p, path) {
  await p.evaluate((to) => {
    history.pushState({}, '', to);
    dispatchEvent(new PopStateEvent('popstate'));
  }, path);
  if (a.wait) await p.getByText(a.wait).first().waitFor({ timeout: 15000 });
  await p.waitForFunction(() => !document.querySelector('[role=progressbar]'), null, { timeout: 15000 });
}

(async () => {
  mkdirSync(a.out, { recursive: true });
  const browser = await chromium.launch();
  const problems = [];
  // One sign-in for every size: the API limits sign-ins per minute.
  let session;
  try {
    for (const size of a.sizes.split(',')) {
      const [width, height] = size.split('x').map(Number);
      const touch = width < 900;
      const ctx = await browser.newContext({
        viewport: { width, height },
        colorScheme: a.dark ? 'dark' : 'light',
        hasTouch: touch,
        isMobile: touch,
        storageState: session,
      });
      const p = await ctx.newPage();
      p.on('console', (m) => BROKEN.test(m.text()) && problems.push(`${size}: ${m.text().slice(0, 300)}`));
      p.on('pageerror', (e) => problems.push(`${size}: ${e.message.slice(0, 300)}`));
      if (session) await p.goto(a.url);
      else {
        await signIn(p, a.user);
        session = await ctx.storageState();
      }
      for (const path of a.path) {
        await show(p, path);
        const file = `${a.out}/${a.user}-${path.replace(/[^a-z0-9]+/gi, '_')}-${size}${a.dark ? '-dark' : ''}.png`;
        await p.screenshot({ path: file });
        console.log(file);
      }
      await ctx.close();
    }
  } finally {
    await browser.close();
  }
  if (problems.length) {
    console.error(problems.join('\n'));
    process.exit(1);
  }
})();
