const [,, mode, port = '9333'] = process.argv, fs = require('fs'), say = (...a) => console.log('RES', process.platform, ...a), wait = ms => new Promise(r => setTimeout(r, ms));
(async () => {
  let t; for (let i = 0; i < 40 && !t; i++) { try { t = (await (await fetch(`http://127.0.0.1:${port}/json`)).json()).find(x => x.type === 'page' && x.url.includes('47321')); } catch {} if (!t) await wait(1000); }
  if (!t) { try { say(mode, 'targets', JSON.stringify((await (await fetch(`http://127.0.0.1:${port}/json`)).json()).map(x => [x.type, x.url]))); } catch (e) { say(mode, 'no port', String(e.cause || e)); } say(mode, 'NO PAGE'); process.exit(1); }
  const ws = new WebSocket(t.webSocketDebuggerUrl); await new Promise((r, x) => { ws.onopen = r; ws.onerror = x; }); let id = 0; const q = new Map(); ws.onmessage = m => { const d = JSON.parse(m.data); if (d.id) { q.get(d.id)?.(d); q.delete(d.id); } else if (d.method === 'Runtime.exceptionThrown') say('EXC', d.params.exceptionDetails.exception?.description?.slice(0, 200)); else if (/download/i.test(d.method)) say('DOWNLOAD', d.method); };
  const cmd = (method, params = {}) => new Promise(r => { const i = ++id; q.set(i, r); ws.send(JSON.stringify({ id: i, method, params })); });
  const ev = async e => { const r = await cmd('Runtime.evaluate', { expression: `(async()=>{${e}})()`, awaitPromise: true, returnByValue: true, userGesture: true }); return r.result?.exceptionDetails ? 'ERR ' + (r.result.exceptionDetails.exception?.description || '').slice(0, 200) : r.result?.result?.value; };
  const until = async (e, s) => { for (let i = 0; i < s * 2; i++) { if (await ev(`return !!(${e})`) === true) return true; await wait(500); } return false; };
  await cmd('Runtime.enable'); await cmd('Page.enable'); const ok = await until('document.body&&document.body.dataset.ready', 90); say(mode, 'ready', ok, t.url);
  if (!ok) { say(await ev('return document.body.innerText.slice(0,300)')); process.exit(1); }
  if (mode === 'seed') { say('seed', await ev(`closeModal();const p=newProject();p.name='Старый проект';await openProject(p);addMedia?0:0;await Media.kv.set('p:'+p.id,JSON.stringify(p));await Media.kv.set('list',[{id:p.id,name:p.name,ts:Date.now(),du:3}]);await Media.files.set?.('probe',new Blob(['hello']));return p.name`)); await wait(3000); await cmd('Browser.close').catch(() => {}); process.exit(0); }
  say('projects', JSON.stringify(await ev(`return (await Media.kv.get('list')||[]).map(x=>x.name)`)), 'native', await ev('return !!window.native'), 'ua', await ev('return navigator.userAgent.split(" ").slice(-2).join(" ")'), 'gl', await ev(`const g=document.createElement('canvas').getContext('webgl2'),e=g.getExtension('WEBGL_debug_renderer_info');return g.getParameter(e.UNMASKED_RENDERER_WEBGL)`));
  await ev(`closeModal();document.querySelector('#goDemo').click()`); await wait(2500);
  await ev(`S.io=[0,1];document.querySelector('#exportBtn').click();document.querySelectorAll('.pres button')[4].click();document.querySelector('#xgo').click()`);
  say('export', await until(`document.querySelector('#xshow')`, 240), await ev(`return document.querySelector('#xwhere')?.textContent||document.querySelector('#toast').textContent`));
  if (process.argv[4] === 'full') {
    await ev(`closeModal();document.querySelector('#home').click()`); await wait(1000); await ev(`document.querySelector('#goStudio').click()`); await wait(800);
    say('screen', await Promise.race([ev(`await Studio.addScreen();return [...Studio.St.src.values()].map(s=>s.kind+':'+s.name+':'+(s.w||0)+'x'+(s.h||0)).join('|')+' '+document.querySelector('#toast').textContent`), wait(25000).then(() => 'TIMEOUT')]));
    const take = async extra => { const n = await ev('return Studio.St.takes.length'); await ev(`document.querySelector('#rec').click()`); await wait(6000); if (extra) await new Promise(r => require('child_process').exec(extra, () => r())); await wait(3000); say('during', await ev(`const R=Studio.St.rec;return [R?.frames,R?.lost,Math.round(performance.now()-R?.t0)].join(' ')`)); await ev(`document.querySelector('#rec').click()`); say('take', await until(`Studio.St.takes.length>${n}&&Studio.St.takes.at(-1).kept`, 40)); };
    await take(process.argv[5]); await take(); await take(); say('btn', await ev(`return document.querySelector('#toEdit').textContent+' ws '+S.ws`));
    await ev(`document.querySelector('#toEdit').click()`); say('edit', await until(`S.ws==='edit'`, 40)); await wait(1500); say('clips', JSON.stringify(await ev(`return P.clips.map(c=>[+c.st.toFixed(2),+c.du.toFixed(2)])`)), await ev(`return document.querySelector('#toast').textContent`)); await wait(1500);
  }
  process.exit(0);
})().catch(e => { say('FAIL', e.message || e); process.exit(1); });
