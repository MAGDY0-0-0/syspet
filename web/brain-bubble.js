// brain-bubble.js - what the BRAIN thinks, as a thought cloud next to BIMO (A).
// Every 10 seconds it reads data/brain.txt "epoch|ok or worried|message" (the brain writes it every minute).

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
})();
