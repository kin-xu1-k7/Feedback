import fs from 'node:fs';

const wait = ms => new Promise(resolve => setTimeout(resolve, ms));
const targets = await (await fetch('http://127.0.0.1:9223/json/list')).json();
const target = targets.find(item => item.type === 'page' && item.url.startsWith('http://127.0.0.1:3000'));
if (!target) throw new Error('Live application browser tab was not found.');

const ws = new WebSocket(target.webSocketDebuggerUrl);
await new Promise((resolve, reject) => { ws.addEventListener('open', resolve, { once: true }); ws.addEventListener('error', reject, { once: true }); });
let nextId = 0;
const pending = new Map();
ws.addEventListener('message', event => {
  const message = JSON.parse(event.data);
  if (message.id && pending.has(message.id)) {
    const { resolve, reject } = pending.get(message.id);
    pending.delete(message.id);
    if (message.error) reject(new Error(message.error.message)); else resolve(message.result);
  }
});
function command(method, params = {}) {
  const id = ++nextId;
  ws.send(JSON.stringify({ id, method, params }));
  return new Promise((resolve, reject) => pending.set(id, { resolve, reject }));
}
async function evaluate(expression) {
  const out = await command('Runtime.evaluate', { expression, awaitPromise: true, returnByValue: true });
  if (out.exceptionDetails) throw new Error(out.exceptionDetails.text);
  return out.result.value;
}
async function capture(path, fullPage = false) {
  const { data } = await command('Page.captureScreenshot', { format: 'png', captureBeyondViewport: fullPage, fromSurface: true });
  fs.writeFileSync(path, Buffer.from(data, 'base64'));
}

await command('Page.enable');
await command('Runtime.enable');
await command('Emulation.setDeviceMetricsOverride', { width: 1440, height: 1100, deviceScaleFactor: 1, mobile: false });
await command('Page.navigate', { url: 'http://127.0.0.1:3000/' });
await wait(1800);
  await capture('report_assets/screenshots/testing/login-live.png');
  await capture('report_assets/screenshots/testing/landing-full-live.png', true);

const accounts = [
  ['student', 'student7@demo.local'],
  ['faculty', 'faculty@demo.local'],
  ['coordinator', 'coordinator@demo.local'],
  ['admin', 'admin@demo.local']
];
for (const [role, email] of accounts) {
  await command('Page.navigate', { url: 'http://127.0.0.1:3000/' });
  await wait(700);
  const escapedEmail = JSON.stringify(email);
  if (!process.env.DEMO_PASSWORD) throw new Error('Set DEMO_PASSWORD in the process environment.');
  const password = JSON.stringify(process.env.DEMO_PASSWORD);
  await evaluate(`document.querySelector('#email').value=${escapedEmail};document.querySelector('#password').value=${password};document.querySelector('#loginForm').requestSubmit();true`);
  let ready = false;
  for (let i = 0; i < 30; i++) {
    await wait(300);
    ready = await evaluate(`!document.querySelector('#dashboard').classList.contains('hide')`);
    if (ready) break;
  }
  if (!ready) {
    const msg = await evaluate(`document.querySelector('#loginMsg').innerText`);
    throw new Error(`${role} login did not open its dashboard: ${msg}`);
  }
  await wait(900);
  const selector = role === 'student' ? '.task-card' : role === 'faculty' ? '.analytics-grid' : '.management-card';
  if (role !== 'student' && role !== 'faculty') {
    await evaluate(`document.querySelector('${selector}')?.scrollIntoView({block:'center'})`);
    await wait(250);
  }
  await capture(`report_assets/screenshots/${role}/${role}-dashboard-live.png`, true);
  await capture(`report_assets/screenshots/${role}/${role}-dashboard-viewport-live.png`);
  const focus = role === 'student' ? '.task-card' : role === 'faculty' ? '.criterion-trend-card' : '.management';
  const scrollBlock = role === 'faculty' ? 'center' : 'start';
  if (role === 'coordinator' || role === 'admin') await evaluate('window.scrollTo(0,document.documentElement.scrollHeight)');
  else await evaluate(`document.querySelector('${focus}')?.scrollIntoView({block:'${scrollBlock}'})`);
  await wait(300);
  await capture(`report_assets/screenshots/${role}/${role}-workflow-viewport-live.png`);
  console.log(`Captured ${role} portal dashboard.`);
}
ws.close();
