// app.js - the FACE of SysPet (C).
// Every 2 seconds it reads the files the senses write in data/ and updates the page.

const DATA = "../data/";
const $ = (id) => document.getElementById(id);

// read a file; "?t=" + time makes the browser fetch a fresh copy every time
async function read(name) {
  const res = await fetch(DATA + name + "?t=" + Date.now());
  if (!res.ok) throw new Error(name);
  return res.text();
}

function showBimo(s) {
  const mood = MOODS[s.mood] ? s.mood : "happy";
  document.body.className = "mood-" + mood;                       // CSS shows the right face and movement
  document.body.style.setProperty("--glow", MOODS[mood].glow);   // the screen colour
  $("mood").textContent = mood;
  $("ascii").textContent = MOODS[mood].face;
  $("say").textContent = MOODS[mood].say;
  $("reason").textContent = s.reason;
}

function showNumbers(s) {
  $("cpu").textContent = s.cpu + " %";
  $("mem").textContent = s.mem + " %";
  $("disk").textContent = (s.disk_free_mb / 1024).toFixed(1) + " GB";
  $("load").textContent = s.load1;
  $("procs").textContent = s.procs;
}

// alerts.log lines look like: epoch|time|mood|reason  -> show the newest 5
function showAlerts(text) {
  const list = $("alerts");
  list.innerHTML = "";
  const lines = text.trim().split("\n").filter(Boolean).slice(-5).reverse();
  for (const line of lines) {
    const [, time, mood, reason] = line.split("|");
    const li = document.createElement("li");
    li.textContent = "BIMO is " + mood + ": " + reason;
    const small = document.createElement("small");
    small.textContent = time;
    li.append(small);
    list.append(li);
  }
}

async function update() {
  try {
    const s = JSON.parse(await read("state.json"));
    const age = Math.round(Date.now() / 1000 - s.epoch);
    $("live").textContent = age < 15 ? "live · " + age + " s ago" : "no new data for " + age + " s";
    showBimo(s);
    showNumbers(s);
    showAlerts(await read("alerts.log").catch(() => ""));
  } catch (err) {
    $("live").textContent = "no data: start collector/collect.sh";
  }
}

update();
setInterval(update, 2000);
