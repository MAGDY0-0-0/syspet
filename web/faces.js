// faces.js - BIMO's 7 moods (C). Each member drew at least one ASCII face.
//   face  : the ASCII face of the mood (shown in BIMO's speech bubble)
//   title : the headline of the speech bubble
//   say   : what BIMO says
//   ar    : the same in Egyptian Arabic (BIMO wears a tarboosh after all)
//   did   : how "What happened" writes a change to this mood
//   color : the colour of the mood (bars, dots, glow under BIMO)

const MOODS = {
  happy:    { face: "(^_^)v",  title: "Cool & happy",      color: "#4fd69c", did: "Calmed down",
              say: "Everything is under its limits. Life is good!",
              ar: "الحمد لله، كله تمام ومية مية!" },
  tired:    { face: "(~_~;)",  title: "Out of breath",     color: "#ffd166", did: "Got tired",
              say: "My CPU is running a marathon. Give me a break!",
              ar: "نَفَسي اتقطع... المعالج شغال على الآخر" },
  hungry:   { face: "(*Q*)",   title: "Starving!",         color: "#ff9f43", did: "Got hungry",
              say: "My disk is almost full. Free some space and feed me!",
              ar: "الهارد قرّب يتملي... أكّلوني مساحة!" },
  feverish: { face: "(@~@)",   title: "Running a fever",   color: "#ff6b4a", did: "Ran a fever",
              say: "Too many programs are crowding inside me!",
              ar: "برامج كتير جوايا... أنا سخن نار!" },
  scared:   { face: "(;O;)!",  title: "Someone's at the door!", color: "#ff4d8d", did: "Got scared",
              say: "My guard dog just barked. Go and check!",
              ar: "يا ساتر يا رب! حد غريب على الباب" },
  worried:  { face: "(._.;)",  title: "Trouble ahead...",  color: "#6cb8ff", did: "Got worried",
              say: "My brain sees a problem coming soon.",
              ar: "قلبي مش مطمّن... في مشكلة جاية" },
  sleeping: { face: "(u_u)zZ", title: "Nap time",          color: "#8f8ab0", did: "Fell asleep",
              say: "Nobody needs me right now. Zzz...",
              ar: "سيبوني أنام شوية... محدش محتاجني" },
};
