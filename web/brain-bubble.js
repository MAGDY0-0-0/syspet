// brain-bubble.js - what the BRAIN thinks, as a thought cloud next to BIMO (A).
// Every 10 seconds it reads data/brain.txt "epoch|ok or worried|message" (the brain writes it every minute).
// It also shows BIMO's memory (data/memory.txt): the worst day of the week and 3 achievements.

(function () {
  const cloud = document.createElement("div");
  cloud.className = "cloud";
  cloud.innerHTML = '<small>BIMO\'s brain · next 30 min</small><b></b><span></span>';
  document.querySelector(".center").prepend(cloud);

  const style = document.createElement("style");
  style.textContent = `
    .cloud { position: absolute; top: 14px; right: calc(50% + 86px); width: 210px; z-index: 2; padding: 10px 14px;
             background: var(--card2); border: 1px solid var(--line); border-radius: 18px 18px 4px 18px;
             animation: drift 5s ease-in-out infinite; transition: border-color .4s, background .4s; }
    .cloud::after { content: ""; position: absolute; right: -14px; bottom: -12px; width: 12px; height: 12px;
             border-radius: 50%; background: inherit; border: inherit; }
    .cloud small { display: block; color: var(--mut); font-size: 11px; letter-spacing: .03em; }
    .cloud b { display: block; font: 700 15px/1.25 "Baloo 2", sans-serif; }
    .cloud span { display: block; color: var(--mut); font-size: 12px; font-weight: 500; }
    .cloud.worried { background: #1e2d45; border-color: #6cb8ff; }
    .cloud.worried b { color: #9fd3ff; }
    .cloud.off { display: none; }
    @keyframes drift { 50% { transform: translateY(-5px); } }
    @media (max-width: 640px) { .cloud { position: static; width: auto; margin-bottom: 8px; } .cloud::after { display: none; } }`;
  document.head.append(style);

  const say = (big, small) => { cloud.querySelector("b").textContent = big; cloud.querySelector("span").textContent = small; };

  async function update() {
    const res = await fetch("../data/brain.txt?t=" + Date.now()).catch(() => null);
    const text = res && res.ok ? (await res.text()).trim() : "";
    const [epoch, status, message = ""] = text.split("|");
    cloud.classList.toggle("off", !epoch || Date.now() / 1000 - epoch > 180);   // the brain is not running
    cloud.classList.toggle("worried", status === "worried");
    if (status === "worried") say("Careful: " + message, "a straight line through the last 30 min says so");
    else if (message.startsWith("learning")) say("Still learning…", message.replace("learning: ", ""));
    else say("Looks calm", message.replace("trend per min:", "every minute:"));
  }
  update();
  setInterval(update, 10000);

  // ---- BIMO's memory: data/memory.txt (memory.awk, every minute) -> a card under the dock ----
  const mem = document.createElement("div");
  mem.className = "card memory";
  mem.innerHTML = '<h2>BIMO\'s memory <small>last 7 days</small></h2><div class="worst"></div><div class="badges"></div>';
  document.querySelector(".dock").append(mem);

  const memStyle = document.createElement("style");
  memStyle.textContent = `
    .memory { grid-column: 1 / -1; display: grid; grid-template-columns: auto 1fr 2fr; gap: 18px; align-items: center; }
    .memory h2 { margin: 0; }
    .memory .worst b { display: block; font: 700 16px/1.2 "Baloo 2", sans-serif; }
    .memory .worst span { color: var(--mut); font-size: 12.5px; }
    .badges { display: grid; grid-template-columns: repeat(3, 1fr); gap: 10px; }
    .badge { padding: 8px 10px; border-radius: 12px; background: var(--card2); font-size: 12.5px; }
    .badge b { display: block; font-size: 13px; }
    .badge i { display: block; height: 5px; margin-top: 6px; border-radius: 3px; background: var(--line); overflow: hidden; }
    .badge i::after { content: ""; display: block; height: 100%; width: var(--p); background: var(--mut); transition: width .8s; }
    .badge.won { box-shadow: inset 0 0 0 1px #ffc857; }
    .badge.won b::before { content: "★ "; color: #ffc857; }
    .badge.won i::after { background: #ffc857; }
    @media (max-width: 1100px) { .memory { grid-template-columns: 1fr; } }
    @media (max-width: 640px) { .badges { grid-template-columns: 1fr; } }`;
  document.head.append(memStyle);

  const BADGES = [                  // name in memory.txt, title, goal, unit
    ["no_fever", "A day without fever", 24, "h"],
    ["no_scare", "Guard dog quiet for a day", 24, "h"],
    ["calm", "One calm hour", 60, "min"],
  ];

  async function updateMemory() {
    const res = await fetch("../data/memory.txt?t=" + Date.now()).catch(() => null);
    const text = res && res.ok ? await res.text() : "";
    const m = {};
    for (const line of text.trim().split("\n")) { const [k, ...v] = line.split("|"); m[k] = v; }
    mem.hidden = !text;

    const worst = mem.querySelector(".worst");
    if (m.worst) {
      const day = new Date(m.worst[0] + "T12:00").toLocaleDateString("en-GB", { weekday: "short", day: "numeric", month: "short" });
      worst.innerHTML = "<span>Worst day</span><b></b><span></span>";
      worst.querySelector("b").textContent = day;
      worst.querySelectorAll("span")[1].textContent = m.worst[1] + " min unwell, mostly " + m.worst[2];
    } else worst.innerHTML = "<span>Worst day</span><b>None this week</b>";

    mem.querySelector(".badges").innerHTML = BADGES.map(([key, title, goal, unit]) => {
      const have = parseFloat((m[key] || [0])[0]) || 0;
      const won = have >= goal;
      return `<div class="badge${won ? " won" : ""}" style="--p:${Math.min(100, (have / goal) * 100)}%">
                <b>${title}</b>${won ? "done" : Math.floor(have) + " of " + goal + " " + unit}<i></i></div>`;
    }).join("");
  }
  updateMemory();
  setInterval(updateMemory, 60000);
})();
