const mode='nat', port='9333', fs = require('fs'), say = (...a) => console.log('RES', process.platform, ...a), wait = ms => new Promise(r => setTimeout(r, ms));
(async () => {
  let t; for (let i = 0; i < 40 && !t; i++) { try { t = (await (await fetch(`http://127.0.0.1:${port}/json`)).json()).find(x => x.type === 'page' && x.url.includes('47321')); } catch {} if (!t) await wait(1000); }
  if (!t) { try { say(mode, 'targets', JSON.stringify((await (await fetch(`http://127.0.0.1:${port}/json`)).json()).map(x => [x.type, x.url]))); } catch (e) { say(mode, 'no port', String(e.cause || e)); } say(mode, 'NO PAGE'); process.exit(1); }
  const ws = new WebSocket(t.webSocketDebuggerUrl); await new Promise((r, x) => { ws.onopen = r; ws.onerror = x; }); let id = 0; const q = new Map(); ws.onmessage = m => { const d = JSON.parse(m.data); if (d.id) { q.get(d.id)?.(d); q.delete(d.id); } else if (d.method === 'Runtime.exceptionThrown') say('EXC', d.params.exceptionDetails.exception?.description?.slice(0, 200)); else if (/download/i.test(d.method)) say('DOWNLOAD', d.method); };
  const cmd = (method, params = {}) => new Promise(r => { const i = ++id; q.set(i, r); ws.send(JSON.stringify({ id: i, method, params })); });
  const ev = async e => { const r = await cmd('Runtime.evaluate', { expression: `(async()=>{${e}})()`, awaitPromise: true, returnByValue: true, userGesture: true }); return r.result?.exceptionDetails ? 'ERR ' + (r.result.exceptionDetails.exception?.description || '').slice(0, 200) : r.result?.result?.value; };
  const until = async (e, s) => { for (let i = 0; i < s * 2; i++) { if (await ev(`return !!(${e})`) === true) return true; await wait(500); } return false; };
  await cmd('Runtime.enable'); await cmd('Page.enable'); const ok = await until('document.body&&document.body.dataset.ready', 90); say(mode, 'ready', ok, t.url);
  if (!ok) { say(await ev('return document.body.innerText.slice(0,300)')); process.exit(1); }
  setTimeout(() => { say('WATCHDOG'); process.exit(0); }, 110000); const ps = c => new Promise(r => require('child_process').execFile('powershell', ['-NoProfile', '-File', 't\\shot.ps1', c], { maxBuffer: 1e8 }, (e, o) => { process.stdout.write(o); r(); }));
  const state = () => ev(`return JSON.stringify([...Studio.St.src.values()].filter(s=>['nat','web'].includes(s.kind)).map(s=>[s.name,s.app||'',s.w,s.h,s.dead?'DEAD':'ok',s.nb?Atomics.load(s.nb.head,0):-1]))+' ch '+Studio.St.ch.map(c=>c.name+':'+(c.nb?Atomics.load(c.nb.head,0):'')).join()+' '+[...document.querySelectorAll('#toast div')].map(x=>x.textContent).join(' / ')`);
  await ev(`closeModal();document.querySelector('#start').hidden=true;setWs('studio')`); await wait(900);
  const n = () => ev(`return [...Studio.St.src.values()].find(s=>s.mode==='model')?.nb?.head[0]??-1`), rate = async t => { const a = await n(); await wait(4000); say(t, 'frames in 4s', await n() - a); };
  await ev(`document.querySelector('#sModel').click()`); await wait(2500); await ev(`[...document.querySelectorAll('.winc')].find(b=>/YurumiWebModel/.test(b.textContent)).click()`); await wait(5000); await ps('before'); await rate('covered');
  await wait(4000); await rate('covered later'); await ev(`document.querySelector('#sAwake').click()`); await wait(3000); say('toast', await ev(`return [...document.querySelectorAll('#toast div')].map(x=>x.textContent).join()`)); await rate('awake'); await ps('awake');
  await ev(`document.querySelector('#sAwake').click()`); await wait(2000); await ps('back'); say('errors', await ev('return 0'));
  process.exit(0);
})().catch(e => { say('FAIL', e.message || e); process.exit(1); });
