// bimo.js - draws BIMO (C). BIMO.mount(element) puts the drawing in the element and returns
// { setMood, jump, el }. bimo.css moves it: every mood has its own face and animation.

const BIMO = (function () {
  // the face on the screen for each mood (the screen is the box x 60..140, y 42..102)
  const FACES = {
    happy:    '<ellipse class="eye" cx="86" cy="68" rx="5.5" ry="7"/><ellipse class="eye" cx="114" cy="68" rx="5.5" ry="7"/>' +
              '<path class="line" d="M90 82 q10 10 20 0"/>',
    tired:    '<path class="eye" d="M80 66 a6 6 0 0 0 12 0z"/><path class="eye" d="M108 66 a6 6 0 0 0 12 0z"/>' +
              '<path class="line" d="M79 65.5 h14 M107 65.5 h14"/><ellipse class="eye pant" cx="100" cy="88" rx="6" ry="4.5"/>',
    hungry:   '<ellipse class="eye" cx="86" cy="66" rx="7" ry="8.5"/><ellipse class="eye" cx="114" cy="66" rx="7" ry="8.5"/>' +
              '<circle class="shine" cx="89" cy="62.5" r="2.4"/><circle class="shine" cx="117" cy="62.5" r="2.4"/>' +
              '<path class="eye" d="M90 82 q10 14 20 0z"/>',
    feverish: '<path class="line" d="M80 62 l9 6 -9 6"/><path class="line" d="M120 62 l-9 6 9 6"/>' +
              '<ellipse class="eye" cx="100" cy="87" rx="5" ry="4"/>',
    scared:   '<circle class="ring" cx="86" cy="68" r="8"/><circle class="eye" cx="86" cy="69" r="3"/>' +
              '<circle class="ring" cx="114" cy="68" r="8"/><circle class="eye" cx="114" cy="69" r="3"/>' +
              '<path class="line" d="M86 88 q3.5 -4 7 0 t7 0 t7 0 t7 0"/>',
    worried:  '<path class="line" d="M78 59 l13 -5 M122 59 l-13 -5"/>' +
              '<circle class="ring" cx="86" cy="70" r="6.5"/><circle class="ring" cx="114" cy="70" r="6.5"/>' +
              '<g class="look"><circle class="eye" cx="86" cy="70" r="3"/><circle class="eye" cx="114" cy="70" r="3"/></g>' +
              '<path class="line" d="M88 89 q3 -3 6 0 t6 0 t6 0 t6 0"/>',
    sleeping: '<path class="line" d="M80 69 q6 6 12 0"/><path class="line" d="M108 69 q6 6 12 0"/><path class="line" d="M96 87 h8"/>',
  };

  // the extras around BIMO; bimo.css shows only the ones of the current mood
  const EXTRAS =
    '<g class="fx sparkles"><path d="M168 40 l3 8 8 3 -8 3 -3 8 -3 -8 -8 -3 8 -3z"/><path d="M28 70 l2 5 5 2 -5 2 -2 5 -2 -5 -5 -2 5 -2z"/></g>' +
    '<g class="fx zzz"><text x="146" y="14">z</text><text x="160" y="0">z</text><text x="174" y="-14">Z</text></g>' +
    '<g class="fx steam"><path d="M84 -26 q-5 -6 0 -12 q5 -6 0 -12"/><path d="M116 -26 q5 -6 0 -12 q-5 -6 0 -12"/></g>' +
    '<text class="fx question" x="156" y="26">?</text>' +
    '<g class="fx rumble"><path d="M30 142 q-6 7 0 14 M22 138 q-9 11 0 22"/><path d="M170 142 q6 7 0 14 M178 138 q9 11 0 22"/></g>';

  const DRAWING =
    '<svg class="bimo" viewBox="0 -54 200 268" role="img" aria-label="BIMO">' +
    '<ellipse class="shadow" cx="100" cy="204" rx="46" ry="7"/>' + EXTRAS +
    '<g class="jumper"><g class="body">' +
      '<g class="legs"><rect x="70" y="168" width="18" height="28" rx="8"/><rect x="112" y="168" width="18" height="28" rx="8"/></g>' +
      '<rect class="arm arm-l" x="34" y="98" width="16" height="40" rx="8"/>' +
      '<rect class="arm arm-r" x="150" y="98" width="16" height="40" rx="8"/>' +
      '<rect class="shell" x="46" y="24" width="108" height="152" rx="26"/>' +
      '<rect class="shell-hi" x="54" y="32" width="92" height="136" rx="20"/>' +
      '<rect class="screen" x="60" y="42" width="80" height="60" rx="12"/>' +
      '<g class="cheeks"><ellipse cx="72" cy="90" rx="6" ry="3.5"/><ellipse cx="128" cy="90" rx="6" ry="3.5"/></g>' +
      '<g class="face"></g>' +
      '<path class="fx drool" d="M108 93 q3 5 0 8 q-3 -3 0 -8z"/>' +
      '<path class="dpad" d="M76 124 h10 v10 h10 v10 h-10 v10 h-10 v-10 h-10 v-10 h10z"/>' +
      '<circle class="btn-a" cx="124" cy="130" r="7"/><circle class="btn-b" cx="138" cy="146" r="7"/>' +
      '<g class="speaker"><line x1="112" y1="164" x2="120" y2="160"/><line x1="122" y1="166" x2="130" y2="162"/></g>' +
      '<path class="fx sweat" d="M150 44 q6 10 0 14 q-6 -4 0 -14z"/>' +
      '<g class="fx thermo"><line x1="104" y1="90" x2="126" y2="100"/><circle cx="129" cy="101.5" r="4"/></g>' +
      // the tarboosh: red cone, darker top, a band, and a black tassel that swings
      '<g class="hat">' +
        '<path class="fez" d="M70 30 L80 -12 Q100 -18 120 -12 L130 30 Q100 37 70 30z"/>' +
        '<path class="band" d="M72 21 Q100 28 128 21"/>' +
        '<ellipse class="fez-top" cx="100" cy="-12" rx="20" ry="5"/>' +
        '<g class="tassel"><path class="cord" d="M100 -15 Q125 -18 129 4"/><path class="tuft" d="M124 2 h10 l3 17 h-16z"/></g>' +
      '</g>' +
    '</g></g></svg>';

  function mount(el) {
    el.innerHTML = DRAWING;
    const svg = el.querySelector("svg");

    function setMood(mood) {
      if (!FACES[mood]) mood = "happy";
      svg.dataset.mood = mood;
      svg.querySelector(".face").innerHTML = FACES[mood];
      svg.setAttribute("aria-label", "BIMO is " + mood);
    }

    // a small jump: when the mood changes, or when someone pokes BIMO
    function jump() {
      svg.classList.remove("jump");
      void svg.getBoundingClientRect();   // restart the animation
      svg.classList.add("jump");
    }

    setMood("happy");
    return { setMood, jump, el: svg };
  }

  return { mount };
})();
