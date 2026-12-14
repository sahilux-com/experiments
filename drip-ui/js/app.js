import { brands, overview, upgrades } from './data.js';
import { icons, marks, sockTrio, hamper } from './art.js';

const $ = (sel, root = document) => root.querySelector(sel);
const stage = $('#stage');
const reduceMotion = matchMedia('(prefers-reduced-motion: reduce)').matches;

/* ---------- stage fit ---------- */

const STAGE_W = 393;
const STAGE_H = 852;

function fitStage() {
  const fit = Math.min(innerWidth / STAGE_W, innerHeight / STAGE_H);
  // On phones the stage fills the window; on larger screens leave a margin around the device.
  const phone = innerWidth <= 500;
  stage.style.setProperty('--fit', phone ? fit : Math.min(1, fit * 0.96));
  stage.classList.toggle('is-fullbleed', phone);
}

addEventListener('resize', fitStage);
fitStage();

/* ---------- navigation ----------
   Screen changes go through go(). Today this only flips classes and CSS does a
   plain fade / push. The shader transitions from the reference video plug in here:
   `transitions[from>to]` can return a promise that runs the effect before the swap. */

const screens = { home: $('#home'), overview: $('#overview'), rewards: $('#rewards') };
const transitions = {
  // 'home>overview': async ({ from, to }) => {},   // liquid warp + blur dissolve
  // 'overview>home': async ({ from, to }) => {},
  // 'home>rewards':  async ({ from, to }) => {},   // push + staggered reveal
  // 'rewards>home':  async ({ from, to }) => {},
};

let current = 'home';
let busy = false;

async function go(next) {
  if (busy || next === current) return;
  busy = true;
  const run = transitions[`${current}>${next}`];
  if (run) await run({ from: screens[current], to: screens[next] });
  for (const [name, el] of Object.entries(screens)) {
    const on = name === next;
    el.classList.toggle('is-active', on);
    el.toggleAttribute('inert', !on);
    el.setAttribute('aria-hidden', String(!on));
  }
  stage.dataset.screen = next;
  if (next === 'home') startTabTimer();
  else stopTabTimer();
  current = next;
  busy = false;
}

/* ---------- screen 1: brand tabs + products ---------- */

const tabsEl = $('#brandTabs');
const productsEl = $('#products');
const TAB_MS = 6000;
let activeBrand = 0;
let tabTimer = 0;

tabsEl.style.setProperty('--tab-ms', `${TAB_MS}ms`);
tabsEl.innerHTML = brands
  .map(
    (b, i) => `
    <button class="brand-tab" type="button" role="tab" data-i="${i}">
      ${marks[b.mark]}<span>${b.name}</span>
    </button>`
  )
  .join('');

function renderProducts(brand) {
  productsEl.innerHTML = brand.products
    .map(
      (p) => `
      <article class="product">
        <div class="product-media" style="background:${p.bg}">
          ${p.art}
          <span class="product-tag">${p.tag}</span>
        </div>
        <div class="product-info">
          <p class="product-brand">${brand.name}</p>
          <p class="product-name">${p.name}</p>
          <p class="product-price">${p.price} <s>${p.mrp}</s></p>
          <span class="product-off">${p.off}</span>
        </div>
      </article>`
    )
    .join('');
  // The reference rests with the first card slightly off the left edge.
  productsEl.scrollLeft = 50;
}

function setBrand(i, { scroll = true } = {}) {
  activeBrand = (i + brands.length) % brands.length;
  [...tabsEl.children].forEach((tab, n) => {
    const on = n === activeBrand;
    tab.classList.toggle('is-active', on);
    tab.setAttribute('aria-selected', String(on));
  });
  if (scroll) tabsEl.scrollLeft = tabsEl.children[activeBrand].offsetLeft - 15;
  renderProducts(brands[activeBrand]);
  startTabTimer();
}

function startTabTimer() {
  stopTabTimer();
  if (reduceMotion) return;
  // restart the CSS progress bar on the active tab
  const tab = tabsEl.children[activeBrand];
  tab.classList.remove('is-active');
  void tab.offsetWidth;
  tab.classList.add('is-active');
  tabTimer = setTimeout(() => setBrand(activeBrand + 1), TAB_MS);
}

function stopTabTimer() {
  clearTimeout(tabTimer);
}

tabsEl.addEventListener('click', (e) => {
  const tab = e.target.closest('.brand-tab');
  if (tab) setBrand(Number(tab.dataset.i));
});

$('#btnHome').innerHTML = icons.home;
$('#btnOverview').addEventListener('click', () => {
  go('overview');
  // rest position from the reference: the previous row just peeks in at the top
  $('#overviewScroll').scrollTop = 80;
});
$('#btnRewards').addEventListener('click', () => go('rewards'));

/* ---------- screen 2: overview ---------- */

$('#overviewScroll').innerHTML = overview
  .map(
    (s) => `
    <section class="ov-section${s.current ? ' is-current' : ''}">
      <h2 class="ov-title">${s.title}</h2>
      <div class="ov-row">
        ${s.items
          .map((it) =>
            typeof it === 'string'
              ? `<div class="ov-item">${it}</div>`
              : `<div class="ov-item is-tile">${it.art}</div>`
          )
          .join('')}
      </div>
    </section>`
  )
  .join('');

$('#btnCloseOverview').innerHTML = icons.close;
$('#btnCloseOverview').addEventListener('click', () => go('home'));

/* ---------- screen 3: rewards ---------- */

const cardsEl = $('#rwCards');
const labelsEl = $('#rwLabels');
const trackEl = $('#rwTrack');
const knobEl = $('#rwKnob');
const sliderEl = $('#rwSlider');
let level = 1;

$('#btnBack').innerHTML = icons.back;
$('#btnBack').addEventListener('click', () => go('home'));
$('.rw-play').innerHTML = icons.play;

cardsEl.innerHTML = upgrades
  .map(
    (u) => `
    <article class="rw-card" data-level="${u.level}">
      <h3 class="rw-card-title">Upgrade ${u.label}</h3>
      <span class="rw-card-lock">${icons.lock}</span>
      <p class="rw-card-spend"><b>${u.spend}</b> lifetime spends</p>
      <div class="rw-meter"><span>₹0 / ${u.spend}</span><span>SHOP FOR ${u.spend} TO UNLOCK</span></div>
    </article>`
  )
  .join('');

// labels 00–10 and one dot per step
for (let i = 0; i <= upgrades.length; i++) {
  const label = document.createElement('span');
  label.className = 'rw-label';
  label.style.setProperty('--i', i);
  label.textContent = String(i).padStart(2, '0');
  labelsEl.append(label);

  const dot = document.createElement('span');
  dot.className = 'rw-dot';
  dot.style.setProperty('--i', i);
  dot.dataset.level = i;
  trackEl.insertBefore(dot, knobEl);
}

$('#giftMain .bubble-art').innerHTML = sockTrio();
$('#giftNext .bubble-art').innerHTML = hamper();

function setLevel(next, { scrollCards = true } = {}) {
  level = Math.max(1, Math.min(upgrades.length, next));
  const u = upgrades[level - 1];
  sliderEl.style.setProperty('--level', level);
  [...labelsEl.children].forEach((el, i) => {
    el.classList.toggle('is-active', i === level);
    el.classList.toggle('is-past', i < level);
  });
  $('#rwCopy').innerHTML = `${u.spend} away from the ${u.ordinal} free gift<br>like <b>${u.gift}</b>`;
  $('#giftNextName').textContent = u.nextGift;
  if (scrollCards) {
    const card = cardsEl.children[level - 1];
    cardsEl.scrollTo({ left: card.offsetLeft - 35, behavior: reduceMotion ? 'auto' : 'smooth' });
  }
}

trackEl.addEventListener('click', (e) => {
  const dot = e.target.closest('.rw-dot');
  if (dot) setLevel(Number(dot.dataset.level));
});

// drag the knob; it snaps to the nearest step on release
knobEl.addEventListener('pointerdown', (e) => {
  knobEl.setPointerCapture(e.pointerId);
  const scale = stage.getBoundingClientRect().width / STAGE_W;
  const step = 30.8;
  const move = (ev) => {
    const x = (ev.clientX - trackEl.getBoundingClientRect().left) / scale;
    setLevel(Math.round((x - 20) / step));
  };
  const up = () => {
    knobEl.removeEventListener('pointermove', move);
    knobEl.removeEventListener('pointerup', up);
    knobEl.removeEventListener('pointercancel', up);
  };
  knobEl.addEventListener('pointermove', move);
  knobEl.addEventListener('pointerup', up);
  knobEl.addEventListener('pointercancel', up);
});

// swiping the cards moves the slider too
let cardScrollTimer = 0;
cardsEl.addEventListener('scroll', () => {
  clearTimeout(cardScrollTimer);
  cardScrollTimer = setTimeout(() => {
    const nearest = Math.round(cardsEl.scrollLeft / (323 + 16)) + 1;
    if (nearest !== level) setLevel(nearest, { scrollCards: false });
  }, 120);
});

/* ---------- boot ---------- */

setBrand(0, { scroll: false });
setLevel(1, { scrollCards: false });
for (const [name, el] of Object.entries(screens)) {
  el.classList.toggle('is-active', name === current);
  el.toggleAttribute('inert', name !== current);
}

// handy for trying screens from the console, and for the transition work later
window.drip = { go, setBrand, setLevel, transitions, screens };
