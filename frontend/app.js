'use strict';
/* Solidity From Real Projects — integrated frontend.
   Content comes from manifest.json; checking from checker/server.py.
   Answers are fetched only when the learner explicitly reveals one. */

const $ = (sel, root) => (root || document).querySelector(sel);
const $$ = (sel, root) => Array.from((root || document).querySelectorAll(sel));
const esc = (s) => String(s == null ? '' : s)
  .replace(/&/g, '&amp;').replace(/</g, '&lt;').replace(/>/g, '&gt;')
  .replace(/"/g, '&quot;').replace(/'/g, '&#39;');
const pad2 = (n) => String(n).padStart(2, '0');

/* Render lesson prose: paragraphs + `inline code`, everything escaped first. */
function prose(text) {
  return String(text || '').split(/\n\s*\n/).map((para) => {
    const html = esc(para.trim().replace(/\s*\n\s*/g, ' '))
      .replace(/`([^`]+)`/g, '<code>$1</code>');
    return html ? `<p>${html}</p>` : '';
  }).join('');
}
function inline(text) {
  return esc(String(text || '').replace(/\s*\n\s*/g, ' '))
    .replace(/`([^`]+)`/g, '<code>$1</code>');
}

/* ---------- persistent state ---------- */
const LS_KEY = 'solidity-real-projects:v1';
let store = { completedChapters: [], codeByChapter: {}, hintsRevealed: {}, lastChapterId: null, supportShared: false, firstChapterSupportShown: false, firstChapterSupportPending: false };
try {
  const raw = localStorage.getItem(LS_KEY);
  if (raw) store = Object.assign(store, JSON.parse(raw));
} catch (e) { /* private mode etc: run without persistence */ }
function save() {
  try { localStorage.setItem(LS_KEY, JSON.stringify(store)); } catch (e) {}
}
const isDone = (id) => store.completedChapters.includes(id);

/* ---------- course data ---------- */
let manifest = null;
let chapters = [];           // flat, in order
let byId = {};
let checkerOnline = null;    // null unknown, true, false

const TRACKS = [
  { id: 'foundations', code: 'TRACK 01', title: 'Core Solidity & Wallets',
    subtitle: 'State, mappings, ERC-20 mechanics and a Safe-style multisig.',
    lessons: [1, 2, 3] },
  { id: 'defi', code: 'TRACK 02', title: 'DeFi Primitives',
    subtitle: 'AMM reserves and LP shares, lending health factors, and reading oracle prices safely.',
    lessons: [4, 5, 6] },
  { id: 'bridges-upgrades', code: 'TRACK 03', title: 'Bridges & Upgrades',
    subtitle: 'Cross-chain messaging, replay protection, proxies and upgrade authority.',
    lessons: [7, 8] },
  { id: 'accounts-governance', code: 'TRACK 04', title: 'Accounts & Governance',
    subtitle: 'Account abstraction, session keys, delegation, timelocks and staking.',
    lessons: [9, 10] }
];
const trackOfLesson = (n) => TRACKS.find((t) => t.lessons.includes(n));

async function loadManifest() {
  for (const url of ['/manifest', 'manifest.json', '../manifest.json']) {
    try {
      const r = await fetch(url);
      if (r.ok) { manifest = await r.json(); break; }
    } catch (e) { /* try next */ }
  }
  if (!manifest) throw new Error('manifest not found');
  chapters = manifest.lessons.flatMap((l) => l.chapters);
  byId = Object.fromEntries(chapters.map((c) => [c.id, c]));
}
async function probeChecker() {
  try {
    const r = await fetch('/health');
    checkerOnline = r.ok;
  } catch (e) { checkerOnline = false; }
  return checkerOnline;
}

const doneCount = () => chapters.filter((c) => isDone(c.id)).length;
const firstIncomplete = () => chapters.find((c) => !isDone(c.id)) || null;
const lessonProjects = (lesson) =>
  Array.from(new Set(lesson.chapters.flatMap((c) => c.projects)));
const chapterLabel = (c) => `${c.lesson}.${c.chapter}`;
const diffClass = (d) => d === 'advanced' ? 'text-warning'
  : d === 'intermediate' ? 'text-syntax-keyword' : 'text-on-surface-muted';
const chip = (name, extra) =>
  `<span class="px-sm py-xs rounded-sm bg-surface border border-border-hairline font-code text-label-sm text-on-surface-muted ${extra || ''}">${esc(name)}</span>`;

/* ---------- creator / feedback links ---------- */
const CREATOR = {
  github: 'https://github.com/ozayyyy',
  repo: 'https://github.com/ozayyyy/LearnSolidity',
  issues: 'https://github.com/ozayyyy/LearnSolidity/issues',
  x: 'https://x.com/sama_pwn',
  linkedin: 'https://www.linkedin.com/in/muhammad-osama-asghar-4217a419a/'
};
const iconGithub = '<svg class="w-4 h-4 shrink-0" viewBox="0 0 24 24" fill="currentColor" aria-hidden="true"><path d="M12 .5C5.65.5.5 5.65.5 12c0 5.08 3.29 9.39 7.86 10.91.58.11.79-.25.79-.55v-2.15c-3.2.7-3.87-1.36-3.87-1.36-.52-1.33-1.28-1.68-1.28-1.68-1.04-.71.08-.7.08-.7 1.15.08 1.76 1.19 1.76 1.19 1.03 1.76 2.69 1.25 3.35.96.1-.75.4-1.25.72-1.54-2.55-.29-5.23-1.28-5.23-5.68 0-1.26.45-2.28 1.19-3.09-.12-.29-.52-1.46.11-3.05 0 0 .97-.31 3.17 1.18a11 11 0 0 1 5.78 0c2.2-1.49 3.17-1.18 3.17-1.18.63 1.59.23 2.76.11 3.05.74.81 1.19 1.83 1.19 3.09 0 4.41-2.69 5.38-5.25 1.28.41.36.78 1.06.78 2.15v3.19c0 .31.21.67.8.55A11.51 11.51 0 0 0 23.5 12C23.5 5.65 18.35.5 12 .5z"/></svg>';
const iconX = '<svg class="w-3.5 h-3.5 shrink-0" viewBox="0 0 24 24" fill="currentColor" aria-hidden="true"><path d="M18.9 1.15h3.68l-8.04 9.19L24 22.85h-7.41l-5.8-7.58-6.64 7.58H.47l8.6-9.83L0 1.15h7.59l5.24 6.93 6.07-6.93zm-1.29 19.5h2.04L6.49 3.24H4.3l13.31 17.41z"/></svg>';
const iconLinkedIn = '<svg class="w-4 h-4 shrink-0" viewBox="0 0 24 24" fill="currentColor" aria-hidden="true"><path d="M20.45 20.45h-3.55v-5.57c0-1.33-.03-3.04-1.85-3.04-1.86 0-2.14 1.45-2.14 2.94v5.67H9.35V9h3.41v1.56h.05c.47-.9 1.63-1.85 3.36-1.85 3.6 0 4.27 2.37 4.27 5.46v6.28zM5.34 7.43a2.06 2.06 0 1 1 0-4.12 2.06 2.06 0 0 1 0 4.12zM7.12 20.45H3.56V9h3.56v11.45zM22.22 0H1.77C.79 0 0 .77 0 1.72v20.55C0 23.23.79 24 1.77 24h20.45c.98 0 1.78-.77 1.78-1.73V1.72C24 .77 23.2 0 22.22 0z"/></svg>';
const extLink = (href, label, icon, primary, attrs) =>
  `<a href="${href}" target="_blank" rel="noopener" ${attrs || ''} class="px-md py-sm min-h-9 inline-flex items-center gap-sm rounded-sm font-label text-label-md transition-colors duration-state-change ${primary
    ? 'bg-primary text-on-primary font-semibold hover:brightness-110'
    : 'bg-surface-raised border border-border-hairline text-on-surface hover:border-primary hover:text-primary'}">${icon || ''}<span>${label}</span></a>`;

function feedbackFooterHtml() {
  return `
      <footer aria-label="Feedback and creator links" class="pt-xl border-t border-border-hairline flex flex-col sm:flex-row sm:items-center justify-between gap-lg">
        <div class="flex flex-col gap-xs max-w-md">
          <p class="font-code text-label-sm uppercase text-on-surface-muted">Feedback</p>
          <p class="font-title text-title-md text-on-surface">Built by Osama Asghar</p>
          <p class="font-body text-body-sm text-on-surface-muted">Found an error, an unclear chapter, or have an idea for a lesson? Feedback helps make the course better for the next learner.</p>
        </div>
        <div class="flex flex-wrap gap-sm shrink-0">
          ${extLink(CREATOR.issues, 'Give feedback on GitHub', iconGithub, true)}
          ${extLink(CREATOR.github, 'GitHub', iconGithub)}
          ${extLink(CREATOR.x, 'Follow on X', iconX)}
        </div>
      </footer>`;
}

function supportBlockHtml(shareText) {
  /* Once a learner clicks a share button, remember it in localStorage and
     never show the support block again. Clicking is the best signal a
     local app gets; whether they finished posting on X/LinkedIn cannot
     be observed from here. */
  if (store.supportShared) return '';
  const shareX = 'https://x.com/intent/post?text=' + encodeURIComponent(shareText) +
    '&url=' + encodeURIComponent(CREATOR.repo);
  const shareLinkedIn = 'https://www.linkedin.com/sharing/share-offsite/?url=' +
    encodeURIComponent(CREATOR.repo);
  return `
    <section aria-label="Support the creator" class="rounded-md bg-surface border border-border-hairline border-l-2 border-l-primary p-lg flex flex-col gap-md">
      <div class="flex flex-col gap-xs">
        <h3 class="font-title text-title-md text-on-surface">Enjoying this? Support the creator by sharing it.</h3>
        <p class="font-body text-body-sm text-on-surface-muted">Sharing helps other developers find the course. Following the creator is the other easy way to support the work.</p>
      </div>
      <div class="flex flex-wrap gap-sm">
        ${extLink(shareX, 'Share on X', iconX, true, 'data-support-share')}
        ${extLink(shareLinkedIn, 'Share on LinkedIn', iconLinkedIn, false, 'data-support-share')}
      </div>
      <div class="flex flex-wrap items-center gap-x-lg gap-y-sm pt-xs border-t border-border-hairline">
        <a href="${CREATOR.x}" target="_blank" rel="noopener" class="inline-flex items-center gap-sm font-label text-label-md text-on-surface-muted hover:text-primary transition-colors duration-state-change">${iconX}<span>Follow @sama_pwn on X</span></a>
        <a href="${CREATOR.linkedin}" target="_blank" rel="noopener" class="inline-flex items-center gap-sm font-label text-label-md text-on-surface-muted hover:text-primary transition-colors duration-state-change">${iconLinkedIn}<span>Connect on LinkedIn</span></a>
        <a href="${CREATOR.repo}" target="_blank" rel="noopener" class="inline-flex items-center gap-sm font-label text-label-md text-on-surface-muted hover:text-primary transition-colors duration-state-change">${iconGithub}<span>Star on GitHub</span></a>
      </div>
    </section>`;
}

/* ---------- router ---------- */
function route() {
  const hash = location.hash.replace(/^#\/?/, '');
  closeOverlay();
  if (!hash || hash === 'course') return renderMap(null);
  const tm = hash.match(/^track\/([\w-]+)$/);
  if (tm && TRACKS.some((t) => t.id === tm[1])) return renderMap(tm[1]);
  if (/^L\d{2}C\d{2}$/i.test(hash)) {
    const ch = byId[hash.toUpperCase()];
    if (ch) return renderChapter(ch);
  }
  const lm = hash.match(/^lesson-complete\/(\d+)$/);
  if (lm) { renderMap(null); return showLessonComplete(Number(lm[1])); }
  if (hash === 'course-complete') { renderMap(null); return showCourseComplete(); }
  renderMap(null);
}
window.addEventListener('hashchange', route);
const go = (hash) => { if (location.hash === hash) route(); else location.hash = hash; };

/* ================= COURSE MAP  =================
   Directory of 4 course tracks -> track detail with lesson accordions.
   All content/progress is real manifest + localStorage data. */
let mapState = { search: '', diff: 'all', project: null, showProjects: false, expandedLesson: null };

function projectChapters(project) {
  return chapters.filter((c) => c.projects.some((p) => project.matchNames.includes(p)));
}
const trackChapters = (track) => chapters.filter((c) => track.lessons.includes(c.lesson));
const trackLessons = (track) => manifest.lessons.filter((l) => track.lessons.includes(l.lesson));
const trackProjects = (track) =>
  Array.from(new Set(trackChapters(track).flatMap((c) => c.projects)));
const trackLevels = (track) => {
  const order = ['beginner', 'intermediate', 'advanced'];
  const present = new Set(trackChapters(track).map((c) => c.difficulty));
  return order.filter((d) => present.has(d))
    .map((d) => d[0].toUpperCase() + d.slice(1));
};
function trackProgress(track) {
  const chs = trackChapters(track);
  const done = chs.filter((c) => isDone(c.id)).length;
  return { done, total: chs.length, pct: chs.length ? Math.round(done / chs.length * 100) : 0 };
}

function mapHeader(selectedTrack) {
  const total = chapters.length;
  const done = doneCount();
  const next = firstIncomplete();
  const ctaLabel = done === 0 ? 'Start Lesson 1' : next ? 'Continue' : 'Review course';
  const ctaHash = next ? `#${next.id}` : '#course-complete';
  return `
  <header class="sticky top-0 z-30 bg-surface-panel border-b border-border-hairline">
    <div class="max-w-5xl mx-auto px-lg sm:px-xl h-12 flex items-center justify-between gap-md">
      <div class="flex items-center gap-lg min-w-0">
        <a href="#course" class="flex items-center gap-sm text-on-surface hover:text-primary transition-colors duration-state-change focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-primary rounded-sm shrink-0">
          <svg aria-hidden="true" class="w-4 h-4 text-primary shrink-0" viewBox="0 0 16 16" fill="currentColor"><polygon points="8,1 15,8 8,15 1,8"></polygon></svg>
          <span class="font-code text-label-sm font-semibold tracking-widest hidden md:inline">SOLIDITY / REAL PROJECTS</span>
        </a>
        <div class="relative" id="courses-dropdown-root">
          <button id="courses-dropdown-btn" type="button" aria-expanded="false" aria-haspopup="true"
            class="inline-flex items-center gap-xs px-md py-xs min-h-8 rounded-sm bg-surface-raised border border-border-hairline text-on-surface font-label text-label-md cursor-pointer hover:border-on-surface-muted transition-colors duration-state-change focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-primary">
            <span class="font-label text-label-md font-medium">${selectedTrack ? esc(selectedTrack.code) : 'Courses'}</span>
            <svg aria-hidden="true" class="w-3.5 h-3.5 text-on-surface-muted" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="m6 9 6 6 6-6"></path></svg>
          </button>
          <div id="courses-dropdown-menu" hidden role="menu" aria-label="Select course"
            class="absolute left-0 mt-sm w-80 sm:w-96 max-w-[calc(100vw-2rem)] rounded-md bg-surface-raised border border-border-hairline shadow-[0_16px_40px_rgba(0,0,0,0.75)] p-sm flex flex-col gap-xs z-40">
            <a href="#course" role="menuitem" class="w-full text-left px-md py-sm rounded-sm flex items-center justify-between cursor-pointer transition-colors duration-state-change ${!selectedTrack ? 'bg-surface-panel border border-primary text-primary' : 'hover:bg-surface-panel text-on-surface-muted hover:text-on-surface border border-transparent'}">
              <span class="font-code text-label-sm uppercase">All courses directory</span>
              <span class="font-code text-label-sm">${TRACKS.length} tracks</span>
            </a>
            <div class="border-t border-border-hairline my-xs"></div>
            ${TRACKS.map((t) => {
              const prog = trackProgress(t);
              const sel = selectedTrack && selectedTrack.id === t.id;
              return `<a href="#track/${t.id}" role="menuitem" class="w-full text-left px-md py-sm rounded-sm flex items-start justify-between gap-md cursor-pointer transition-colors duration-state-change ${sel ? 'bg-surface-panel border border-primary' : 'hover:bg-surface-panel border border-transparent'}">
                <span class="flex flex-col gap-0.5 min-w-0">
                  <span class="font-code text-label-sm ${sel ? 'text-primary' : 'text-syntax-type'}">${t.code}</span>
                  <span class="font-body text-body-sm font-medium text-on-surface">${esc(t.title)}</span>
                  <span class="font-code text-label-sm text-on-surface-muted">${trackLevels(t).join(' · ')}</span>
                </span>
                <span class="font-code text-label-sm text-on-surface-muted tabular-nums shrink-0 pt-xs">${prog.pct}%</span>
              </a>`;
            }).join('')}
          </div>
        </div>
      </div>
      <div class="flex items-center gap-md shrink-0">
        <span class="font-code text-label-sm text-on-surface-muted tabular-nums hidden sm:inline">${done}/${total} chapters</span>
        <a href="${ctaHash}" class="inline-flex items-center justify-center gap-xs px-md py-xs min-h-8 rounded-sm bg-primary text-on-primary font-label text-label-md font-medium cursor-pointer transition-colors duration-state-change hover:brightness-110 focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-primary focus-visible:ring-offset-2 focus-visible:ring-offset-surface">
          ${ctaLabel}
          <svg aria-hidden="true" class="w-3.5 h-3.5" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M5 12h14M12 5l7 7-7 7"></path></svg>
        </a>
      </div>
    </div>
  </header>`;
}

function wireDropdown() {
  const btn = $('#courses-dropdown-btn');
  const menu = $('#courses-dropdown-menu');
  if (!btn || !menu) return;
  btn.addEventListener('click', (e) => {
    e.stopPropagation();
    const willOpen = menu.hidden;
    menu.hidden = !willOpen;
    btn.setAttribute('aria-expanded', String(willOpen));
  });
  menu.addEventListener('click', () => { menu.hidden = true; btn.setAttribute('aria-expanded', 'false'); });
}
document.addEventListener('click', (e) => {
  const root = $('#courses-dropdown-root');
  const menu = $('#courses-dropdown-menu');
  if (root && menu && !menu.hidden && !root.contains(e.target)) {
    menu.hidden = true;
    const btn = $('#courses-dropdown-btn');
    if (btn) btn.setAttribute('aria-expanded', 'false');
  }
});
document.addEventListener('keydown', (e) => {
  if (e.key !== 'Escape') return;
  const menu = $('#courses-dropdown-menu');
  if (menu && !menu.hidden) {
    menu.hidden = true;
    const btn = $('#courses-dropdown-btn');
    if (btn) { btn.setAttribute('aria-expanded', 'false'); btn.focus(); }
  }
});

function renderMap(trackId) {
  document.body.classList.remove('chapter-view');
  const track = TRACKS.find((t) => t.id === trackId) || null;
  $('#app').innerHTML = mapHeader(track) + (track ? trackDetailHtml(track) : directoryHtml());
  wireDropdown();
  if (track) wireTrackDetail(track);
  else wireDirectory();
  window.scrollTo(0, 0);
}

/* ----- directory view ----- */
function directoryHtml() {
  const total = chapters.length;
  const done = doneCount();
  return `
  <main class="flex-1 max-w-4xl w-full mx-auto px-lg sm:px-xl py-2xl flex flex-col">
    <div class="flex flex-col gap-xl">
      <section aria-label="Courses directory header" class="flex flex-col gap-md">
        <div class="flex flex-col sm:flex-row sm:items-center justify-between gap-md">
          <div>
            <h1 class="font-headline text-headline-lg-mobile sm:text-headline-lg">Courses</h1>
            <p class="font-body text-body-md text-on-surface-muted mt-xs">Learn Solidity from protocols that hold real money.</p>
          </div>
          <div class="flex items-center gap-xs self-start sm:self-center" role="group" aria-label="Course progress">
            ${done > 0 ? `<span class="px-sm py-xs rounded-sm font-code text-label-sm border border-border-hairline bg-surface-panel text-on-surface-muted tabular-nums">0/${total}</span>` : ''}
            <span aria-current="true" class="px-sm py-xs rounded-sm font-code text-label-sm border border-primary bg-surface-raised text-primary tabular-nums">${done}/${total}</span>
            ${done < total ? `<span class="px-sm py-xs rounded-sm font-code text-label-sm border border-border-hairline bg-surface-panel text-on-surface-muted tabular-nums">${total}/${total}</span>` : ''}
          </div>
        </div>
        ${checkerOnline === false ? offlineBanner() : ''}
        <div class="flex flex-col sm:flex-row sm:items-center justify-between gap-md pt-md border-t border-border-hairline">
          <div class="flex flex-wrap items-center gap-sm" role="group" aria-label="Difficulty filter">
            ${['all', 'beginner', 'intermediate', 'advanced'].map((d) => `
              <button type="button" data-diff="${d}" aria-pressed="${mapState.diff === d}"
                class="diff-pill px-md py-xs min-h-8 rounded-sm font-code text-label-sm cursor-pointer border transition-colors duration-state-change ${mapState.diff === d
                  ? 'bg-primary border-primary text-on-primary font-semibold'
                  : 'bg-surface-panel border-border-hairline text-on-surface-muted hover:text-on-surface hover:bg-surface-raised'}">
                ${d === 'all' ? 'All' : d[0].toUpperCase() + d.slice(1)}
              </button>`).join('')}
          </div>
          <label class="block w-full sm:w-64">
            <span class="sr-only">Search courses or protocols</span>
            <div class="relative flex items-center">
              <span aria-hidden="true" class="absolute left-md text-on-surface-muted pointer-events-none">
                <svg class="w-4 h-4" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round"><circle cx="11" cy="11" r="8"></circle><path d="m21 21-4.3-4.3"></path></svg>
              </span>
              <input id="course-search" type="search" value="${esc(mapState.search)}" placeholder="Search courses or protocols..."
                class="w-full pl-3xl pr-md py-xs min-h-9 rounded-sm bg-surface-panel border border-border-hairline text-on-surface placeholder:text-on-surface-muted font-body text-body-sm transition-colors duration-state-change focus:outline-none focus:border-primary focus:ring-1 focus:ring-primary">
            </div>
          </label>
        </div>
      </section>

      <div id="active-filter-banner" hidden></div>
      <div id="project-detail" hidden></div>
      <section id="course-cards-list" aria-label="Course tracks" class="flex flex-col gap-lg"></section>
      <section id="empty-search-state" hidden class="rounded-md bg-surface-panel border border-border-hairline p-2xl text-center flex flex-col items-center gap-md">
        <p class="font-title text-title-md text-on-surface">No matching courses</p>
        <p class="font-body text-body-sm text-on-surface-muted max-w-md">No courses match your current search, difficulty, or protocol filter.</p>
        <button id="reset-all-filters" type="button" class="px-md py-sm min-h-10 rounded-sm bg-surface-raised border border-border-hairline text-on-surface font-label text-label-md cursor-pointer hover:border-on-surface-muted transition-colors duration-state-change">Clear all filters</button>
      </section>

      <section aria-label="Projects index" class="pt-lg border-t border-border-hairline flex flex-col gap-md">
        <button id="toggle-protocols-btn" type="button" aria-expanded="${mapState.showProjects}"
          class="flex items-center justify-between w-full text-left py-xs cursor-pointer group focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-primary rounded-sm">
          <span class="font-code text-label-sm uppercase text-on-surface-muted group-hover:text-on-surface transition-colors">Projects index: 46 real protocols</span>
          <span id="toggle-protocols-label" class="font-code text-label-sm text-syntax-type">${mapState.showProjects ? 'Hide ▴' : 'Show all 46 ▾'}</span>
        </button>
        <div id="projects-index" ${mapState.showProjects ? '' : 'hidden'} class="flex flex-wrap gap-sm pt-xs"></div>
        <p class="font-body text-body-sm text-on-surface-faint">Progress is stored locally in this browser. No account, no wallet, nothing on-chain.</p>
      </section>
      ${feedbackFooterHtml()}
    </div>
  </main>`;
}

function filteredTracks() {
  const q = mapState.search.trim().toLowerCase();
  const project = (window.PROJECTS || []).find((p) => p.name === mapState.project);
  return TRACKS.filter((t) => {
    const chs = trackChapters(t);
    if (mapState.diff !== 'all' && !chs.some((c) => c.difficulty === mapState.diff)) return false;
    if (project && !chs.some((c) => c.projects.some((p) => project.matchNames.includes(p)))) return false;
    if (q) {
      const hay = (t.code + ' ' + t.title + ' ' + t.subtitle + ' ' +
        trackProjects(t).join(' ') + ' ' +
        trackLessons(t).map((l) => l.title).join(' ') + ' ' +
        chs.map((c) => c.title + ' ' + c.concept + ' ' + c.id).join(' ')).toLowerCase();
      if (!hay.includes(q)) return false;
    }
    return true;
  });
}

function renderDirectoryCards() {
  const list = $('#course-cards-list');
  if (!list) return;
  const filtered = filteredTracks();
  list.innerHTML = filtered.map((t) => {
    const prog = trackProgress(t);
    const cta = prog.pct === 100 ? 'Review Course' : prog.done > 0 ? 'Continue' : 'Start Now';
    const projects = trackProjects(t);
    return `<article class="rounded-md bg-surface-panel border border-border-hairline p-xl flex flex-col gap-md hover:border-on-surface-faint transition-colors duration-state-change">
      <div class="flex items-center justify-between gap-md">
        <div class="flex-1 h-1.5 rounded-sm bg-surface-raised overflow-hidden" role="progressbar" aria-valuenow="${prog.pct}" aria-valuemin="0" aria-valuemax="100" aria-label="${esc(t.title)} progress">
          <div class="h-full bg-primary" style="width:${prog.pct}%"></div>
        </div>
        <span class="font-code text-label-sm text-on-surface-muted tabular-nums shrink-0">${prog.pct}% completed</span>
      </div>
      <div class="flex flex-col gap-xs">
        <h2 class="font-headline text-headline-md text-on-surface">${esc(t.title)}</h2>
        <p class="font-code text-label-sm text-syntax-type">${trackLevels(t).join(' · ')}</p>
        <p class="font-body text-body-sm text-on-surface-muted pt-xs">${esc(t.subtitle)}</p>
      </div>
      <div class="flex items-center justify-between gap-md pt-sm">
        <div class="flex flex-wrap gap-xs">
          ${projects.slice(0, 4).map((p) => chip(p)).join('')}
          ${projects.length > 4 ? chip('+' + (projects.length - 4) + ' more') : ''}
        </div>
        <a href="#track/${t.id}" class="px-lg py-sm min-h-9 inline-flex items-center rounded-sm bg-surface-raised border border-border-hairline text-on-surface font-label text-label-md font-medium cursor-pointer hover:border-primary hover:text-primary transition-colors duration-state-change shrink-0">${cta}</a>
      </div>
    </article>`;
  }).join('');
  $('#empty-search-state').hidden = filtered.length > 0;
  renderActiveFilter();
  renderProjectDetail();
}

function renderActiveFilter() {
  const box = $('#active-filter-banner');
  if (!box) return;
  if (!mapState.project) { box.innerHTML = ''; box.hidden = true; return; }
  box.hidden = false;
  box.innerHTML = `<div class="flex items-center justify-between gap-md px-lg py-sm rounded-sm bg-surface-panel border border-border-hairline">
    <p class="font-body text-body-sm text-on-surface">Showing courses anchored in <span class="font-code text-primary">${esc(mapState.project)}</span></p>
    <button type="button" id="clear-filters-inline" class="font-code text-label-sm text-on-surface-muted hover:text-on-surface cursor-pointer underline underline-offset-4 shrink-0">Clear</button>
  </div>`;
  $('#clear-filters-inline').addEventListener('click', () => {
    mapState.project = null;
    renderDirectoryCards();
    renderProjectsIndex();
  });
}

function renderProjectDetail() {
  const box = $('#project-detail');
  if (!box) return;
  const project = (window.PROJECTS || []).find((p) => p.name === mapState.project);
  if (!project) { box.innerHTML = ''; box.hidden = true; return; }
  box.hidden = false;
  const anchored = projectChapters(project);
  box.innerHTML = `<section class="rounded-md bg-surface-panel border border-border-hairline border-l-2 border-l-primary p-lg flex flex-col gap-sm">
    <div class="flex items-start justify-between gap-md">
      <div class="flex flex-col gap-xs">
        <span class="font-code text-label-sm uppercase text-primary">${anchored.length ? 'Anchored in the course' : 'Deep dive project'}</span>
        <h3 class="font-title text-title-md">${esc(project.name)}</h3>
      </div>
      <button id="clear-project" type="button" class="font-code text-label-sm text-on-surface-muted hover:text-on-surface cursor-pointer underline underline-offset-4 shrink-0">Clear filter</button>
    </div>
    <p class="font-body text-body-sm text-on-surface-muted"><span class="text-on-surface">Concepts:</span> ${esc(project.concepts)}</p>
    <p class="font-body text-body-sm text-on-surface-muted"><span class="text-on-surface">Course anchor:</span> ${esc(project.anchor)}${anchored.length ? ` · ${anchored.length} chapter${anchored.length === 1 ? '' : 's'} in the tracks below` : ' · no dedicated chapter, kept as deep-dive material'}</p>
    <p class="font-body text-body-sm text-on-surface-muted"><span class="text-on-surface">Deep dive:</span> ${esc(project.deepDive)}</p>
    ${anchored.length ? `<div class="flex flex-wrap gap-xs pt-xs">${anchored.map((c) =>
      `<a href="#${c.id}" class="px-sm py-xs rounded-sm bg-surface border border-border-hairline font-code text-label-sm text-on-surface-muted hover:text-primary hover:border-primary transition-colors duration-state-change">${chapterLabel(c)} ${esc(c.title)}</a>`).join('')}</div>` : ''}
  </section>`;
  $('#clear-project').addEventListener('click', () => {
    mapState.project = null;
    renderDirectoryCards();
    renderProjectsIndex();
  });
}

function renderProjectsIndex() {
  const box = $('#projects-index');
  if (!box) return;
  box.innerHTML = (window.PROJECTS || []).map((p) => {
    const selected = mapState.project === p.name;
    const anchored = projectChapters(p).length > 0;
    return `<button type="button" data-project="${esc(p.name)}" aria-pressed="${selected}"
      title="${anchored ? 'Filter courses anchored in ' + esc(p.name) : esc(p.name) + ': deep-dive project'}"
      class="px-sm py-xs rounded-sm font-code text-label-sm cursor-pointer border transition-colors duration-state-change ${selected
        ? 'bg-primary border-primary text-on-primary font-semibold'
        : 'bg-surface-panel border-border-hairline ' + (anchored ? 'text-on-surface-muted' : 'text-on-surface-faint') + ' hover:text-on-surface hover:bg-surface-raised'}">
      ${esc(p.name)}${anchored ? '' : ' <span aria-hidden="true" class="opacity-60">◇</span>'}
    </button>`;
  }).join('');
  $$('#projects-index [data-project]').forEach((btn) => btn.addEventListener('click', () => {
    mapState.project = mapState.project === btn.dataset.project ? null : btn.dataset.project;
    renderDirectoryCards();
    renderProjectsIndex();
    if (mapState.project) {
      const banner = $('#active-filter-banner');
      if (banner) banner.scrollIntoView({ block: 'nearest' });
    }
  }));
}

function clearAllFilters() {
  mapState.search = '';
  mapState.diff = 'all';
  mapState.project = null;
  const search = $('#course-search');
  if (search) search.value = '';
  $$('.diff-pill').forEach((p) => {
    const active = p.dataset.diff === 'all';
    p.setAttribute('aria-pressed', String(active));
    p.className = 'diff-pill px-md py-xs min-h-8 rounded-sm font-code text-label-sm cursor-pointer border transition-colors duration-state-change ' +
      (active ? 'bg-primary border-primary text-on-primary font-semibold'
              : 'bg-surface-panel border-border-hairline text-on-surface-muted hover:text-on-surface hover:bg-surface-raised');
  });
  renderDirectoryCards();
  renderProjectsIndex();
}

function wireDirectory() {
  renderDirectoryCards();
  renderProjectsIndex();
  $('#course-search').addEventListener('input', (e) => {
    mapState.search = e.target.value;
    renderDirectoryCards();
  });
  $$('.diff-pill').forEach((pill) => pill.addEventListener('click', () => {
    mapState.diff = pill.dataset.diff;
    $$('.diff-pill').forEach((p) => {
      const active = p === pill;
      p.setAttribute('aria-pressed', String(active));
      p.className = 'diff-pill px-md py-xs min-h-8 rounded-sm font-code text-label-sm cursor-pointer border transition-colors duration-state-change ' +
        (active ? 'bg-primary border-primary text-on-primary font-semibold'
                : 'bg-surface-panel border-border-hairline text-on-surface-muted hover:text-on-surface hover:bg-surface-raised');
    });
    renderDirectoryCards();
  }));
  $('#reset-all-filters').addEventListener('click', clearAllFilters);
  $('#toggle-protocols-btn').addEventListener('click', () => {
    mapState.showProjects = !mapState.showProjects;
    $('#projects-index').hidden = !mapState.showProjects;
    $('#toggle-protocols-btn').setAttribute('aria-expanded', String(mapState.showProjects));
    $('#toggle-protocols-label').textContent = mapState.showProjects ? 'Hide ▴' : 'Show all 46 ▾';
  });
}

/* ----- track detail view ----- */
function trackDetailHtml(track) {
  const lessons = trackLessons(track);
  const prog = trackProgress(track);
  const current = firstIncomplete();
  if (mapState.expandedLesson === null ||
      (mapState.expandedLesson !== 0 && !track.lessons.includes(mapState.expandedLesson))) {
    const currentInTrack = current && track.lessons.includes(current.lesson)
      ? current.lesson : lessons[0].lesson;
    mapState.expandedLesson = currentInTrack;
  }
  return `
  <main class="flex-1 max-w-4xl w-full mx-auto px-lg sm:px-xl py-2xl flex flex-col">
    <div class="flex flex-col gap-2xl">
      <div class="flex flex-col gap-md">
        <a href="#course" class="self-start inline-flex items-center gap-xs font-code text-label-sm text-on-surface-muted hover:text-on-surface cursor-pointer">
          <span aria-hidden="true">←</span><span>All Courses</span>
        </a>
        <div class="flex flex-col gap-xs">
          <h1 class="font-headline text-headline-lg-mobile sm:text-headline-lg">${esc(track.title)}</h1>
          <p class="font-code text-label-sm text-syntax-type">${trackLevels(track).join(' · ')} · ${lessons.length} lessons · ${prog.total} chapters · ${prog.pct}% completed</p>
          <p class="font-body text-body-md text-on-surface-muted pt-xs">${esc(track.subtitle)}</p>
        </div>
        ${checkerOnline === false ? offlineBanner() : ''}
      </div>

      <section class="rounded-md bg-surface-panel border border-border-hairline p-xl flex flex-col gap-md">
        <h2 class="font-body text-body-md font-semibold italic text-on-surface">What you'll learn:</h2>
        <div class="grid grid-cols-1 sm:grid-cols-2 gap-md">
          ${lessons.map((l) => `<div class="flex items-center gap-sm">
            <span class="font-code text-label-sm text-primary" aria-hidden="true">✓</span>
            <span class="font-body text-body-sm text-on-surface">${esc(l.title)}</span>
          </div>`).join('')}
        </div>
      </section>

      <section class="flex flex-col gap-lg">
        <div class="flex items-baseline justify-between">
          <h2 class="font-headline text-headline-md text-on-surface">Course Content</h2>
          <span class="font-code text-label-sm text-on-surface-muted">${lessons.length} lessons</span>
        </div>
        <div class="flex flex-col gap-md">
          ${lessons.map((lesson) => lessonAccordionHtml(lesson, current)).join('')}
        </div>
      </section>
    </div>
  </main>`;
}

function lessonAccordionHtml(lesson, current) {
  const done = lesson.chapters.filter((c) => isDone(c.id)).length;
  const pct = Math.round(done / lesson.chapters.length * 100);
  const expanded = mapState.expandedLesson === lesson.lesson;
  return `<article class="rounded-md bg-surface-panel border border-border-hairline overflow-hidden">
    <button type="button" data-toggle-lesson="${lesson.lesson}" aria-expanded="${expanded}"
      class="w-full text-left p-xl flex flex-col gap-md cursor-pointer hover:bg-surface-raised/50 transition-colors duration-state-change focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-primary">
      <div class="flex items-center justify-between gap-md">
        <div class="flex items-center gap-md min-w-0">
          <span class="font-code text-code-lg text-syntax-type tabular-nums">${pad2(lesson.lesson)}</span>
          <h3 class="font-headline text-headline-md text-on-surface truncate">${esc(lesson.title)}</h3>
        </div>
        <div class="flex items-center gap-md shrink-0">
          <span class="font-code text-label-sm text-on-surface-muted tabular-nums">${pct}% completed</span>
          <svg aria-hidden="true" class="w-4 h-4 text-on-surface-muted transition-transform ${expanded ? 'rotate-180' : ''}" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="m6 9 6 6 6-6"></path></svg>
        </div>
      </div>
      <div class="h-1.5 rounded-sm bg-surface-raised overflow-hidden">
        <div class="h-full bg-primary" style="width:${pct}%"></div>
      </div>
      <div class="flex flex-wrap gap-xs">${lessonProjects(lesson).map((p) => chip(p)).join('')}</div>
    </button>
    <div ${expanded ? '' : 'hidden'} class="px-lg pb-lg pt-sm border-t border-border-hairline flex flex-col gap-xs">
      ${lesson.chapters.map((c) => {
        const doneC = isDone(c.id);
        const isCurrent = current && c.id === current.id;
        const glyph = doneC
          ? '<span aria-hidden="true" class="font-code text-body-sm text-primary w-4 text-center">✓</span>'
          : isCurrent
            ? '<span aria-hidden="true" class="font-code text-body-sm text-primary w-4 text-center">●</span>'
            : '<span aria-hidden="true" class="font-code text-body-sm text-on-surface-muted w-4 text-center">○</span>';
        return `<a href="#${c.id}" class="flex items-center justify-between gap-md px-md py-md rounded-sm transition-colors duration-state-change focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-primary ${isCurrent ? 'bg-surface-raised border-l-2 border-l-primary' : 'hover:bg-surface-raised'}">
          <div class="flex items-center gap-md min-w-0">
            ${glyph}
            <span class="font-code text-label-md text-on-surface-muted tabular-nums shrink-0">${chapterLabel(c)}</span>
            <span class="font-body text-body-sm text-on-surface truncate">${esc(c.title)}</span>
          </div>
          <span class="font-code text-label-sm ${diffClass(c.difficulty)} uppercase shrink-0">${esc(c.difficulty)}</span>
        </a>`;
      }).join('')}
    </div>
  </article>`;
}

function wireTrackDetail(track) {
  $$('[data-toggle-lesson]').forEach((btn) => btn.addEventListener('click', () => {
    const num = Number(btn.dataset.toggleLesson);
    mapState.expandedLesson = mapState.expandedLesson === num ? 0 : num;
    // Re-render only the accordions by re-rendering the view, keeping scroll.
    const y = window.scrollY;
    $('#app').innerHTML = mapHeader(track) + trackDetailHtml(track);
    wireDropdown();
    wireTrackDetail(track);
    window.scrollTo(0, y);
  }));
}

function offlineBanner() {
  return `<div class="rounded-sm bg-surface-panel border border-border-hairline border-l-2 border-l-warning p-md flex flex-col gap-xs">
    <p class="font-body text-body-sm text-warning font-semibold">Checker not running</p>
    <p class="font-body text-body-sm text-on-surface-muted">You can read every chapter, but checking answers needs the local checker:</p>
    <code class="p-sm rounded-sm bg-surface border border-border-hairline font-code text-code-md text-on-surface select-all">python3 checker/server.py</code>
  </div>`;
}

/* ================= CHAPTER SCREEN ================= */
let chapterState = null; // {ch, lastCheckedCode, checking}

function highlightSolidity(code) {
  // Single-pass tokenizer: sequential regex replaces would match inside
  // the span markup inserted by earlier passes (e.g. "type" in sol-type).
  const TOKEN = /(\/\/.*$)|("(?:[^"\\]|\\.)*")|('(?:[^'\\]|\\.)*')|\b(pragma|solidity|import|contract|interface|library|is|function|constructor|modifier|event|error|struct|enum|mapping|returns|return|if|else|for|while|do|break|continue|require|revert|emit|external|public|private|internal|view|pure|payable|memory|storage|calldata|immutable|constant|override|virtual|abstract|unchecked|assembly|new|delete|try|catch|as|from)\b|\b(address|bool|string|bytes\d*|u?int\d*)\b|\b(msg|block|tx|this|super|keccak256|sha256|ripemd160|ecrecover|addmod|mulmod|blockhash|gasleft|abi)\b|\b(\d[\d_]*)\b|\b([A-Z][A-Za-z0-9_]*)\b/gm;
  let out = '';
  let last = 0;
  let m;
  while ((m = TOKEN.exec(code)) !== null) {
    out += esc(code.slice(last, m.index));
    const cls = m[1] ? 'sol-cmt' : (m[2] || m[3]) ? 'sol-str' : m[4] ? 'sol-kw'
      : m[5] ? 'sol-type' : m[6] ? 'sol-fn' : m[7] ? 'sol-num' : 'sol-type';
    out += `<span class="${cls}">${esc(m[0])}</span>`;
    last = m.index + m[0].length;
  }
  out += esc(code.slice(last));
  return out;
}

function renderChapter(ch) {
  document.body.classList.add('chapter-view');
  store.lastChapterId = ch.id;
  save();
  const idx = chapters.indexOf(ch);
  const prev = chapters[idx - 1] || null;
  const next = chapters[idx + 1] || null;
  const lesson = manifest.lessons[ch.lesson - 1];
  const savedCode = store.codeByChapter[ch.id];
  const initialCode = typeof savedCode === 'string' ? savedCode : ch.starting_code;
  const hintsShown = Math.min(store.hintsRevealed[ch.id] || 0, ch.hints.length);
  chapterState = { ch, lastCheckedCode: ch.starting_code, checking: false };

  $('#app').innerHTML = `
  <header class="sticky top-0 z-30 bg-surface-panel border-b border-border-hairline h-12 shrink-0">
    <div class="h-full px-lg flex items-center justify-between gap-md">
      <div class="flex items-center gap-md min-w-0">
        <a href="#course" class="inline-flex items-center gap-xs px-sm py-xs rounded-sm bg-surface-raised border border-border-hairline text-on-surface font-label text-label-md hover:border-on-surface-muted transition-colors duration-state-change shrink-0">
          <svg aria-hidden="true" class="w-3.5 h-3.5" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round"><path d="M19 12H5M12 19l-7-7 7-7"></path></svg>
          Course
        </a>
        <span class="font-code text-label-sm text-on-surface-muted uppercase truncate">Lesson ${pad2(ch.lesson)} · Chapter ${pad2(ch.chapter)} · ${esc(lesson.title)}</span>
      </div>
      <div class="flex items-center gap-sm shrink-0 overflow-x-auto">
        ${ch.projects.map((p) => chip(p)).join('')}
        <span class="font-code text-label-sm text-on-surface-muted tabular-nums">${ch.chapter}/5</span>
      </div>
    </div>
  </header>

  <main class="chapter-main flex-1 flex flex-col lg:flex-row lg:min-h-0 lg:overflow-hidden">
    <section id="lesson-panel" aria-label="Lesson instructions" class="lesson-panel w-full lg:w-[42%] lg:h-full lg:min-h-0 lg:overflow-y-auto bg-surface border-b lg:border-b-0 lg:border-r border-border-hairline p-lg sm:p-xl flex flex-col gap-xl">
      <div>
        <h1 class="font-headline text-headline-lg-mobile sm:text-headline-lg">${esc(ch.title)}</h1>
        <p class="font-body text-body-sm text-on-surface-muted mt-xs">${esc(ch.concept)} · <span class="${diffClass(ch.difficulty)} uppercase font-code text-label-sm">${esc(ch.difficulty)}</span>${isDone(ch.id) ? ' · <span class="text-primary">completed ✓</span>' : ''}</p>
      </div>

      <div class="flex flex-col gap-md">
        <h2 class="font-code text-label-sm uppercase text-on-surface-muted">The concept</h2>
        <div class="prose-inline font-body text-body-md text-on-surface">${prose(ch.explanation)}</div>
      </div>

      <article class="rounded-md bg-surface-panel border border-border-hairline border-l-2 border-l-primary p-lg flex flex-col gap-sm">
        <h2 class="font-code text-label-sm uppercase text-primary">In the real project — ${esc(ch.projects.join(' · '))}</h2>
        <div class="prose-inline font-body text-body-sm text-on-surface-muted">${prose(ch.real_project)}</div>
      </article>

      ${ch.example && ch.example.code ? `
      <article class="rounded-md bg-surface-panel border border-border-hairline p-lg flex flex-col gap-sm">
        <h2 class="font-code text-label-sm uppercase text-on-surface-muted">Example — same pattern, different problem</h2>
        ${ch.example.intro ? `<div class="prose-inline font-body text-body-sm text-on-surface-muted">${prose(ch.example.intro)}</div>` : ''}
        <pre class="example-code"><code>${highlightSolidity(ch.example.code)}</code></pre>
      </article>` : ''}

      <div class="flex flex-col gap-md">
        <h2 class="font-code text-label-sm uppercase text-on-surface-muted">Your tasks</h2>
        <ol class="flex flex-col gap-md">
          ${ch.tasks.map((t, i) => `<li class="flex items-start gap-md">
            <span class="font-code text-label-md font-semibold text-primary tabular-nums shrink-0">${i + 1}.</span>
            <span class="prose-inline font-body text-body-md">${inline(t)}</span>
          </li>`).join('')}
        </ol>
      </div>

      <div class="flex flex-col gap-sm">
        <div class="flex items-center justify-between gap-md">
          <h2 class="font-code text-label-sm uppercase text-on-surface-muted">Hints</h2>
          <button id="hint-btn" type="button" class="px-md py-xs min-h-8 rounded-sm bg-surface-panel border border-border-hairline text-on-surface-muted font-label text-label-md cursor-pointer hover:text-on-surface hover:bg-surface-raised transition-colors duration-state-change disabled:opacity-50 disabled:cursor-not-allowed"></button>
        </div>
        <div id="hints-list" class="flex flex-col gap-sm"></div>
      </div>

      <article class="rounded-md bg-surface-panel border border-border-hairline border-l-2 border-l-warning p-lg flex flex-col gap-sm">
        <header class="flex items-center gap-sm">
          <svg aria-hidden="true" class="w-4 h-4 text-warning shrink-0" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round"><path d="M10.29 3.86 1.82 18a2 2 0 0 0 1.71 3h16.94a2 2 0 0 0 1.71-3L13.71 3.86a2 2 0 0 0-3.42 0z"></path><line x1="12" y1="9" x2="12" y2="13"></line><line x1="12" y1="17" x2="12.01" y2="17"></line></svg>
          <h2 class="font-code text-label-sm uppercase text-warning">What breaks if…</h2>
        </header>
        <div class="prose-inline font-body text-body-sm text-on-surface-muted">${prose(ch.security_note)}</div>
      </article>
    </section>

    <section aria-label="Code editor and test results" class="w-full lg:w-[58%] lg:h-full lg:min-h-0 flex flex-col lg:overflow-hidden">
      <div class="flex flex-col h-[420px] lg:h-[62%] border-b border-border-hairline bg-surface-panel shrink-0">
        <div class="h-10 px-md border-b border-border-hairline bg-surface flex items-center justify-between gap-md shrink-0">
          <div class="flex items-center h-full gap-xs" role="tablist" aria-label="Contract files">
            <span role="tab" aria-selected="true" class="h-full px-md flex items-center gap-sm bg-surface-panel border-t-2 border-t-primary border-r border-r-border-hairline font-code text-code-md text-on-surface">
              <span>${esc(ch.contract_name)}.sol</span>
              <span id="dirty-dot" hidden aria-label="Modified since last check" title="Modified since last check" class="w-2 h-2 rounded-sm bg-warning inline-block"></span>
            </span>
          </div>
          <span class="font-code text-label-sm text-on-surface-muted hidden sm:inline">solc 0.8.24 · Ctrl+Enter to check</span>
        </div>

        <div class="editor-wrap">
          <div id="line-numbers" aria-hidden="true" class="editor-gutter">1</div>
          <div class="editor-scroll">
            <pre id="code-highlight" aria-hidden="true" class="editor-highlight"><code></code></pre>
            <textarea id="code-editor" aria-label="Solidity contract editor" spellcheck="false" autocomplete="off" autocapitalize="off" class="editor-input"></textarea>
          </div>
        </div>

        <div class="px-lg py-sm border-t border-border-hairline bg-surface-panel flex items-center justify-between gap-md shrink-0">
          <div class="flex items-center gap-sm flex-wrap">
            <button id="reset-btn" type="button" class="px-md py-xs min-h-8 rounded-sm bg-transparent border border-border-hairline text-on-surface-muted font-label text-label-md cursor-pointer hover:text-on-surface hover:bg-surface-raised transition-colors duration-state-change">Reset</button>
            <span id="reset-confirm" hidden class="flex items-center gap-xs">
              <span class="font-body text-body-sm text-on-surface-muted">Revert to starter?</span>
              <button id="reset-yes" type="button" class="px-sm py-xs rounded-sm bg-error text-on-error font-label text-label-md font-semibold cursor-pointer">Confirm</button>
              <button id="reset-no" type="button" class="px-sm py-xs rounded-sm border border-border-hairline text-on-surface-muted font-label text-label-md cursor-pointer hover:text-on-surface">Cancel</button>
            </span>
            <button id="solution-btn" type="button" class="px-md py-xs min-h-8 rounded-sm bg-transparent border border-border-hairline text-on-surface-muted font-label text-label-md cursor-pointer hover:text-on-surface hover:bg-surface-raised transition-colors duration-state-change">Show correct result</button>
            <span id="solution-confirm" hidden class="flex items-center gap-xs flex-wrap">
              <span class="font-body text-body-sm text-on-surface-muted">Reveal the reference solution? Try the hints first if you are close.</span>
              <button id="solution-yes" type="button" class="px-sm py-xs rounded-sm bg-surface-raised border border-primary text-primary font-label text-label-md font-semibold cursor-pointer hover:brightness-110">Reveal</button>
              <button id="solution-no" type="button" class="px-sm py-xs rounded-sm border border-border-hairline text-on-surface-muted font-label text-label-md cursor-pointer hover:text-on-surface">Cancel</button>
            </span>
            <span id="autosave-note" class="font-code text-label-sm text-on-surface-faint hidden sm:inline">autosaved locally</span>
          </div>
          <button id="check-btn" type="button" class="hidden lg:inline-flex items-center justify-center px-lg py-xs min-h-8 rounded-sm bg-primary text-on-primary font-label text-label-md font-semibold cursor-pointer hover:brightness-110 transition-colors duration-state-change disabled:opacity-50 disabled:cursor-not-allowed">Check answer</button>
        </div>
      </div>

      <div class="flex-1 flex flex-col bg-surface lg:h-[38%] lg:min-h-0 overflow-hidden min-h-[220px]">
        <div class="px-lg py-sm border-b border-border-hairline bg-surface-panel flex items-center justify-between gap-sm shrink-0">
          <h2 class="font-code text-label-sm uppercase text-on-surface-muted">Results</h2>
          <span id="results-meta" class="font-code text-label-sm text-on-surface-faint"></span>
        </div>
        <div id="results-body" class="flex-1 overflow-y-auto p-lg font-code text-code-md" aria-live="polite"></div>
      </div>
    </section>
  </main>

  <div class="lg:hidden sticky bottom-12 z-10 bg-surface-panel border-t border-border-hairline px-lg py-sm flex justify-end">
    <button id="check-btn-mobile" type="button" class="w-full sm:w-auto inline-flex items-center justify-center px-lg py-sm min-h-[44px] rounded-sm bg-primary text-on-primary font-label text-label-md font-semibold cursor-pointer hover:brightness-110 disabled:opacity-50 disabled:cursor-not-allowed">Check answer</button>
  </div>

  <footer class="sticky bottom-0 z-20 bg-surface-panel border-t border-border-hairline h-12 shrink-0">
    <div class="h-full px-lg flex items-center justify-between gap-md">
      ${prev
        ? `<a href="#${prev.id}" class="inline-flex items-center gap-xs px-sm py-xs rounded-sm text-on-surface-muted font-label text-label-md hover:text-on-surface hover:bg-surface-raised transition-colors duration-state-change truncate"><span aria-hidden="true">←</span><span class="truncate">Prev: ${chapterLabel(prev)} ${esc(prev.title)}</span></a>`
        : '<span class="font-label text-label-md text-on-surface-faint">Start of course</span>'}
      <span class="font-code text-label-sm text-on-surface-faint tabular-nums shrink-0">${idx + 1} / ${chapters.length}</span>
      ${next
        ? `<a href="#${next.id}" class="inline-flex items-center gap-xs px-sm py-xs rounded-sm text-on-surface-muted font-label text-label-md hover:text-on-surface hover:bg-surface-raised transition-colors duration-state-change truncate"><span class="truncate">Next: ${chapterLabel(next)} ${esc(next.title)}</span><span aria-hidden="true">→</span></a>`
        : '<a href="#course-complete" class="inline-flex items-center gap-xs px-sm py-xs rounded-sm text-on-surface-muted font-label text-label-md hover:text-on-surface hover:bg-surface-raised truncate"><span class="truncate">Course complete</span><span aria-hidden="true">→</span></a>'}
    </div>
  </footer>`;

  /* ----- editor wiring ----- */
  const editor = $('#code-editor');
  const highlight = $('#code-highlight');
  const gutter = $('#line-numbers');
  const dirtyDot = $('#dirty-dot');
  editor.value = initialCode;

  function syncEditor() {
    highlight.firstElementChild.innerHTML = highlightSolidity(editor.value) + '\n';
    const lines = editor.value.split('\n').length;
    gutter.innerHTML = Array.from({ length: lines }, (_, i) => i + 1).join('<br>');
    gutter.scrollTop = editor.scrollTop;
    highlight.scrollTop = editor.scrollTop;
    highlight.scrollLeft = editor.scrollLeft;
    dirtyDot.hidden = chapterState.lastCheckedCode === editor.value;
  }
  editor.addEventListener('input', () => {
    store.codeByChapter[ch.id] = editor.value;
    save();
    syncEditor();
  });
  editor.addEventListener('scroll', () => {
    highlight.scrollTop = editor.scrollTop;
    highlight.scrollLeft = editor.scrollLeft;
    gutter.scrollTop = editor.scrollTop;
  });
  editor.addEventListener('keydown', (e) => {
    if ((e.ctrlKey || e.metaKey) && e.key === 'Enter') {
      e.preventDefault();
      runCheck();
    } else if (e.key === 'Tab') {
      e.preventDefault();
      const { selectionStart: s, selectionEnd: en } = editor;
      editor.setRangeText('    ', s, en, 'end');
      editor.dispatchEvent(new Event('input'));
    }
  });
  syncEditor();

  /* ----- hints ----- */
  let revealed = hintsShown;
  const hintBtn = $('#hint-btn');
  function renderHints() {
    $('#hints-list').innerHTML = ch.hints.slice(0, revealed).map((h, i) =>
      `<div class="rounded-md bg-surface-panel border border-border-hairline p-md font-body text-body-sm text-on-surface prose-inline">
         <span class="font-code text-label-sm text-primary mr-sm">HINT ${i + 1}</span>${inline(h)}
       </div>`).join('');
    if (revealed < ch.hints.length) {
      hintBtn.textContent = `Show hint ${revealed + 1} of ${ch.hints.length}`;
      hintBtn.disabled = false;
    } else {
      hintBtn.textContent = `All ${ch.hints.length} hints shown`;
      hintBtn.disabled = true;
    }
  }
  hintBtn.addEventListener('click', () => {
    if (revealed >= ch.hints.length) return;
    revealed += 1;
    store.hintsRevealed[ch.id] = revealed;
    save();
    renderHints();
  });
  renderHints();

  /* ----- reset ----- */
  $('#reset-btn').addEventListener('click', () => {
    $('#reset-btn').hidden = true;
    $('#reset-confirm').hidden = false;
  });
  $('#reset-no').addEventListener('click', () => {
    $('#reset-confirm').hidden = true;
    $('#reset-btn').hidden = false;
  });
  $('#reset-yes').addEventListener('click', () => {
    editor.value = ch.starting_code;
    store.codeByChapter[ch.id] = ch.starting_code;
    save();
    chapterState.lastCheckedCode = ch.starting_code;
    syncEditor();
    renderResults({ state: 'idle' });
    $('#reset-confirm').hidden = true;
    $('#reset-btn').hidden = false;
    editor.focus();
  });

  /* ----- reference solution reveal (does not mark complete) ----- */
  $('#solution-btn').addEventListener('click', () => {
    $('#solution-btn').hidden = true;
    $('#solution-confirm').hidden = false;
  });
  $('#solution-no').addEventListener('click', () => {
    $('#solution-confirm').hidden = true;
    $('#solution-btn').hidden = false;
  });
  $('#solution-yes').addEventListener('click', () => {
    $('#solution-confirm').hidden = true;
    $('#solution-btn').hidden = false;
    showSolution(ch);
  });

  $('#check-btn').addEventListener('click', runCheck);
  $('#check-btn-mobile').addEventListener('click', runCheck);
  renderResults({ state: checkerOnline === false ? 'offline' : 'idle' });
  window.scrollTo(0, 0);
}

function setChecking(on) {
  chapterState.checking = on;
  ['#check-btn', '#check-btn-mobile'].forEach((sel) => {
    const b = $(sel);
    if (b) { b.disabled = on; b.textContent = on ? 'Checking…' : 'Check answer'; }
  });
}

async function runCheck() {
  if (!chapterState || chapterState.checking) return;
  const ch = chapterState.ch;
  const code = $('#code-editor').value;
  setChecking(true);
  renderResults({ state: 'checking' });
  try {
    const r = await fetch('/check', {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ chapter_id: ch.id, code })
    });
    const result = await r.json();
    checkerOnline = true;
    chapterState.lastCheckedCode = code;
    const dot = $('#dirty-dot');
    if (dot) dot.hidden = true;
    if (result.ok) {
      const wasDone = isDone(ch.id);
      if (!wasDone) {
        store.completedChapters.push(ch.id);
        save();
      }
      /* Support popup: once only, and not on Check answer. Completing the
         first chapter ever (any chapter, any lesson) arms it; it appears
         when the learner clicks Next chapter, on the next chapter screen.
         Later chapter completions behave exactly as before. */
      if (!wasDone && doneCount() === 1 &&
          !store.firstChapterSupportShown && !store.supportShared) {
        store.firstChapterSupportPending = true;
        save();
      }
      renderResults({ state: 'pass', result, ch });
      const lessonDone = manifest.lessons[ch.lesson - 1].chapters.every((c) => isDone(c.id));
      if (ch.id === 'L10C05' && doneCount() === chapters.length) {
        setTimeout(showCourseComplete, 650);
      } else if (ch.chapter === 5 && lessonDone && !wasDone) {
        setTimeout(() => showLessonComplete(ch.lesson), 650);
      }
    } else {
      renderResults({ state: 'fail', result, ch });
    }
  } catch (e) {
    checkerOnline = false;
    renderResults({ state: 'offline' });
  } finally {
    setChecking(false);
  }
}

function parseTestList(output) {
  const tests = [];
  for (const line of String(output || '').split('\n')) {
    const m = line.match(/\[(PASS|FAIL)\]\s+([A-Za-z0-9_]+)/);
    if (m) tests.push({ pass: m[1] === 'PASS', name: m[2] });
  }
  return tests;
}

function renderResults(view) {
  const body = $('#results-body');
  if (!body) return;
  const meta = $('#results-meta');
  if (view.state === 'idle') {
    meta.textContent = '';
    body.innerHTML = '<p class="text-on-surface-muted">○ Write the code, then check your answer.</p>';
    return;
  }
  if (view.state === 'checking') {
    meta.textContent = 'forge test';
    body.innerHTML = `<div class="flex items-center gap-sm text-on-surface">
      <svg aria-hidden="true" class="w-4 h-4 text-primary spinner shrink-0" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
        <circle cx="12" cy="12" r="9" class="opacity-25"/><path d="M21 12a9 9 0 0 0-9-9"/>
      </svg><span>Compiling and running tests…</span></div>`;
    return;
  }
  if (view.state === 'offline') {
    meta.textContent = 'offline';
    body.innerHTML = `<div class="rounded-sm bg-surface-panel border border-border-hairline border-l-2 border-l-warning p-md flex flex-col gap-xs">
      <p class="text-warning font-semibold">Checker not running</p>
      <p class="text-on-surface-muted font-body text-body-sm">Start the local checker in your terminal, then check again. Your code is autosaved.</p>
      <code class="p-sm rounded-sm bg-surface border border-border-hairline text-on-surface select-all">python3 checker/server.py</code>
    </div>`;
    return;
  }
  const { result, ch } = view;
  const passed = result.tests_passed || 0;
  const failed = result.tests_failed || 0;
  const total = passed + failed;
  const tests = parseTestList(result.output);
  const idx = chapters.indexOf(ch);
  const next = chapters[idx + 1] || null;
  meta.textContent = total ? `${passed}/${total} tests` : 'forge test';
  const testList = tests.length ? `<ul class="flex flex-col gap-xs text-on-surface-muted">
    ${tests.map((t) => t.pass
      ? `<li class="px-sm py-0.5 rounded-sm bg-primary/10 border-l-2 border-l-primary text-on-surface"><span class="text-primary mr-sm">✓</span>${esc(t.name)}</li>`
      : `<li class="px-sm py-0.5 rounded-sm bg-error/10 border-l-2 border-l-error text-on-surface"><span class="text-error mr-sm">✗</span>${esc(t.name)}</li>`).join('')}
  </ul>` : '';
  const fullOutput = result.output ? `<details class="full-output">
      <summary class="font-code text-label-sm text-on-surface-muted hover:text-on-surface">Full forge output</summary>
      <pre class="mt-sm p-md rounded-sm bg-surface-panel border border-border-hairline text-on-surface overflow-x-auto select-text whitespace-pre-wrap">${esc(result.output)}</pre>
    </details>` : '';

  if (view.state === 'pass') {
    body.innerHTML = `<div class="flex flex-col gap-md">
      <div class="flex items-center justify-between gap-md flex-wrap">
        <p class="text-primary font-semibold">✓ ${passed} / ${total || passed} tests passed.</p>
        ${next
          ? `<a href="#${next.id}" ${store.firstChapterSupportPending ? `data-first-support-next="${ch.id}"` : ''} class="px-md py-xs rounded-sm bg-primary text-on-primary font-label text-label-md font-semibold">Next chapter →</a>`
          : '<a href="#course-complete" class="px-md py-xs rounded-sm bg-primary text-on-primary font-label text-label-md font-semibold">Course complete →</a>'}
      </div>
      ${testList}${fullOutput}
    </div>`;
    return;
  }
  const compileFailed = total === 0;
  body.innerHTML = `<div class="flex flex-col gap-md">
    <p class="text-error font-semibold">✗ ${compileFailed
      ? 'Compilation failed. Read the first error, fix one thing, check again.'
      : `${passed} / ${total} tests passed. Read the first failure, fix one thing, check again.`}</p>
    ${result.error ? `<p class="text-on-surface-muted">${esc(result.error)}</p>` : ''}
    ${testList}${fullOutput}
  </div>`;
}

/* ================= REFERENCE SOLUTION ================= */
async function showSolution(ch) {
  const shell = (inner) => overlayCard(`
    <div class="flex items-start justify-between gap-md">
      <div class="flex flex-col gap-xs min-w-0">
        <span class="font-code text-label-sm uppercase text-primary">Correct result · ${chapterLabel(ch)}</span>
        <h2 class="font-headline text-headline-md truncate">${esc(ch.title)}</h2>
        <p class="font-body text-body-sm text-on-surface-muted">Reference solution for study. Viewing it does not mark this chapter complete; run Check answer with your own code to complete it.</p>
      </div>
      <button type="button" data-close-overlay class="px-md py-xs min-h-8 shrink-0 rounded-sm border border-border-hairline text-on-surface-muted font-label text-label-md cursor-pointer hover:text-on-surface hover:bg-surface-raised">Hide</button>
    </div>
    ${inner}`, 'max-w-4xl');
  shell('<p class="font-code text-code-md text-on-surface-muted">Loading reference solution…</p>');
  try {
    const r = await fetch(`/chapters/${encodeURIComponent(ch.id)}/answer`);
    if (!r.ok) throw new Error(`HTTP ${r.status}`);
    const data = await r.json();
    const code = String(data.code || '');
    const lines = code.replace(/\n$/, '').split('\n');
    shell(`
      <div class="flex items-center justify-between gap-md flex-wrap">
        <span class="font-code text-label-sm text-on-surface-muted">${esc(data.contract_name || ch.contract_name)}.sol · ${lines.length} lines</span>
        <button id="solution-copy" type="button" class="px-md py-xs min-h-8 rounded-sm bg-surface-raised border border-border-hairline text-on-surface font-label text-label-md cursor-pointer hover:border-primary hover:text-primary">Copy code</button>
      </div>
      <div class="solution-code" role="region" aria-label="Reference solution code">
        <div class="solution-gutter" aria-hidden="true">${lines.map((_, i) => i + 1).join('<br>')}</div>
        <pre><code>${highlightSolidity(code)}</code></pre>
      </div>`);
    const copyBtn = $('#solution-copy');
    if (copyBtn) copyBtn.addEventListener('click', async () => {
      try {
        await navigator.clipboard.writeText(code);
        copyBtn.textContent = 'Copied';
      } catch (e) {
        const ta = document.createElement('textarea');
        ta.value = code;
        document.body.appendChild(ta);
        ta.select();
        try { document.execCommand('copy'); copyBtn.textContent = 'Copied'; }
        catch (err) { copyBtn.textContent = 'Copy failed'; }
        ta.remove();
      }
      setTimeout(() => { copyBtn.textContent = 'Copy code'; }, 1600);
    });
  } catch (e) {
    shell(`<div class="rounded-sm bg-surface border border-border-hairline border-l-2 border-l-warning p-md flex flex-col gap-xs">
      <p class="font-body text-body-sm text-warning font-semibold">Could not load the reference solution</p>
      <p class="font-body text-body-sm text-on-surface-muted">The local checker needs to be running to reveal it:</p>
      <code class="p-sm rounded-sm bg-surface-panel border border-border-hairline font-code text-code-md text-on-surface select-all">python3 checker/server.py</code>
    </div>`);
  }
}

/* ================= COMPLETION OVERLAYS ================= */
function closeOverlay() { $('#overlay-root').innerHTML = ''; }

function overlayCard(inner, maxW) {
  $('#overlay-root').innerHTML = `
  <div class="fixed inset-0 z-50 flex items-center justify-center p-lg" role="dialog" aria-modal="true">
    <div class="absolute inset-0 bg-black/70" data-close-overlay></div>
    <div class="overlay-enter relative z-10 w-full ${maxW} rounded-md bg-surface-panel border border-border-hairline p-xl sm:p-2xl shadow-[0_24px_48px_rgba(0,0,0,0.6)] flex flex-col gap-xl max-h-[90vh] overflow-y-auto">
      ${inner}
    </div>
  </div>`;
  $$('#overlay-root [data-close-overlay]').forEach((el) =>
    el.addEventListener('click', closeOverlay));
}

/* Support block: shown once after the first chapter a learner completes,
   and on course completion. Hidden forever once they click a share
   button (supportShared). */

function showFirstChapterSupport(ch) {
  overlayCard(`
    <div class="flex flex-col gap-sm">
      <span class="font-code text-label-sm uppercase text-primary">First chapter complete</span>
      <h2 class="font-headline text-headline-lg">${esc(ch.title)}</h2>
      <p class="font-body text-body-md text-on-surface-muted">Nice work. That is the first mechanism rebuilt and tested.</p>
    </div>
    ${supportBlockHtml(`I just completed my first chapter in Learn Solidity: From Real Projects by @sama_pwn, learning Solidity by rebuilding real protocol mechanisms.`)}
    <div class="flex flex-wrap gap-sm justify-end">
      <button type="button" data-close-overlay class="px-lg py-sm min-h-10 inline-flex items-center rounded-sm bg-primary text-on-primary font-label text-label-md font-semibold hover:brightness-110">Continue</button>
    </div>`, 'max-w-lg');
}

function showLessonComplete(lessonNum) {
  const lesson = manifest.lessons[lessonNum - 1];
  if (!lesson) return;
  const done = doneCount();
  const pct = Math.round(done / chapters.length * 100);
  const nextLesson = manifest.lessons[lessonNum] || null;
  overlayCard(`
    <div class="flex flex-col gap-sm">
      <span class="font-code text-label-sm uppercase text-primary">Lesson ${pad2(lessonNum)} complete</span>
      <h2 class="font-headline text-headline-lg">${esc(lesson.title)}</h2>
    </div>
    <div class="flex flex-col gap-md">
      <h3 class="font-code text-label-sm uppercase text-on-surface-muted">Concepts covered</h3>
      <ul class="flex flex-col gap-sm">
        ${lesson.chapters.map((c) => `<li class="flex items-start gap-md">
          <span class="text-primary shrink-0">✓</span>
          <span class="font-body text-body-sm"><span class="text-on-surface">${esc(c.title)}</span>
          <span class="text-on-surface-muted"> — ${esc(c.concept)}</span></span>
        </li>`).join('')}
      </ul>
    </div>
    <div class="flex flex-col gap-sm">
      <h3 class="font-code text-label-sm uppercase text-on-surface-muted">Projects touched</h3>
      <div class="flex flex-wrap gap-xs">${lessonProjects(lesson).map((p) => chip(p)).join('')}</div>
    </div>
    <div class="flex items-center gap-md">
      <div class="flex-1 h-1.5 rounded-sm bg-surface-raised overflow-hidden">
        <div class="h-full bg-primary" style="width:${pct}%"></div>
      </div>
      <span class="font-code text-label-sm text-on-surface-muted tabular-nums">${done} / ${chapters.length} chapters · ${pct}%</span>
    </div>
    <div class="flex flex-wrap gap-sm justify-end">
      <a href="#course" data-close-overlay class="px-lg py-sm min-h-10 inline-flex items-center rounded-sm border border-border-hairline text-on-surface-muted font-label text-label-md hover:text-on-surface hover:bg-surface-raised">Back to course</a>
      ${nextLesson
        ? `<a href="#${nextLesson.chapters[0].id}" class="px-lg py-sm min-h-10 inline-flex items-center rounded-sm bg-primary text-on-primary font-label text-label-md font-semibold hover:brightness-110">Next lesson →</a>`
        : `<a href="#course-complete" class="px-lg py-sm min-h-10 inline-flex items-center rounded-sm bg-primary text-on-primary font-label text-label-md font-semibold hover:brightness-110">Finish →</a>`}
    </div>`, 'max-w-lg');
}

function showCourseComplete() {
  const done = doneCount();
  overlayCard(`
    <div class="flex flex-col gap-sm">
      <span class="font-code text-label-sm uppercase text-primary">${done} / ${chapters.length} chapters complete</span>
      <h2 class="font-headline text-headline-lg">Solidity From Real Projects</h2>
      <p class="font-body text-body-md text-on-surface-muted">You have implemented and tested core mechanisms across all 10 lessons: tokens, multisig, AMMs, lending, oracles, bridges, proxies, account abstraction, governance and safe withdrawals.</p>
    </div>
    <div class="flex flex-col gap-sm">
      <div class="flex items-center justify-between gap-md">
        <h3 class="font-code text-label-sm uppercase text-on-surface-muted">Protocols you have rebuilt pieces of</h3>
        <span class="font-code text-label-sm text-on-surface-muted">46 / 46</span>
      </div>
      <div class="flex flex-wrap gap-xs">
        ${(window.PROJECTS || []).map((p) => chip(p.name)).join('')}
      </div>
    </div>
    <div class="rounded-md bg-surface border border-border-hairline border-l-2 border-l-primary p-lg flex flex-col gap-xs">
      <h3 class="font-code text-label-sm uppercase text-primary">Next step</h3>
      <p class="font-body text-body-sm text-on-surface-muted">Take the deep-dive exercise for any project in the index, then read that protocol's real contracts and audit reports with the mechanism already in your hands.</p>
    </div>
    ${supportBlockHtml('I just completed Learn Solidity: From Real Projects by @sama_pwn, 50 chapters rebuilding real protocol mechanisms in Solidity.')}
    <div class="flex flex-wrap gap-sm justify-end">
      <a href="#course" data-close-overlay class="px-lg py-sm min-h-10 inline-flex items-center rounded-sm border border-border-hairline text-on-surface-muted font-label text-label-md hover:text-on-surface hover:bg-surface-raised">Back to course</a>
      <a href="#L01C01" class="px-lg py-sm min-h-10 inline-flex items-center rounded-sm bg-primary text-on-primary font-label text-label-md font-semibold hover:brightness-110">Review chapters</a>
    </div>`, 'max-w-2xl');
}

document.addEventListener('keydown', (e) => {
  if (e.key === 'Escape') closeOverlay();
});

let firstSupportChapterId = null;
document.addEventListener('click', (e) => {
  if (e.target.closest('[data-support-share]')) {
    store.supportShared = true;
    store.firstChapterSupportPending = false;
    save();
  }
  const nextLink = e.target.closest('[data-first-support-next]');
  if (nextLink) {
    /* Let navigation happen, then show the popup on the next chapter. */
    firstSupportChapterId = nextLink.getAttribute('data-first-support-next');
    setTimeout(() => {
      if (!firstSupportChapterId || store.supportShared) return;
      const doneCh = byId[firstSupportChapterId];
      firstSupportChapterId = null;
      store.firstChapterSupportPending = false;
      store.firstChapterSupportShown = true;
      save();
      if (doneCh) showFirstChapterSupport(doneCh);
    }, 450);
  }
});

/* ================= BOOT ================= */
(async function boot() {
  try {
    await loadManifest();
  } catch (e) {
    $('#app').innerHTML = `<main class="flex-1 max-w-5xl w-full mx-auto px-lg py-xl flex flex-col gap-lg">
      <h1 class="font-headline text-headline-lg">Course data not found</h1>
      <p class="font-body text-body-md text-on-surface-muted">Start the integrated server from the project root, then reload:</p>
      <code class="p-md rounded-sm bg-surface-panel border border-border-hairline font-code text-code-md select-all">python3 checker/server.py</code>
      <p class="font-body text-body-sm text-on-surface-muted">Then open <span class="font-code">http://127.0.0.1:8765</span></p>
    </main>`;
    return;
  }
  probeChecker().then(() => {
    // Re-render once health is known so offline banners are accurate,
    // unless the student is already mid-chapter with unsaved focus.
    const hash = location.hash.replace(/^#\/?/, '');
    if (!/^L\d{2}C\d{2}$/i.test(hash)) route();
    else if (checkerOnline === false) renderResults({ state: 'offline' });
  });
  route();
})();
