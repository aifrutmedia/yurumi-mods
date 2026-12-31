const mode='home', port='9333', fs = require('fs'), say = (...a) => console.log('RES', process.platform, ...a), wait = ms => new Promise(r => setTimeout(r, ms));
(async () => {
  let t; for (let i = 0; i < 40 && !t; i++) { try { t = (await (await fetch(`http://127.0.0.1:${port}/json`)).json()).find(x => x.type === 'page' && x.url.includes('47321')); } catch {} if (!t) await wait(1000); }
  if (!t) { try { say(mode, 'targets', JSON.stringify((await (await fetch(`http://127.0.0.1:${port}/json`)).json()).map(x => [x.type, x.url]))); } catch (e) { say(mode, 'no port', String(e.cause || e)); } say(mode, 'NO PAGE'); process.exit(1); }
  const ws = new WebSocket(t.webSocketDebuggerUrl); await new Promise((r, x) => { ws.onopen = r; ws.onerror = x; }); let id = 0; const q = new Map(); ws.onmessage = m => { const d = JSON.parse(m.data); if (d.id) { q.get(d.id)?.(d); q.delete(d.id); } else if (d.method === 'Runtime.exceptionThrown') say('EXC', d.params.exceptionDetails.exception?.description?.slice(0, 200)); else if (/download/i.test(d.method)) say('DOWNLOAD', d.method); };
  const cmd = (method, params = {}) => new Promise(r => { const i = ++id; q.set(i, r); ws.send(JSON.stringify({ id: i, method, params })); });
  const ev = async e => { const r = await cmd('Runtime.evaluate', { expression: `(async()=>{${e}})()`, awaitPromise: true, returnByValue: true, userGesture: true }); return r.result?.exceptionDetails ? 'ERR ' + (r.result.exceptionDetails.exception?.description || '').slice(0, 200) : r.result?.result?.value; };
  const until = async (e, s) => { for (let i = 0; i < s * 2; i++) { if (await ev(`return !!(${e})`) === true) return true; await wait(500); } return false; };
  await cmd('Runtime.enable'); await cmd('Page.enable'); const ok = await until('document.body&&document.body.dataset.ready', 90); say(mode, 'ready', ok, t.url);
  if (!ok) { say(await ev('return document.body.innerText.slice(0,300)')); process.exit(1); }
  const st = `const c=document.querySelector('#start>canvas'),x=c.getContext('2d');return JSON.stringify([[...x.getImageData(c.width/2,c.height/3,1,1).data].join(),c.width,'hid',document.visibilityState,'calm',matchMedia('(prefers-reduced-motion:reduce)').matches,'lost',eng.lost,'perf',S.perf,'busy',!!busy,'err',eng.errors,'now',performance.now()|0])`;
  for (let i = 0; i < 4; i++) { say('state', await ev(st)); await wait(1500); }
  say('raf', await ev(`let n=0;const t=performance.now();while(performance.now()-t<2000){await Promise.race([new Promise(requestAnimationFrame),new Promise(r=>setTimeout(r,500))]);n++}return n`));
  say('again', await ev(`document.querySelector('#home').click();await new Promise(r=>setTimeout(r,2500));` + st));
  say('gl', await ev(`const g=eng.gl;return JSON.stringify([g.getError(),g.drawingBufferWidth,g.getContextAttributes()])`));
  process.exit(0);
})().catch(e => { say('FAIL', e.message || e); process.exit(1); });
