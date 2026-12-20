// report.js - the last-hour report (C). The same numbers as  bash report.sh, with a chart.
// It reads data/last-hour.csv (written by the brain every minute) and data/alerts.log once.

const $ = (id) => document.getElementById(id);
const get = (name) => fetch("../data/" + name + "?t=" + Date.now()).then((r) => (r.ok ? r.text() : ""));

async function main() {
  // last-hour.csv: time,epoch,cpu,mem,disk_free_mb,load1,procs,mood
  const rows = (await get("last-hour.csv")).trim().split("\n").slice(1).map((l) => l.split(","))
    .filter((f) => f.length >= 8);
  if (rows.length < 2) { $("period").textContent = "no data yet: run  bash start.sh  and wait one minute"; return; }

  const step = rows[1][1] - rows[0][1];
  $("period").textContent = rows[0][0].slice(11, 16) + " to " + rows[rows.length - 1][0].slice(11, 16) +
    " · " + rows.length + " readings";

  // 1. average, min and max of each number
  const cols = [["CPU", 2, "%"], ["Memory", 3, "%"], ["Free disk", 4, " MB"], ["Load", 5, ""], ["Processes", 6, ""]];
  $("stats").innerHTML = cols.map(([name, c, unit]) => {
    const v = rows.map((f) => +f[c]);
    const avg = v.reduce((a, b) => a + b, 0) / v.length;
    return `<div class="card stat"><h2>${name}</h2><b>${avg.toFixed(c === 5 ? 2 : 0)}${unit}</b>` +
           `<p>average · min ${Math.min(...v)}${unit} · max ${Math.max(...v)}${unit}</p></div>`;
  }).join("");

  // 2. CPU and memory over time (0-100 % drawn in a 600 x 100 box)
  const line = (c, cls) => '<polyline class="' + cls + '" points="' +
    rows.map((f, i) => (i * 600 / (rows.length - 1)).toFixed(1) + "," + (100 - f[c]).toFixed(1)).join(" ") + '"/>';
  const grid = [25, 50, 75].map((y) => `<line class="grid" x1="0" x2="600" y1="${y}" y2="${y}"/>`).join("");
  $("chart").innerHTML = grid + line(2, "cpu") + line(3, "mem");

  // 3. minutes in each mood
  const count = {};
  for (const f of rows) count[f[7]] = (count[f[7]] || 0) + 1;
  $("moods").innerHTML = Object.keys(count).sort((a, b) => count[b] - count[a]).map((m, i) => {
    const mood = MOODS[m] || { face: "", color: "#8b7cf6" };
    return `<div class="bar"><span>${m} <code>${mood.face}</code></span>` +
      `<div style="width:${(count[m] * 100 / rows.length).toFixed(1)}%;background:${mood.color};animation-delay:${i * 80}ms"></div>` +
      `<span>${(count[m] * step / 60).toFixed(1)} min · ${Math.round(count[m] * 100 / rows.length)}%</span></div>`;
  }).join("");

  // 4. the mood changes since the first reading
  const since = +rows[0][1];
  const alerts = (await get("alerts.log")).trim().split("\n").map((l) => l.split("|")).filter((a) => +a[0] >= since);
  $("feed").innerHTML = alerts.length ? "" : "<li class='none'>Nothing happened. BIMO was calm all hour.</li>";
  for (const [, time, mood, reason] of alerts.reverse()) {
    const m = MOODS[mood] || { did: mood, color: "#8b7cf6" };
    const li = document.createElement("li");
    li.innerHTML = `<i style="background:${m.color}"></i><div><b></b><span></span></div><time>${time.slice(11)}</time>`;
    li.querySelector("b").textContent = m.did;
    li.querySelector("span").textContent = reason;
    $("feed").append(li);
  }
}

main();
