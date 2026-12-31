const mode='key', port='9333', fs = require('fs'), say = (...a) => console.log('RES', process.platform, ...a), wait = ms => new Promise(r => setTimeout(r, ms));
(async () => {
  let t; for (let i = 0; i < 40 && !t; i++) { try { t = (await (await fetch(`http://127.0.0.1:${port}/json`)).json()).find(x => x.type === 'page' && x.url.includes('47321')); } catch {} if (!t) await wait(1000); }
  if (!t) { try { say(mode, 'targets', JSON.stringify((await (await fetch(`http://127.0.0.1:${port}/json`)).json()).map(x => [x.type, x.url]))); } catch (e) { say(mode, 'no port', String(e.cause || e)); } say(mode, 'NO PAGE'); process.exit(1); }
  const ws = new WebSocket(t.webSocketDebuggerUrl); await new Promise((r, x) => { ws.onopen = r; ws.onerror = x; }); let id = 0; const q = new Map(); ws.onmessage = m => { const d = JSON.parse(m.data); if (d.id) { q.get(d.id)?.(d); q.delete(d.id); } else if (d.method === 'Runtime.exceptionThrown') say('EXC', d.params.exceptionDetails.exception?.description?.slice(0, 200)); else if (/download/i.test(d.method)) say('DOWNLOAD', d.method); };
  const cmd = (method, params = {}) => new Promise(r => { const i = ++id; q.set(i, r); ws.send(JSON.stringify({ id: i, method, params })); });
  const ev = async e => { const r = await cmd('Runtime.evaluate', { expression: `(async()=>{${e}})()`, awaitPromise: true, returnByValue: true, userGesture: true }); return r.result?.exceptionDetails ? 'ERR ' + (r.result.exceptionDetails.exception?.description || '').slice(0, 200) : r.result?.result?.value; };
  const until = async (e, s) => { for (let i = 0; i < s * 2; i++) { if (await ev(`return !!(${e})`) === true) return true; await wait(500); } return false; };
  await cmd('Runtime.enable'); await cmd('Page.enable'); const ok = await until('document.body&&document.body.dataset.ready', 90); say(mode, 'ready', ok, t.url);
  if (!ok) { say(await ev('return document.body.innerText.slice(0,300)')); process.exit(1); }
  setTimeout(() => { say('WATCHDOG'); process.exit(0); }, 100000); await ev(`closeModal();document.querySelector('#start').hidden=true;setWs('studio')`); await wait(800);
  if (process.argv[2] === 'pick') { ev(`Studio.addScreen('app')`); await wait(6000); process.exit(0); }
  const race = e => Promise.race([ev(e), wait(20000).then(() => 'TIMEOUT')]), st = `return JSON.stringify([...Studio.St.src.values()].filter(s=>s.kind==='screen').map(s=>[s.name,s.w,s.h]))+' ch '+Studio.St.ch.map(c=>c.name).join()+' '+[...document.querySelectorAll('#toast div')].map(x=>x.textContent).join(' / ')`;
  say('app', await race(`await Studio.addScreen('app');` + st)); if (await ev('return Studio.St.src.size') < 5) say('app2', await race(`await Studio.addScreen('app');` + st));
  say('model', await race(`await Studio.addScreen('model');` + st)); await wait(1500);
  say('item', await ev(`return JSON.stringify(Studio.St.scenes[0].items.find(i=>i.model))`));
  const px = `const it=Studio.St.scenes[0].items.find(i=>i.model),c=document.querySelector('#scv'),f=(u,v)=>[...c.getContext('2d').getImageData((it.x+it.w*u)*c.width,(it.y+it.h*v)*c.height,1,1).data].slice(0,3).join();return ['corner',f(.04,.06),'right',f(.97,.5),'body',f(.5,.6)].join(' ')`;
  await ev(`Studio.St.scenes[0].items=Studio.St.scenes[0].items.filter(i=>i.model);const g=GEN.length;0`); await wait(700); say('px alone', await ev(px));
  await ev(`document.querySelector('#sPin')?.click()`); await wait(300);
  await ev(`document.querySelector('#rec').click()`); await wait(8500); say('during', await ev(`const R=Studio.St.rec;return [R?.frames,R?.lost,Math.round(performance.now()-R?.t0)].join(' ')`)); await ev(`document.querySelector('#rec').click()`); say('take', await until('Studio.St.takes.length===1', 30));
  process.exit(0);
})().catch(e => { say('FAIL', e.message || e); process.exit(1); });
