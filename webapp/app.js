/* 오답노트 웹 버전 (아이폰 학생용).
 * 안드로이드 앱과 같은 서버 함수(analyzeProblem, explainProblem, similarProblems, classroom)를 써요.
 * 문제와 사진은 이 폰 안(IndexedDB)에 저장하고, 선생님에게 보낸 것만 서버에 올라가요. */
(() => {
'use strict';
const CFG = window.ODAP || {};
const $ = (id) => document.getElementById(id);
const app = $('app');
const MARKS = ['①','②','③','④','⑤','⑥','⑦','⑧','⑨','⑩'];
const esc = (s) => String(s ?? '').replace(/[&<>"']/g, (c) => ({'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;',"'":'&#39;'}[c]));

/* 글 속의 $수식$을 예쁘게 */
function math(text) {
  return String(text ?? '').split(/(\$\$[\s\S]+?\$\$|\$[^$\n]+?\$)/).map((p) => {
    const block = p.startsWith('$$') && p.endsWith('$$') && p.length > 4;
    const inline = !block && p.startsWith('$') && p.endsWith('$') && p.length > 2;
    if (!block && !inline) return esc(p).replace(/\*\*(.+?)\*\*/g, '<b>$1</b>');
    const tex = block ? p.slice(2, -2) : p.slice(1, -1);
    try { return window.katex.renderToString(tex, {displayMode: block, throwOnError: false}); }
    catch (_) { return esc(tex); }
  }).join('');
}

let toastT;
function toast(m) {
  const t = $('toast'); t.textContent = m; t.classList.add('on');
  clearTimeout(toastT); toastT = setTimeout(() => t.classList.remove('on'), 2600);
}

/* ───────── 폰 안 저장소 ───────── */
let dbp;
function idb() {
  dbp ??= new Promise((ok, no) => {
    const r = indexedDB.open('odapnote', 1);
    r.onupgradeneeded = () => { r.result.createObjectStore('notes', {keyPath: 'id'}); };
    r.onsuccess = () => ok(r.result); r.onerror = () => no(r.error);
  });
  return dbp;
}
async function tx(mode, fn) {
  const d = await idb();
  return new Promise((ok, no) => {
    const t = d.transaction('notes', mode); const q = fn(t.objectStore('notes'));
    t.oncomplete = () => ok(q && q.result); t.onerror = () => no(t.error); t.onabort = () => no(t.error);
  });
}
let notes = [];
const byId = (id) => notes.find((n) => n.id === id);
const loadNotes = async () => { notes = (await tx('readonly', (s) => s.getAll())).sort((a, b) => b.createdAt - a.createdAt); };
async function putNote(n, sync = true) {
  if (!byId(n.id)) return;              // 그사이 지운 문제는 되살리지 않아요
  await tx('readwrite', (s) => s.put(n));
  if (sync && n.shared) syncLater(n);
}
const ls = {
  get(k) { try { return localStorage.getItem(k) || ''; } catch (_) { return ''; } },
  set(k, v) { try { localStorage.setItem(k, v); } catch (_) {} },
};

/* ───────── 서버 ───────── */
let session = null, signing = null;
class Fail extends Error {}

async function post(url, body, headers = {}, ms = 60000) {
  const c = new AbortController(); const t = setTimeout(() => c.abort(), ms);
  let r;
  try {
    r = await fetch(url, {method: 'POST', headers: {'Content-Type': 'application/json', ...headers}, body: JSON.stringify(body), signal: c.signal});
  } catch (_) { throw new Fail('인터넷 연결을 확인하고 다시 눌러 주세요.'); }
  finally { clearTimeout(t); }
  return {ok: r.ok, status: r.status, json: await r.json().catch(() => ({}))};
}
async function token() {
  if (session && session.exp > Date.now() + 60000) return session.id;
  signing ??= (async () => {
    const saved = ls.get('odap.refresh');
    if (saved) {
      const r = await post('https://securetoken.googleapis.com/v1/token?key=' + CFG.apiKey, {grant_type: 'refresh_token', refresh_token: saved});
      if (r.ok) { keep(r.json.id_token, r.json.refresh_token, r.json.expires_in); return session.id; }
      // 계정이 없어진 때만 새로 만들어요. 잠깐의 오류로 반·이용 기록을 잃지 않게 해요.
      if (!/TOKEN_EXPIRED|USER_NOT_FOUND|INVALID_REFRESH_TOKEN|USER_DISABLED/.test(r.json?.error?.message || '')) throw new Fail('서버에 연결하지 못했어요. 잠시 뒤 다시 눌러 주세요.');
    }
    const r = await post('https://identitytoolkit.googleapis.com/v1/accounts:signUp?key=' + CFG.apiKey, {returnSecureToken: true});
    if (!r.ok) throw new Fail('서버에 연결하지 못했어요. 잠시 뒤 다시 눌러 주세요.');
    keep(r.json.idToken, r.json.refreshToken, r.json.expiresIn);
    return session.id;
  })().finally(() => { signing = null; });
  return signing;
}
function keep(id, refresh, sec) { session = {id, exp: Date.now() + Number(sec) * 1000}; ls.set('odap.refresh', refresh); }

async function call(fn, data, ms) {
  if (CFG.demo) return window.ODAP_DEMO.call(fn, data);
  const id = await token();
  const r = await post(`https://${CFG.region}-${CFG.projectId}.cloudfunctions.net/${fn}`, {data: {...data, lang: 'ko'}}, {Authorization: 'Bearer ' + id}, ms);
  if (!r.ok || r.json.error) {
    const m = r.json?.error?.message;
    throw new Fail(m && /[가-힣]/.test(m) ? m : '처리하지 못했어요. 잠시 뒤 다시 눌러 주세요.');
  }
  return r.json.result;
}
const room = (action, data = {}) => call('classroom', {...data, action});
const say = (e) => (e instanceof Fail ? e.message : '처리하지 못했어요. 다시 눌러 주세요.');

/* ───────── 사진 ───────── */
function loadImg(src) {
  return new Promise((ok, no) => { const i = new Image(); i.onload = () => ok(i); i.onerror = () => no(new Fail('사진을 읽지 못했어요. 다시 찍어 주세요.')); i.src = src; });
}
/** 그림을 긴 쪽 max 픽셀로 줄인 JPEG (data URL) */
function jpeg(img, max, q, r) {
  const s = r || {x: 0, y: 0, w: img.naturalWidth, h: img.naturalHeight};
  const k = Math.min(1, max / Math.max(s.w, s.h));
  const c = document.createElement('canvas');
  c.width = Math.max(1, Math.round(s.w * k)); c.height = Math.max(1, Math.round(s.h * k));
  const g = c.getContext('2d'); g.fillStyle = '#fff'; g.fillRect(0, 0, c.width, c.height);
  g.drawImage(img, s.x, s.y, s.w, s.h, 0, 0, c.width, c.height);
  return c.toDataURL('image/jpeg', q);
}
const b64 = (dataUrl) => dataUrl.slice(dataUrl.indexOf(',') + 1);

/* 문제 범위 자르기: box는 사진 안에서의 비율(0~1) */
let shot = null, box = null;
async function openCrop(file) {
  const url = URL.createObjectURL(file);
  try { shot = await loadImg(url); } catch (e) { URL.revokeObjectURL(url); toast(say(e)); return; }
  $('cropImg').src = url; $('crop').hidden = false; $('toast').classList.remove('on');
  box = {x: .06, y: .25, w: .88, h: .5};
  await $('cropImg').decode().catch(() => {});
  drawBox();
}
function closeCrop() { if (shot) URL.revokeObjectURL(shot.src); shot = null; $('crop').hidden = true; $('cropImg').removeAttribute('src'); }
function frame() {
  const i = $('cropImg').getBoundingClientRect(), s = $('stage').getBoundingClientRect();
  return {x: i.left - s.left, y: i.top - s.top, w: i.width, h: i.height};
}
function drawBox() {
  if (!shot) return;
  const f = frame(), b = $('box').style;
  b.left = f.x + box.x * f.w + 'px'; b.top = f.y + box.y * f.h + 'px'; b.width = box.w * f.w + 'px'; b.height = box.h * f.h + 'px';
}
let drag = null;
$('box').addEventListener('pointerdown', (e) => {
  e.preventDefault(); $('box').setPointerCapture(e.pointerId);
  drag = {id: e.pointerId, h: e.target.dataset.h || 'move', x: e.clientX, y: e.clientY, b: {...box}};
});
$('box').addEventListener('pointermove', (e) => {
  if (!drag || e.pointerId !== drag.id) return;
  const f = frame(), dx = (e.clientX - drag.x) / f.w, dy = (e.clientY - drag.y) / f.h, b = drag.b, m = .06;
  const cl = (v, lo, hi) => Math.min(hi, Math.max(lo, v));
  if (drag.h === 'move') { box = {...b, x: cl(b.x + dx, 0, 1 - b.w), y: cl(b.y + dy, 0, 1 - b.h)}; }
  else {
    let l = b.x, t = b.y, r = b.x + b.w, d = b.y + b.h;
    if (drag.h.includes('w')) l = cl(l + dx, 0, r - m); else r = cl(r + dx, l + m, 1);
    if (drag.h.includes('n')) t = cl(t + dy, 0, d - m); else d = cl(d + dy, t + m, 1);
    box = {x: l, y: t, w: r - l, h: d - t};
  }
  drawBox();
});
for (const ev of ['pointerup', 'pointercancel']) $('box').addEventListener(ev, () => { drag = null; });
addEventListener('resize', drawBox);
$('cropNo').onclick = closeCrop;
$('cropYes').onclick = async () => {
  if (!shot) return;
  const b = $('cropYes'); b.disabled = true;
  try {
    const W = shot.naturalWidth, H = shot.naturalHeight;
    const n = {
      id: 'w' + Date.now(), createdAt: Date.now(),
      image: jpeg(shot, 1600, .85, {x: box.x * W, y: box.y * H, w: box.w * W, h: box.h * H}),
      context: jpeg(shot, 1200, .7), choices: [], similar: [],
    };
    await tx('readwrite', (s) => s.put(n));
    notes.unshift(n); closeCrop();
    navigator.storage?.persist?.().catch(() => {});
    organize(n); go('#/n/' + n.id);
  } catch (e) { toast(e instanceof Fail ? e.message : '저장하지 못했어요. 폰의 저장 공간을 확인해 주세요.'); }
  finally { b.disabled = false; }
};
for (const id of ['cam', 'album']) $(id).addEventListener('change', (e) => { const f = e.target.files[0]; e.target.value = ''; if (f) openCrop(f); });

/* ───────── AI ───────── */
const busy = new Set(), errs = new Map();
async function work(key, n, fn) {
  if (busy.has(key)) return;
  busy.add(key); errs.delete(key); draw();
  try { await fn(); } catch (e) { errs.set(key, say(e)); }
  finally { busy.delete(key); draw(); }
}
const organize = (n) => work(n.id + ':org', n, async () => {
  const f = new Map();
  for (const o of notes) if (o.subject) f.set(folderOf(o), {level: o.level || '', subject: o.subject});
  const d = await call('analyzeProblem', {imageBase64: b64(n.image), ...(n.context ? {contextImageBase64: b64(n.context)} : {}), existingFolders: [...f.values()]}, 200000);
  Object.assign(n, {
    level: /알 ?수 ?없|미상|불명|모름|판단 불가|unknown/i.test(d.level || '') || !d.level ? '기타' : d.level.trim(),
    levelKind: d.levelKind, subject: d.subject, unit: d.unit, difficulty: d.difficulty, stem: d.stem,
    choices: d.choices || [], hasFigure: !!d.hasFigure, confidentRead: d.confident !== false,
  });
  delete n.context;                       // 다 정리했으면 큰 사진은 지워 폰 공간을 아껴요
  await putNote(n);
});
const problem = (n) => ({
  stem: n.stem || '', choices: n.choices, level: n.level, subject: n.subject, unit: n.unit, difficulty: n.difficulty,
  ...(n.hasFigure ? {imageBase64: b64(n.image)} : {}),
});
const explain = (n) => work(n.id + ':exp', n, async () => {
  const d = await call('explainProblem', problem(n), 310000);
  Object.assign(n, {answer: d.answer, explanation: d.explanation, confident: d.confident});
  await putNote(n);
});
const similar = (n, easy) => work(n.id + ':sim', n, async () => {
  const d = await call('similarProblems', {...problem(n), stage: easy ? 'easy' : 'core'}, 310000);
  const got = (d.problems || []).map((p) => ({...p, choices: p.choices || [], picked: null, correct: null, open: false}));
  if (!got.length) throw new Fail('유사문제를 만들지 못했어요. 다시 눌러 주세요.');
  n.similar = easy ? [...n.similar.filter((p) => p.kind !== 'easier'), ...got] : got;
  await putNote(n);
});
function reviewed(n) {
  if (n.reviewedAt) return true;
  if (!n.similar.length || n.similar.some((p) => p.correct === null)) return false;
  const e = n.similar.filter((p) => p.kind === 'easier');
  return (e.length ? e : n.similar).every((p) => p.correct);
}

/* ───────── 반 ───────── */
let classes = [], comments = {}, classState = 'idle';
async function refreshClass() {
  if (!CFG.demo && !ls.get('odap.refresh')) { classState = 'ready'; return; }
  classState = 'loading';
  try {
    classes = (await room('myClasses')).classes || [];
    const s = (await room('myShared')).notes || {};
    comments = Object.fromEntries(Object.entries(s).map(([k, v]) => [k, v.comments || []]));
    classState = 'ready';
  } catch (_) { classState = 'error'; }
  draw();
}
const fields = (n) => ({
  noteId: n.id, toTeacher: !!n.shared, level: n.level, subject: n.subject, unit: n.unit, stem: n.stem, choices: n.choices,
  answer: n.answer, explanation: n.explanation, ocrText: '', createdAt: n.createdAt, reviewed: reviewed(n),
  reviewedAt: n.reviewedAt || (reviewed(n) ? Date.now() : null),
  similarTotal: n.similar.filter((p) => p.correct !== null).length, similarCorrect: n.similar.filter((p) => p.correct).length,
});
const timers = {};
function syncLater(n) {
  clearTimeout(timers[n.id]);
  timers[n.id] = setTimeout(() => { if (n.shared && byId(n.id)) room('shareNote', fields(n)).catch(() => {}); }, 2000);
}
const share = (n) => work(n.id + ':share', n, async () => {
  const small = jpeg(await loadImg(n.image), 1000, .6);
  const r = await room('shareNote', {...fields(n), toTeacher: true, initial: true, imageBase64: b64(small)});
  n.shared = true; await putNote(n, false);
  toast(`${(r.to || []).map((c) => c.teacherName + ' 선생님').join(', ') || '선생님'}께 보냈어요`);
});
const unshare = (n) => work(n.id + ':share', n, async () => {
  clearTimeout(timers[n.id]);
  await room('unshareNote', {noteId: n.id}); n.shared = false; await putNote(n, false); toast('보내기를 취소했어요');
});

/* ───────── 화면 ───────── */
const folderOf = (n) => (n.subject ? `${n.level || '기타'} › ${n.subject}` : '정리 전');
const day = (t) => { const d = new Date(t); return `${d.getMonth() + 1}월 ${d.getDate()}일`; };
const go = (h) => { if (location.hash === h) draw(); else location.hash = h; };
const CHEV = '<svg class="chev" width="10" height="18" viewBox="0 0 10 18" fill="none" stroke="currentColor" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="m1.5 1.5 7 7.500-7 7.500"/></svg>';
const CAM = '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linejoin="round" aria-hidden="true"><path d="M4 8h3.200l1.600-2.800h6.400L16.800 8H20a1 1 0 0 1 1 1v9.500a1 1 0 0 1-1 1H4a1 1 0 0 1-1-1V9a1 1 0 0 1 1-1z"/><circle cx="12" cy="13.200" r="3.500"/></svg>';
const bar = (title, back) => `<header class="bar"><div class="bar-in"><button class="back" data-go="${esc(back)}"><svg width="10" height="18" viewBox="0 0 10 18" fill="none" stroke="currentColor" stroke-width="2.200" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="m8.500 1.500-7 7.500 7 7.500"/></svg>&nbsp;뒤로</button><h1>${esc(title)}</h1></div></header>`;
const wait = (t) => `<div class="wait"><span class="spin"></span><span>${t}</span></div>`;
const oops = (k) => (errs.has(k) ? `<p class="err" role="alert">${esc(errs.get(k))}</p>` : '');

const UA = navigator.userAgent;
const isIOS = /iPhone|iPad|iPod/.test(UA) || (/Macintosh/.test(UA) && navigator.maxTouchPoints > 1);
const standalone = matchMedia('(display-mode: standalone)').matches || navigator.standalone === true;
function installTip() {
  if (CFG.demo || standalone) return '';
  if (/KAKAOTALK/i.test(UA)) return `<div class="tip"><b>먼저 ${isIOS ? '사파리' : '크롬'}로 열어 주세요</b>카톡 안에서는 앱처럼 설치할 수 없어요.<br><button class="btn gold full" data-act="external">밖에서 열기</button></div>`;
  if (isIOS) return '<div class="tip"><b>쓰기 전에 홈 화면에 추가해 주세요</b><ol><li>공유 버튼(네모에 위쪽 화살표)을 눌러요</li><li>‘홈 화면에 추가’를 누르고 ‘추가’를 눌러요</li><li>이제 홈 화면의 오답노트 아이콘으로 열어요</li></ol>여기서 저장한 문제는 홈 화면 앱으로 옮겨지지 않아요.</div>';
  return '';
}

function home() {
  const g = new Map();
  for (const n of notes) { const k = folderOf(n); g.set(k, [...(g.get(k) || []), n]); }
  const keys = [...g.keys()].sort((a, b) => (a === '정리 전' ? -1 : b === '정리 전' ? 1 : a.localeCompare(b, 'ko')));
  return `<div class="hero"><div class="wrap">
    <div class="hero-top"><button class="pill" data-go="#/class">${classes.length ? esc(classes[0].name) : '우리 반 들어가기'}</button></div>
    <h1>오답노트</h1><p>틀린 문제를 찍고, 다시 풀어 보세요</p>
    <button class="shoot" data-act="cam">${CAM}틀린 문제 찍기</button>
    <button class="album" data-act="album">앨범에서 사진 고르기</button>
  </div></div>
  <div class="wrap body">${installTip()}
    ${classState === 'ready' && !classes.length ? '<div class="tip"><b>선생님께 반 코드를 받아 주세요</b>코드 6자리를 넣으면 문제를 찍을 수 있어요.<button class="btn gold full" data-go="#/class">반 코드 넣기</button></div>' : ''}
    <h2 class="h2">내 오답</h2>
    ${keys.length ? `<ul class="folders">${keys.map((k) => { const a = g.get(k), left = a.filter((n) => !reviewed(n)).length;
      return `<li><button class="row" data-go="#/f/${esc(encodeURIComponent(k))}"><span class="nm">${esc(k)}</span><span class="ct">${left ? `남은 문제 ${left}개` : '모두 복습했어요'}</span>${CHEV}</button></li>`; }).join('')}</ul>`
    : '<div class="empty"><b>아직 저장한 문제가 없어요</b>위의 노란 버튼으로 첫 문제를 찍어 보세요.</div>'}
    <p class="foot">문제와 사진은 이 폰에 저장돼요. AI 정리와 해설을 받을 때만 사진을 서버로 보내고, 선생님은 내가 보낸 문제만 볼 수 있어요. 만 14세 미만은 부모님께 먼저 허락받아 주세요.</p>
  </div>`;
}

function folder(name) {
  const a = notes.filter((n) => folderOf(n) === name), u = new Map();
  for (const n of a) { const k = n.unit || ''; u.set(k, [...(u.get(k) || []), n]); }
  return bar(name, '#/') + `<div class="wrap page">${a.length ? [...u].map(([k, v]) => `${k ? `<h2 class="unit">${esc(k)}</h2>` : ''}${v.map((n) => `
    <button class="note" data-go="#/n/${esc(n.id)}"><img src="${n.image}" alt=""><span class="tx"><span class="st">${n.stem ? math(n.stem) : busy.has(n.id + ':org') ? '정리하고 있어요' : '아직 정리하지 않은 문제'}</span>
    <span class="sub">${day(n.createdAt)}${reviewed(n) ? ' · <span class="done">복습 완료</span>' : ''}${n.shared ? ' · 선생님께 보냄' : ''}${(comments[n.id] || []).length ? ' · 선생님 말씀 있음' : ''}</span></span></button>`).join('')}`).join('')
    : '<div class="empty"><b>이 폴더에는 문제가 없어요</b></div>'}</div>`;
}

const KIND = {twin: '숫자를 바꾼 문제', variant: '조건을 바꾼 문제', harder: '한 단계 어려운 문제', easier: '쉬운 문제로 다시'};
function simCard(n, p, i) {
  const solved = p.correct !== null, show = solved || p.open;
  const opts = p.choices.length
    ? p.choices.map((c, j) => `<button class="opt ${solved && j === p.answerIndex ? 'right' : solved && j === p.picked ? 'wrong' : ''}" ${solved ? 'disabled' : ''} data-act="pick" data-i="${i}" data-j="${j}"><span>${MARKS[j]}</span><span>${math(c)}</span></button>`).join('')
    : (show ? '' : `<button class="btn full" style="margin-top:14px" data-act="open" data-i="${i}">다 풀었어요, 정답 보기</button>`);
  return `<article class="card sim"><h2>${i + 1}번 · ${KIND[p.kind] || '유사문제'}</h2><div class="stem">${math(p.stem)}</div>${opts}
    ${solved ? `<p class="verdict ${p.correct ? 'y' : 'n'}">${p.correct ? '맞았어요!' : '아쉬워요. 풀이를 보고 다시 생각해 봐요.'}</p>` : ''}
    ${show ? `<p style="margin-top:12px"><b>정답</b> ${math(p.answer)}</p><div class="expl">${math(p.explanation)}</div>` : ''}
    ${show && !solved ? `<div class="acts"><button class="btn" data-act="self" data-i="${i}" data-ok="0">틀렸어요</button><button class="btn navy" data-act="self" data-i="${i}" data-ok="1">맞았어요</button></div>` : ''}</article>`;
}

let showAns = {}, showExp = {};
function detail(id) {
  const n = byId(id);
  if (!n) return bar('오답', '#/') + '<div class="wrap page"><div class="empty"><b>지운 문제예요</b></div></div>';
  const k = (s) => id + ':' + s, orgBusy = busy.has(k('org')), back = '#/f/' + encodeURIComponent(folderOf(n));
  let h = bar(folderOf(n), back) + '<div class="wrap page">';
  if (!n.subject) {
    h += `<div class="card">${orgBusy ? wait('AI가 문제를 읽고 과목별로 정리하고 있어요') : '<p>아직 정리하지 않은 문제예요.</p>'}${oops(k('org'))}<img class="photo" src="${n.image}" alt="찍은 문제"></div>
      ${orgBusy ? '' : '<div class="acts"><button class="btn navy wide" data-act="org">정리하기</button></div>'}`;
  } else {
    h += `<div class="card"><p class="where">${esc(n.unit || '')}</p><div class="stem">${math(n.stem)}</div>
      ${n.choices.length ? `<ol class="choices">${n.choices.map((c, i) => `<li><span>${MARKS[i] || ''}</span><span>${math(c)}</span></li>`).join('')}</ol>` : ''}
      ${n.hasFigure ? `<img class="photo" src="${n.image}" alt="찍은 문제">` : `<details><summary>찍은 사진 보기</summary><img class="photo" src="${n.image}" alt="찍은 문제"></details>`}
      ${n.confidentRead === false ? '<p class="caution">사진이 흐려서 글자가 다를 수 있어요. 찍은 사진과 맞춰 보세요.</p>' : ''}</div>`;
    h += `<div class="acts"><button class="btn" data-act="ans" aria-expanded="${!!showAns[id]}">${showAns[id] && n.answer ? '정답 가리기' : '정답'}</button><button class="btn" data-act="exp" aria-expanded="${!!showExp[id]}">${showExp[id] && n.answer ? '해설 가리기' : '해설'}</button>
      ${n.similar.length ? '' : `<button class="btn gold wide" data-act="sim" ${busy.has(k('sim')) ? 'disabled' : ''}>유사문제로 복습하기</button>`}</div>`;
    if (busy.has(k('exp'))) h += `<div class="card panel">${wait('선생님처럼 풀이를 쓰고 있어요. 1분쯤 걸릴 수 있어요')}</div>`;
    h += oops(k('exp'));
    if (n.answer && showAns[id]) h += `<div class="card panel"><h2>정답</h2><p class="ans">${math(n.answer)}</p></div>`;
    if (n.answer && showExp[id]) h += `<div class="card panel"><h2>해설</h2><div class="expl">${math(n.explanation)}</div><p class="caution">${n.confident === false ? '문제가 잘려 있어 정답이 확실하지 않아요. ' : ''}AI 풀이는 틀릴 수 있어요. 이상하면 선생님께 물어보세요.</p></div>`;
    if (n.similar.length) h += `<h2 class="h2" style="margin-top:24px">유사문제</h2>` + n.similar.map((p, i) => simCard(n, p, i)).join('');
    const core = n.similar.filter((p) => p.kind !== 'easier');
    if (core.length && core.every((p) => p.correct !== null) && core.some((p) => !p.correct) && !n.similar.some((p) => p.kind === 'easier'))
      h += `<button class="btn gold full" data-act="easy" ${busy.has(k('sim')) ? 'disabled' : ''}>쉬운 문제 2개로 다시 잡기</button>`;
    if (busy.has(k('sim'))) h += `<div class="card panel" style="margin-top:12px">${wait('새 문제를 만들고 있어요. 1분쯤 걸릴 수 있어요')}</div>`;
    h += oops(k('sim'));
    const cm = comments[id] || [];
    if (cm.length) h += `<h2 class="h2" style="margin-top:24px">선생님 말씀</h2>` + cm.map((c) => `<div class="comment"><b>${esc(c.teacherName)} 선생님</b><br>${esc(c.text)}</div>`).join('');
    h += `<div class="acts" style="margin-top:24px">${classes.length ? `<button class="btn wide" data-act="${n.shared ? 'unshare' : 'share'}" ${busy.has(k('share')) ? 'disabled' : ''}>${busy.has(k('share')) ? '잠시만요' : n.shared ? '선생님께 보낸 것 취소' : '선생님께 보내기'}</button>` : ''}
      <button class="btn wide" data-act="rev">${n.reviewedAt ? '복습 완료 취소' : '복습 완료로 표시'}</button></div>` + oops(k('share'));
  }
  return h + '<div style="text-align:center"><button class="btn text del" data-act="del">이 문제 지우기</button></div></div>';
}

let joinErr = '', joining = false;
function classPage() {
  let h = bar('우리 반', '#/') + '<div class="wrap page">';
  if (classState === 'loading' && !classes.length) h += `<div class="card panel">${wait('반을 확인하고 있어요')}</div>`;
  if (classState === 'error') h += '<p class="err">반을 확인하지 못했어요. 인터넷 연결을 확인하고 이 화면을 다시 열어 주세요.</p>';
  for (const c of classes) h += `<div class="card panel"><h2>${esc(c.name)}</h2><p>${esc(c.teacherName)} 선생님 · ${esc(c.subject || '모든 과목')}</p><button class="btn text del" style="padding:0" data-act="leave" data-id="${esc(c.id)}">반에서 나가기</button></div>`;
  return h + `<form class="card" id="join"><h2 class="h2">${classes.length ? '다른 반 들어가기' : '선생님께 받은 코드를 넣어 주세요'}</h2>
    <label class="field">반 코드 6자리<input class="code" name="code" inputmode="numeric" autocomplete="off" maxlength="6" placeholder="000000" required></label>
    <label class="field">이름 또는 별명<input name="name" maxlength="30" autocomplete="off" value="${esc(ls.get('odap.name'))}" placeholder="선생님이 알아볼 수 있게" required></label>
    ${joinErr ? `<p class="err" role="alert">${esc(joinErr)}</p>` : ''}
    <button class="btn navy full" ${joining ? 'disabled' : ''}>${joining ? '들어가는 중' : '반에 들어가기'}</button></form></div>`;
}

let lastHash = null;
function draw() {
  const h = location.hash || '#/', m = h.match(/^#\/(\w*)\/?(.*)$/) || [], keepForm = h === lastHash && document.activeElement?.closest?.('#join');
  if (keepForm && !joining && !joinErr) return;      // 글자를 넣는 중에는 화면을 바꾸지 않아요
  const y = scrollY;
  app.innerHTML = m[1] === 'f' ? folder(decodeURIComponent(m[2])) : m[1] === 'n' ? detail(m[2]) : m[1] === 'class' ? classPage() : home();
  scrollTo(0, h === lastHash ? y : 0);
  lastHash = h;
}

app.addEventListener('click', async (e) => {
  const b = e.target.closest('[data-go],[data-act]'); if (!b) return;
  if (b.dataset.go) { go(b.dataset.go); return; }
  const a = b.dataset.act, id = location.hash.split('/')[2], n = byId(id), p = n?.similar[b.dataset.i];
  if ((a === 'cam' || a === 'album') && classState === 'ready' && !classes.length) { go('#/class'); toast('먼저 선생님 반에 들어가 주세요'); }
  else if (a === 'cam' || a === 'album') $(a).click();
  else if (a === 'external') location.href = 'kakaotalk://web/openExternal?url=' + encodeURIComponent(location.href);
  else if (a === 'org') organize(n);
  else if (a === 'ans' || a === 'exp') {
    const s = a === 'ans' ? showAns : showExp;
    if (n.answer) { s[id] = !s[id]; draw(); } else { s[id] = true; explain(n); }
  }
  else if (a === 'sim') similar(n, false);
  else if (a === 'easy') similar(n, true);
  else if (a === 'open') { p.open = true; await putNote(n, false); draw(); }
  else if (a === 'pick' && p.correct === null) { p.picked = +b.dataset.j; p.correct = p.picked === p.answerIndex; await putNote(n); draw(); }
  else if (a === 'self' && p.correct === null) { p.correct = b.dataset.ok === '1'; await putNote(n); draw(); }
  else if (a === 'rev') { n.reviewedAt = n.reviewedAt ? null : Date.now(); await putNote(n); draw(); }
  else if (a === 'share') share(n);
  else if (a === 'unshare') unshare(n);
  else if (a === 'del') {
    if (b.dataset.sure) {
      const back = '#/f/' + encodeURIComponent(folderOf(n));
      clearTimeout(timers[id]); notes = notes.filter((x) => x.id !== id);
      await tx('readwrite', (s) => s.delete(id));
      if (n.shared) room('unshareNote', {noteId: id}).catch(() => {});
      go(notes.some((x) => folderOf(x) === folderOf(n)) ? back : '#/'); toast('지웠어요');
    } else { b.dataset.sure = 1; b.textContent = '한 번 더 누르면 지워요. 되돌릴 수 없어요'; }
  }
  else if (a === 'leave') {
    if (!b.dataset.sure) { b.dataset.sure = 1; b.textContent = '한 번 더 누르면 나가요'; return; }
    try { await room('leaveClass', {classId: b.dataset.id}); await refreshClass(); } catch (x) { toast(say(x)); }
  }
});
app.addEventListener('submit', async (e) => {
  e.preventDefault(); if (joining) return;
  const code = e.target.code.value.replace(/\D/g, ''), name = e.target.name.value.trim();
  ls.set('odap.name', name); joinErr = '';
  if (code.length !== 6) { joinErr = '코드는 숫자 6자리예요.'; draw(); return; }
  joining = true; draw();
  try { const r = await room('joinClass', {code, studentName: name}); joining = false; await refreshClass(); toast(`${r.class.name}에 들어갔어요`); go('#/'); }
  catch (x) { joinErr = say(x); }
  finally { joining = false; draw(); joinErr = ''; }
});
addEventListener('hashchange', () => { if (location.hash === '#/class' && classState !== 'loading') refreshClass(); draw(); });

(async () => {
  if (CFG.demo) { const d = document.createElement('div'); d.className = 'demo'; d.textContent = '미리보기예요. 서버에 연결하지 않고, 예시 문제로 보여 드려요.'; document.body.prepend(d); }
  try {
    await loadNotes();
    if (CFG.demo && !notes.length) { for (const n of await window.ODAP_DEMO.seed()) await tx('readwrite', (s) => s.put(n)); await loadNotes(); }
  } catch (_) { toast('이 브라우저에서는 저장할 수 없어요. 개인정보 보호 모드를 꺼 주세요.'); }
  draw(); refreshClass();
})();
})();
