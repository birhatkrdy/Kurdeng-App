// Kurdeng app — translation via the Kurdeng API
const API = 'https://birhatkrd-wargeran.hf.space/gradio_api/call/translate';

const LANGS = [
  ['badini', 'کوردی (بادینی)', 'Badini'],
  ['eng_Latn', 'ئینگلیزی', 'English'],
  ['ckb_Arab', 'کوردی (سۆرانی)', 'Sorani'],
  ['arb_Arab', 'عەرەبی', 'العربية'],
  ['tur_Latn', 'تورکی', 'Türkçe'],
  ['pes_Arab', 'فارسی', 'فارسی'],
  ['deu_Latn', 'ئەلمانی', 'Deutsch'],
  ['fra_Latn', 'فەرەنسی', 'Français'],
  ['spa_Latn', 'ئیسپانی', 'Español'],
  ['ita_Latn', 'ئیتالی', 'Italiano'],
  ['rus_Cyrl', 'ڕووسی', 'Русский'],
  ['nld_Latn', 'هۆلەندی', 'Nederlands'],
  ['swe_Latn', 'سویدی', 'Svenska'],
  ['zho_Hans', 'چینی', '中文'],
  ['jpn_Jpan', 'یابانی', '日本語'],
  ['kor_Hang', 'کۆری', '한국어'],
  ['hin_Deva', 'هندی', 'हिन्दी'],
  ['urd_Arab', 'ئوردی', 'اردو'],
  ['por_Latn', 'پورتوگالی', 'Português'],
  ['ell_Grek', 'یۆنانی', 'Ελληνικά'],
];
const NAME = Object.fromEntries(LANGS.map(l => [l[0], l[1]]));

const $ = id => document.getElementById(id);
const P = (window.Capacitor && window.Capacitor.Plugins) || {};
const store = {
  get(k, d) { try { return JSON.parse(localStorage.getItem(k)) ?? d; } catch { return d; } },
  set(k, v) { try { localStorage.setItem(k, JSON.stringify(v)); } catch {} },
};

let src = store.get('src', 'eng_Latn');
let tgt = store.get('tgt', 'badini');
let picking = null;
let last = null;

function tap() { try { P.Haptics && P.Haptics.impact({ style: 'LIGHT' }); } catch {} }
function toast(msg) {
  const t = $('toast'); t.textContent = msg; t.classList.add('show');
  clearTimeout(toast._t); toast._t = setTimeout(() => t.classList.remove('show'), 1800);
}

function renderLangs() {
  $('srcBtn').textContent = NAME[src];
  $('tgtBtn').textContent = NAME[tgt];
  store.set('src', src); store.set('tgt', tgt);
}

// ---------- API ----------
async function translate(text, s, t) {
  const r = await fetch(API, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({ data: [text, s, t] }),
  });
  if (!r.ok) throw new Error('http ' + r.status);
  const { event_id } = await r.json();
  const res = await fetch(API + '/' + event_id);
  const body = await res.text();
  const lines = body.split('\n');
  let ev = '';
  for (const line of lines) {
    if (line.startsWith('event:')) ev = line.slice(6).trim();
    else if (line.startsWith('data:') && ev === 'complete') {
      const d = JSON.parse(line.slice(5).trim());
      return Array.isArray(d) ? d[0] : d;
    } else if (line.startsWith('data:') && ev === 'error') {
      throw new Error('api');
    }
  }
  throw new Error('empty');
}

async function go() {
  const text = $('input').value.trim();
  if (!text) { toast('تێکستەکی بنڤیسە'); return; }
  if (!navigator.onLine) { toast('ئینتەرنێت نینە'); return; }
  tap();
  $('input').blur();
  const btn = $('go'); btn.classList.add('busy'); btn.disabled = true;
  $('hint').textContent = 'جارا ئێکێ دبیت هندەکێ پتر بخایەنیت...';
  try {
    const out = await translate(text, src, tgt);
    last = { a: text, b: out, s: src, t: tgt, at: Date.now() };
    showResult(last);
    const h = store.get('history', []);
    h.unshift(last); store.set('history', h.slice(0, 200));
    $('hint').textContent = '';
  } catch (e) {
    $('hint').textContent = '';
    toast('خەلەتیەک چێبوو، دووبارە تاقی بکە');
  } finally {
    btn.classList.remove('busy'); btn.disabled = false;
  }
}

function isSaved(x) { return store.get('saved', []).some(s => s.a === x.a && s.b === x.b); }
function showResult(x) {
  $('outBox').hidden = false;
  $('outLang').textContent = NAME[x.t] || x.t;
  $('output').textContent = x.b;
  $('output').dir = 'auto';
  const f = $('fav'); const on = isSaved(x);
  f.classList.toggle('on', on); f.textContent = on ? '★ پاراستی' : '☆ پاراستن';
}

// ---------- tools ----------
async function copy() {
  if (!last) return;
  try {
    if (P.Clipboard) await P.Clipboard.write({ string: last.b });
    else await navigator.clipboard.writeText(last.b);
    tap(); toast('هاتە کۆپیکرن');
  } catch { toast('کۆپی نەبوو'); }
}
async function share() {
  if (!last) return;
  const text = last.b + '\n\n— Kurdeng';
  try {
    if (P.Share) await P.Share.share({ text, dialogTitle: 'Kurdeng' });
    else if (navigator.share) await navigator.share({ text });
  } catch {}
}
function toggleFav() {
  if (!last) return;
  let s = store.get('saved', []);
  if (isSaved(last)) s = s.filter(x => !(x.a === last.a && x.b === last.b));
  else s.unshift(last);
  store.set('saved', s); tap(); showResult(last);
}

// ---------- lists ----------
function itemHTML(x) {
  const d = new Date(x.at);
  const esc = s => String(s).replace(/[&<>"]/g, c => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;' }[c]));
  return `<button class="item"><div class="a">${esc(x.a)}</div><div class="b">${esc(x.b)}</div>
    <div class="m">${NAME[x.s] || x.s} ← ${NAME[x.t] || x.t} · ${d.toLocaleDateString('en-GB')}</div></button>`;
}
function renderList(key, el, emptyMsg) {
  const arr = store.get(key, []);
  el.innerHTML = arr.length ? arr.map(itemHTML).join('') : `<div class="empty">${emptyMsg}</div>`;
  [...el.children].forEach((b, i) => b.onclick = () => {
    const x = arr[i]; if (!x) return;
    src = x.s; tgt = x.t; renderLangs();
    $('input').value = x.a; count(); last = x; showResult(x); openPage('p-translate');
  });
}

// ---------- language sheet ----------
function openSheet(which) {
  picking = which; $('sheet').hidden = false; $('lsearch').value = ''; fillSheet('');
}
function fillSheet(q) {
  const cur = picking === 'src' ? src : tgt;
  q = q.trim().toLowerCase();
  $('llist').innerHTML = LANGS.filter(l => !q || l[1].includes(q) || l[2].toLowerCase().includes(q))
    .map(l => `<button data-c="${l[0]}" class="${l[0] === cur ? 'sel' : ''}">${l[1]}<small>${l[2]}</small></button>`).join('');
  [...$('llist').children].forEach(b => b.onclick = () => {
    const c = b.dataset.c;
    if (picking === 'src') { if (c === tgt) tgt = src; src = c; } else { if (c === src) src = tgt; tgt = c; }
    renderLangs(); $('sheet').hidden = true; tap();
  });
}

// ---------- navigation ----------
function openPage(id) {
  document.querySelectorAll('.page').forEach(p => p.classList.toggle('active', p.id === id));
  document.querySelectorAll('.tabs button').forEach(b => b.classList.toggle('on', b.dataset.p === id));
  if (id === 'p-history') renderList('history', $('histList'), 'هێشتا چ وەرگێڕان نینن.<br>تشتەکی وەرگێڕە، دێ ل ڤێرێ دیار بیت.');
  if (id === 'p-saved') renderList('saved', $('savedList'), 'چ تشت نەهاتینە پاراستن.<br>☆ لێ بدە دا وەرگێڕانێ بپارێزی.');
}

function count() { $('count').textContent = $('input').value.length + '/500'; }
function net() { $('net').hidden = navigator.onLine; }

// ---------- init ----------
$('srcBtn').onclick = () => openSheet('src');
$('tgtBtn').onclick = () => openSheet('tgt');
$('swap').onclick = () => {
  [src, tgt] = [tgt, src]; renderLangs(); tap();
  if (last && $('output').textContent) { $('input').value = last.b; count(); }
};
$('go').onclick = go;
$('input').oninput = count;
$('clear').onclick = () => { $('input').value = ''; count(); $('outBox').hidden = true; last = null; };
$('copy').onclick = copy;
$('share').onclick = share;
$('fav').onclick = toggleFav;
$('clearHist').onclick = () => { store.set('history', []); openPage('p-history'); };
$('sheet').onclick = e => { if (e.target.id === 'sheet') $('sheet').hidden = true; };
$('lsearch').oninput = e => fillSheet(e.target.value);
document.querySelectorAll('.tabs button').forEach(b => b.onclick = () => { tap(); openPage(b.dataset.p); });
window.addEventListener('online', net); window.addEventListener('offline', net);

renderLangs(); count(); net();
try { P.SplashScreen && P.SplashScreen.hide(); } catch {}
try { P.StatusBar && P.StatusBar.setStyle({ style: 'DARK' }); } catch {}

if ('serviceWorker' in navigator && location.protocol === 'https:') { navigator.serviceWorker.register('sw.js').catch(() => {}); }
