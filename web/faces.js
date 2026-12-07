// faces.js - BIMO's moods (each member draws at least one ASCII face).
//   face : the ASCII face of the mood
//   say  : what BIMO says
//   glow : the colour of BIMO's screen

const MOODS = {
  happy:    { face: "\\(^o^)/", say: "Ahlan! Everything is fine.",           glow: "#6dfcb4" },
  tired:    { face: "(~_~;)",   say: "Yaa... my CPU is working too hard.",   glow: "#ffd36b" },
  hungry:   { face: "(*Q*)",    say: "My disk is almost full. I'm hungry!",  glow: "#ffab73" },
  feverish: { face: "(@~@)",    say: "Too many programs inside me! I'm hot!", glow: "#ff7b7b" },
  scared:   { face: "(;O;)!",   say: "Someone strange is at the door!",      glow: "#c4b5ff" },
  worried:  { face: "(o_O;)",   say: "Hmm... trouble is coming soon.",       glow: "#86c8ff" },
  sleeping: { face: "(-.-)zZ",  say: "Zzz... nobody is using me.",           glow: "#ffa8d6" },
};
