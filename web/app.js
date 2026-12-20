// app.js - the FACE of SysPet (C).
// Every 2 seconds it reads data/state.json (the senses write it every 5 s) and updates BIMO and the gauges.
// Every 30 seconds it reads data/last-hour.csv (the brain writes it every minute) for the small lines and the bars.
// The limits come from syspet.conf, the same file the scripts use, so the page always shows the real limits.
// When the mood changes BIMO plays a short tune, and again for every new bark of the guard dog
// (after you press "Sound off" once: browsers block sound before a click; the page remembers it).

const DATA = "../data/";
const $ = (id) => document.getElementById(id);
const NET_BUSY_KBS = 100;   // BIMO's habit: its buttons blink when the network moves more than this
const LIMITS = { INTERVAL: 5, CPU_TIRED: 70, LOAD_TIRED: 4, DISK_HUNGRY_MB: 5000, PROCS_FEVER: 500 };
const OK = "#4fd69c", NEAR = "#ffc857", INFO = "#8b7cf6";
const RING = 2 * Math.PI * 33;   // length of the gauge circle (radius 33)

const bimo = BIMO.mount($("bimo"));
$("bimo").onclick = () => bimo.jump();   // poke BIMO

let shownMood = "";
let hour = [];          // rows of last-hour.csv
let lastEpoch = 0;
const netSeen = [];     // the network is not in history.csv: keep what this page has seen

// read a file from data/; "?t=" + time makes the browser fetch a fresh copy every time
async function read(name) {
  const res = await fetch(DATA + name + "?t=" + Date.now());
  if (!res.ok) throw new Error(name);
  return res.text();
}

// syspet.conf lines look like  CPU_TIRED=70   # comment
async function readLimits() {
  const text = await fetch("../syspet.conf").then((r) => (r.ok ? r.text() : "")).catch(() => "");
  for (const [, key, value] of text.matchAll(/^(\w+)=([\d.]+)/gm)) LIMITS[key] = +value;
}

// ---- the 6 gauges ----
const GAUGES = [
  ["cpu", "CPU", "left"], ["mem", "Memory", "left"], ["disk", "Disk", "left"],
  ["load", "Load", "right"], ["procs", "Processes", "right"], ["net", "Network", "right"],
];
for (const [id, name, side] of GAUGES) {
  $(side).insertAdjacentHTML("beforeend",
    `<div class="g" id="g-${id}">
       <div class="ring"><svg viewBox="0 0 76 76"><circle class="track" cx="38" cy="38" r="33"/>
         <circle class="arc" cx="38" cy="38" r="33" transform="rotate(-90 38 38)"/></svg><b>-</b></div>
       <div class="txt"><h3>${name}</h3><p>…</p><svg class="spark" viewBox="0 0 160 30" preserveAspectRatio="none"></svg></div>
     </div>`);
}

// ok (green) / near the limit (yellow, from 70 % of it) / over it (the colour of the mood it causes)
function level(value, limit, overColor, lowIsBad) {
  const ratio = lowIsBad ? limit / Math.max(value, 1) : value / limit;
  if (ratio >= 1) return ["over", overColor];
  if (ratio >= 0.7) return ["near", NEAR];
  return ["ok", OK];
}

// the number in the middle counts up or down to its new value
function countTo(el, value, decimals, suffix) {
  const from = parseFloat(el.dataset.v) || 0;
  el.dataset.v = value;
  const start = performance.now();
  function step(now) {
    const k = Math.min((now - start) / 600, 1);
    el.textContent = (from + (value - from) * (1 - (1 - k) ** 3)).toFixed(decimals) + suffix;
    if (k < 1) requestAnimationFrame(step);
  }
  requestAnimationFrame(step);
}

function setGauge(id, pct, value, decimals, suffix, sub, [state, color]) {
  const g = $("g-" + id);
  g.className = "g " + state;
  g.style.setProperty("--c", color);
  g.querySelector(".arc").style.strokeDasharray = (RING * Math.min(Math.max(pct, 0), 100) / 100).toFixed(1) + " " + RING;
  countTo(g.querySelector("b"), value, decimals, suffix);
  g.querySelector("p").textContent = sub;
}

// a small line of the last hour; a dashed line shows the limit
function spark(id, values, limit, max) {
  const svg = $("g-" + id).querySelector(".spark");
  if (values.length < 2) { svg.innerHTML = ""; return; }
  max = max || Math.max(limit || 0, ...values) * 1.15 || 1;
  const y = (v) => (28 - (v / max) * 26).toFixed(1);
  const points = values.map((v, i) => (i * 160 / (values.length - 1)).toFixed(1) + "," + y(v)).join(" ");
  svg.innerHTML = (limit ? `<line class="limit" x1="0" x2="160" y1="${y(limit)}" y2="${y(limit)}"/>` : "") +
    `<polygon class="area" points="0,30 ${points} 160,30"/><polyline class="line" points="${points}"/>`;
}

const peak = (col) => Math.max(...hour.map((r) => r[col]), 0);
const gb = (mb) => (mb / 1024).toFixed(1);

function showGauges(s) {
  setGauge("cpu", s.cpu, s.cpu, 0, "%", `peak ${peak("cpu")}% · tired at ${LIMITS.CPU_TIRED}%`,
           level(s.cpu, LIMITS.CPU_TIRED, MOODS.tired.color));
  setGauge("mem", s.mem, s.mem, 0, "%", s.mem_total_mb ? `${gb(s.mem * s.mem_total_mb / 100)} of ${gb(s.mem_total_mb)} GB used` : "of the memory is used",
           ["info", INFO]);
  const used = s.disk_total_mb ? 100 - s.disk_free_mb * 100 / s.disk_total_mb : 0;
  setGauge("disk", used, used, 0, "%", `${gb(s.disk_free_mb)} GB free · hungry under ${LIMITS.DISK_HUNGRY_MB} MB`,
           level(s.disk_free_mb, LIMITS.DISK_HUNGRY_MB, MOODS.hungry.color, true));
  setGauge("load", s.load1 * 100 / LIMITS.LOAD_TIRED, s.load1, 2, "", `peak ${peak("load").toFixed(2)} · tired at ${LIMITS.LOAD_TIRED}`,
           level(s.load1, LIMITS.LOAD_TIRED, MOODS.tired.color));
  setGauge("procs", s.procs * 100 / LIMITS.PROCS_FEVER, s.procs, 0, "", `peak ${peak("procs")} · fever at ${LIMITS.PROCS_FEVER}`,
           level(s.procs, LIMITS.PROCS_FEVER, MOODS.feverish.color));
  const net = s.net_kbs || 0;
  setGauge("net", net * 100 / NET_BUSY_KBS, net, 0, "", `KB/s in and out · over ${NET_BUSY_KBS} BIMO's buttons blink`,
           net > NET_BUSY_KBS ? ["busy", INFO] : ["info", INFO]);
  bimo.el.classList.toggle("net-busy", net > NET_BUSY_KBS);
  if (s.epoch !== lastEpoch) { netSeen.push(net); if (netSeen.length > 720) netSeen.shift(); }
  spark("net", netSeen);
}

// ---- BIMO and his speech bubble ----
function showBimo(s) {
  const mood = MOODS[s.mood] ? s.mood : "happy";
  $("reason").textContent = s.reason;
  if (mood === shownMood) return;

  const m = MOODS[mood];
  $("root").dataset.tone = mood;
  $("root").style.setProperty("--mood", m.color);
  $("title").textContent = m.title;
  $("say").textContent = m.say;
  $("ar").textContent = m.ar;
  $("ascii").textContent = m.face;
  document.title = "BIMO is " + mood + " · SysPet";
  bimo.setMood(mood);
  if (shownMood) {                         // not on the first load: BIMO jumps, the bubble pops
    bimo.jump();
    $("bubble").classList.remove("pop");
    void $("bubble").offsetWidth;
    $("bubble").classList.add("pop");
    playTune(mood);
  }
  shownMood = mood;
}

// ---- sound: a few square-wave notes, like an old game console (Web Audio, no sound files) ----
const TUNES = {                    // notes in Hz: going up = feeling better, going down = feeling worse
  happy: [523, 659, 784], sleeping: [392, 330, 262], worried: [440, 415, 440, 415],
  tired: [392, 349, 294], hungry: [330, 330, 262], feverish: [880, 622, 880, 622], scared: [988, 740, 988, 740],
};
let audio = null;                  // null = sound off
function playTune(mood) {
  if (!audio) return;
  if (audio.state === "suspended") audio.resume();     // the browser may pause sound in a background tab
  let t = audio.currentTime + 0.05;
  for (const hz of TUNES[mood] || []) {
    const note = audio.createOscillator(), volume = audio.createGain();
    note.type = "square";
    note.frequency.value = hz;
    volume.gain.setValueAtTime(0.25, t);                 // 25 % volume, then fade out
    volume.gain.exponentialRampToValueAtTime(0.001, t + 0.28);
    note.connect(volume).connect(audio.destination);
    note.start(t);
    note.stop(t + 0.3);
    t += 0.22;                                           // a short gap between notes
  }
}
function showSound() {
  const waiting = audio && audio.state !== "running";
  $("sound").textContent = !audio ? "Sound off" : waiting ? "Click to hear BIMO" : "Sound on";
  $("sound").classList.toggle("on", !!audio && !waiting);
}
$("sound").onclick = () => {
  if (audio && audio.state !== "running") audio.resume();              // on after a reload: this click wakes it up
  else if (audio) { audio.close(); audio = null; }
  else audio = new AudioContext();
  localStorage.setItem("syspet-sound", audio ? "on" : "off");          // remember it after a reload
  if (audio) setTimeout(() => { playTune(shownMood); showSound(); }, 100);   // play the mood now, so you know it works
  showSound();
};
// Sound was on before the reload: the browser only lets it play after a click on the page
if (localStorage.getItem("syspet-sound") === "on") {
  audio = new AudioContext();
  document.addEventListener("click", function wake(e) {
    if (e.target.id === "sound") return;                               // the button does it itself
    audio && audio.resume().then(showSound);
    document.removeEventListener("click", wake);
  });
  setTimeout(showSound, 200);
}

// ---- what happened: alerts.log lines look like  epoch|time|mood|reason ----
const ago = (s) => (s < 60 ? s + " s" : s < 3600 ? Math.floor(s / 60) + " min" : Math.floor(s / 3600) + " h") + " ago";
let newestAlert = 0;

function showFeed(text, moodBefore) {
  const now = Date.now() / 1000;
  const lines = text.trim().split("\n").filter(Boolean).slice(-5).reverse().map((l) => l.split("|"));
  $("feed").innerHTML = "";
  for (const [epoch, , mood, reason] of lines) {
    const m = MOODS[mood] || { did: mood, color: INFO };
    const li = document.createElement("li");
    if (newestAlert && +epoch > newestAlert) li.className = "new";
    li.innerHTML = `<i style="background:${m.color}"></i><div><b></b><span></span></div><time>${ago(Math.round(now - epoch))}</time>`;
    li.querySelector("b").textContent = m.did;
    li.querySelector("span").textContent = reason;
    $("feed").append(li);
  }
  // a new bark while BIMO is ALREADY scared is not a mood change, but it is a new alarm: play it again
  if (newestAlert && moodBefore === "scared" && lines.some(([epoch, , mood]) => +epoch > newestAlert && mood === "scared"))
    playTune("scared");
  if (lines.length) newestAlert = Math.max(newestAlert, +lines[0][0]);
  if (!lines.length) $("feed").innerHTML = "<li class='none'>Nothing yet. BIMO has been calm.</li>";
}

async function update() {
  try {
    const s = JSON.parse(await read("state.json"));
    const age = Math.round(Date.now() / 1000 - s.epoch);
    $("live").className = "chip live " + (age < 15 ? "on" : "stale");
    $("live").textContent = age < 15 ? "Live · " + age + " s ago" : "No new data for " + age + " s";
    if (s.cores) $("machine").textContent = `${s.cores} cores · ${gb(s.mem_total_mb)} GB RAM · checks every ${LIMITS.INTERVAL} s`;
    const moodBefore = shownMood;
    showBimo(s);
    showGauges(s);
    lastEpoch = s.epoch;
    showFeed(await read("alerts.log").catch(() => ""), moodBefore);
  } catch (err) {
    $("live").className = "chip live stale";
    $("live").textContent = "No data · run  bash start.sh";
  }
}

// ---- the last hour ----
// last-hour.csv: time,epoch,cpu,mem,disk_free_mb,load1,procs,mood
const HEIGHT = { sleeping: 30, happy: 48, worried: 62, tired: 72, hungry: 80, feverish: 90, scared: 100 };

function drawBars() {
  const now = Date.now() / 1000;
  const minutes = Array.from({ length: 60 }, () => ({}));
  for (const r of hour) {
    const m = 59 - Math.floor((now - r.epoch) / 60);
    if (m >= 0) minutes[m][r.mood] = (minutes[m][r.mood] || 0) + 1;
  }
  const total = {};
  const first = !$("bars").children.length;
  $("bars").innerHTML = "";
  minutes.forEach((count, i) => {
    const mood = Object.keys(count).sort((a, b) => count[b] - count[a])[0];   // the mood of most of that minute
    const bar = document.createElement("i");
    if (mood && MOODS[mood]) {
      bar.style.background = MOODS[mood].color;
      bar.style.height = HEIGHT[mood] + "%";
      total[mood] = (total[mood] || 0) + 1;
    } else bar.className = "empty";
    if (first) { bar.classList.add("grow"); bar.style.animationDelay = i * 8 + "ms"; }
    bar.title = (60 - i) + " min ago: " + (mood || "no data");
    $("bars").append(bar);
  });
  const most = Object.keys(total).sort((a, b) => total[b] - total[a])[0];
  $("hour-note").textContent = (most ? "mostly " + most + " · " : "") + "1 bar = 1 min";
}

async function updateHour() {
  try {
    hour = (await read("last-hour.csv")).trim().split("\n").slice(1).map((line) => {
      const f = line.split(",");
      return { epoch: +f[1], cpu: +f[2], mem: +f[3], disk: +f[4], load: +f[5], procs: +f[6], mood: f[7] };
    });
  } catch (err) { return; }   // no last-hour.csv yet: the brain writes it after its first minute
  spark("cpu", hour.map((r) => r.cpu), LIMITS.CPU_TIRED, 100);
  spark("mem", hour.map((r) => r.mem), 0, 100);
  spark("disk", hour.map((r) => r.disk / 1024), LIMITS.DISK_HUNGRY_MB / 1024);
  spark("load", hour.map((r) => r.load), LIMITS.LOAD_TIRED);
  spark("procs", hour.map((r) => r.procs), LIMITS.PROCS_FEVER);
  drawBars();
}

$("legend").innerHTML = Object.keys(MOODS).map((m) => `<span><i style="background:${MOODS[m].color}"></i>${m}</span>`).join("");

readLimits().then(() => {
  updateHour().then(update);
  setInterval(update, 2000);
  setInterval(updateHour, 30000);
});

// parts added by the other members, each in its own file (a missing file is simply skipped)
for (const file of ["guard-panel.js", "brain-bubble.js"]) {
  const script = document.createElement("script");
  script.src = file;
  document.body.append(script);
}
