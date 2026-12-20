// guard-panel.js - the GUARD DOG on the page (B).
// Every 3 seconds it reads data/guard-ok.txt "epoch|rounds|barks|check that is off" (the dog writes it after every round)
// and data/guard.txt "epoch|what it barked at". For 60 s after a bark the card turns red and the dog shakes.

(function () {
  const card = document.createElement("div");
  card.className = "card guard";
  card.innerHTML = `
    <h2>Guard dog <small id="g-count">…</small></h2>
    <div class="dog-row">
      <svg class="dog" viewBox="0 -14 64 78" aria-label="guard dog">
        <text class="woof" x="32" y="-2" text-anchor="middle">WOOF!</text>
        <path class="ear l" d="M14 14 L5 36 L20 31 Z"/><path class="ear r" d="M50 14 L59 36 L44 31 Z"/>
        <circle class="head" cx="32" cy="34" r="20"/>
        <circle class="eye" cx="25" cy="30" r="3"/><circle class="eye" cx="39" cy="30" r="3"/>
        <ellipse class="nose" cx="32" cy="40" rx="5" ry="3.5"/>
        <path class="mouth" d="M26 46 Q32 51 38 46"/>
      </svg>
      <div><b id="g-duty">…</b><p id="g-last">Sniffs ports, files, logins and CPU hogs every 10 s</p></div>
    </div>
    <div class="ticks">
      <span data-check="open port">Ports</span><span data-check="file">Files</span>
      <span data-check="login">Logins</span><span data-check="program">CPU hogs</span>
    </div>`;
  const hour = document.querySelector(".dock .hour");
  if (hour) hour.after(card); else document.querySelector(".dock").append(card);

  const style = document.createElement("style");
  style.textContent = `
    .dog-row { display: flex; align-items: center; gap: 14px; }
    .dog-row p { color: var(--mut); font-size: 12.5px; font-weight: 500; }
    .dog { width: 54px; flex: none; overflow: visible; }
    .dog .head { fill: #c98b4f; } .dog .ear { fill: #8a5a2b; transform-box: fill-box; transform-origin: 50% 0; }
    .dog .eye, .dog .nose { fill: #1b1726; }
    .dog .mouth { fill: none; stroke: #1b1726; stroke-width: 2.5; stroke-linecap: round; }
    .dog .woof { font: 800 11px Nunito, sans-serif; fill: #ff4d8d; opacity: 0; }
    .ticks { display: flex; gap: 6px; flex-wrap: wrap; margin-top: 12px; }
    .ticks span { padding: 4px 10px; border-radius: 999px; background: var(--card2); font-size: 12px; transition: background .3s; }
    .ticks span::before { content: "✓ "; color: #4fd69c; }
    .ticks span.bad { background: rgba(255, 77, 141, .2); color: #ffb3cf; }
    .ticks span.bad::before { content: "! "; color: #ff4d8d; }
    .ticks span.skip { color: var(--mut); text-decoration: line-through; }
    .ticks span.skip::before { content: "– "; color: var(--mut); }
    .guard { transition: border-color .4s; }
    .guard:not(.off) .ear { animation: listen 4s ease-in-out infinite; }
    .guard.off { opacity: .55; } .guard.off .ticks span::before { content: "– "; color: var(--mut); }
    .guard.barking { border-color: #ff4d8d; box-shadow: 0 0 24px -6px #ff4d8d; }
    .guard.barking .dog { animation: dog-shake .12s linear infinite; }
    .guard.barking .woof { animation: woof .8s ease-out infinite; }
    @keyframes listen { 0%, 80%, 100% { transform: rotate(0) } 88% { transform: rotate(-12deg) } }
    @keyframes dog-shake { 25% { transform: translateX(-2px) } 75% { transform: translateX(2px) } }
    @keyframes woof { 0% { opacity: 0; transform: translateY(4px) } 30% { opacity: 1 } 100% { opacity: 0; transform: translateY(-6px) } }`;
  document.head.append(style);

  const read = (name) => fetch("../data/" + name + "?t=" + Date.now()).then((r) => (r.ok ? r.text() : "")).catch(() => "");
  const ago = (s) => (s < 60 ? s + " s" : s < 3600 ? Math.floor(s / 60) + " min" : Math.floor(s / 3600) + " h") + " ago";
  const $ = (id) => document.getElementById(id);

  async function update() {
    const now = Math.floor(Date.now() / 1000);
    const [okEpoch, rounds, barks, off = ""] = (await read("guard-ok.txt")).trim().split("|");
    const onDuty = okEpoch && now - okEpoch < 30;
    $("g-duty").textContent = onDuty ? "On duty" : "Not running (bash start.sh)";
    $("g-count").textContent = onDuty ? rounds + " rounds · " + barks + " barks" : "";
    card.classList.toggle("off", !onDuty);

    const [barkEpoch, ...msg] = (await read("guard.txt")).trim().split("|");
    const what = msg.join("|");
    const barking = !!barkEpoch && now - barkEpoch < 60;
    card.classList.toggle("barking", barking);
    $("g-last").textContent = barkEpoch ? "Last bark: " + what + " (" + ago(now - barkEpoch) + ")"
                                        : "Sniffs ports, files, logins and CPU hogs every 10 s";
    // the check that barked turns red
    for (const tick of card.querySelectorAll(".ticks span"))
      tick.classList.toggle("bad", barking && what.includes(tick.dataset.check));
    // a check the dog can't do on this laptop (no auth.log) is grey, not a green tick
    const logins = card.querySelector('[data-check="login"]');
    logins.classList.toggle("skip", onDuty && off === "logins");
    logins.title = off === "logins" ? "No /var/log/auth.log on this laptop: this check is off" : "";
  }
  update();
  setInterval(update, 3000);
})();
