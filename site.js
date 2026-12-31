"use strict";
const $ = (s, r = document) => r.querySelector(s), $$ = (s, r = document) => [...r.querySelectorAll(s)];
const un = (L, b) => L.forEach(x => x.setAttribute("aria-pressed", x === b));

{ // chapitres et musiques
  const B = $$(".chapitres button"), M = $("#musique"), son = new Audio(); let ici = 0; son.preload = "none"; son.loop = true; son.volume = .7;
  const charge = i => { const m = $("img", $("#lieu-" + i)); if (m && m.dataset.src) { m.src = m.dataset.src; delete m.dataset.src; } };
  const joue = on => { M.setAttribute("aria-pressed", on); $("span", M).textContent = on ? "Couper la musique" : "Écouter la musique du lieu"; if (!on) return son.pause(); son.src = "sons/" + (ici + 1) + ".mp3"; son.play().catch(() => joue(false)); };
  B.forEach((b, i) => b.addEventListener("click", () => { charge(i); charge((i + 1) % B.length); $("#lieu-" + ici).hidden = true; ici = i; $("#lieu-" + i).hidden = false; un(B, b);
    const o = $(".chapitres"); o.scrollTo({ left: b.parentNode.offsetLeft - o.clientWidth / 2 + 75, behavior: "smooth" }); if (M.getAttribute("aria-pressed") === "true") joue(true); }));
  M.addEventListener("click", () => joue(M.getAttribute("aria-pressed") !== "true"));
  { const v = $("#video video"); if (v) v.addEventListener("play", () => joue(false)); }
}

{ // lumignons
  const L = JSON.parse($("#lu").textContent), B = $$(".lumis button"), F = $("#fiche");
  B.forEach((b, i) => b.addEventListener("click", () => { const l = L[i]; un(B, b); F.className = "fiche " + l[5]; $("#f-img").style.backgroundPosition = $("i", b).style.backgroundPosition;
    $("#f-nom").textContent = l[0]; $("#f-fam").textContent = "Famille " + l[1] + "\u00a0: " + l[2]; $("#f-desc").textContent = l[4]; $("#f-don").textContent = l[3];
    const r = F.getBoundingClientRect(); if (r.top < 0 || r.bottom > innerHeight) F.scrollIntoView({ block: "center" }); }));
}

{ // la caisse et les mots
  const T = $("#toile"), x = T.getContext("2d"), im = new Image(); im.src = "img/caisse.webp";
  const calme = matchMedia("(prefers-reduced-motion:reduce)").matches;
  let W = 0, H = 0, k = 1, mot = "", t = 0, tient = null, G = [], grain = [], cal = document.createElement("canvas"), y = cal.getContext("2d"), secoue = 0, vu = false, avant = 0;
  const caisse = (px, py) => ({ x: px, y: py, vx: 0, vy: 0, a: 0, e: 0, colle: null, or: 0 });
  const sol = () => H * .86, S = () => Math.min(W, H) * .25;
  const remet = () => { G = [caisse(W * .5, sol() - S() / 2)]; };
  const taille = () => { const r = T.getBoundingClientRect(), w0 = W, h0 = H; k = Math.min(2, devicePixelRatio || 1); W = r.width; H = r.height; T.width = W * k; T.height = H * k; if (!w0) remet(); else G.forEach(c => { c.x *= W / w0; c.y *= H / h0; }); if (!vu) dessine(); };
  const jet = (c, n, coul, v) => { for (let i = 0; i < n; i++) grain.push({ x: c.x + (Math.random() - .5) * S(), y: c.y + (Math.random() - .5) * S(), vx: (Math.random() - .5) * v, vy: -Math.random() * v, t: 1, c: coul }); };
  const pose = m => { mot = m; G.forEach(c => { c.colle = null; c.or = 0; }); G.length = 1; const c = G[0]; c.a = 0;
    if (m === "lourd") { c.y = Math.min(c.y, H * .3); c.vy = 200; }
    if (m === "rebond") c.vy = -H * 1.6;
    if (m === "collant") { c.vx = W * 1.5; c.vy = -H * 1.3; }
    if (m === "froid") { c.vx = W * .9; jet(c, 24, "#ffffff", 200); }
    if (m === "brulant") jet(c, 20, "#ffb03a", 260);
    if (m === "lie" || m === "encore") { const g = c.x < W / 2 ? 1 : -1, lie = m === "lie", d = caisse(lie ? c.x + g * S() * 2 : W * (g > 0 ? .78 : .22), lie ? H * .3 : sol() - S() / 2); d.or = lie ? 0 : 1; G.push(d); if (lie) c.vy = -H * .55; } };
  const avance = dt => { t += dt; const s = S(), g = H * 3.2; secoue = Math.max(0, secoue - dt * 2.2);
    for (const c of G) { c.or = Math.max(0, c.or - dt * .8); c.e *= Math.exp(-9 * dt);
      if (tient && tient.c === c) { const vx = (tient.x - c.x) / Math.max(dt, .008), vy = (tient.y - c.y) / Math.max(dt, .008); c.vx += (vx - c.vx) * .35; c.vy += (vy - c.vy) * .35; c.x = tient.x; c.y = tient.y; c.colle = null; }
      else if (c.colle) { c.vx = c.vy = 0; c.y += dt * 2.5; }
      else { c.vy += g * (mot === "leger" ? 0 : mot === "lourd" ? 2.2 : 1) * dt;
        if (mot === "leger") { c.vy += ((H * .42 + Math.sin(t * 1.7) * H * .03 - c.y) * 5 - c.vy * 2.4) * dt; c.vx *= Math.exp(-1.2 * dt); c.a = Math.sin(t * 1.1) * .1; }
        c.x += c.vx * dt; c.y += c.vy * dt; }
      const bas = sol() - s / 2, l = s / 2;
      if (c.y > bas) { const v = c.vy; c.y = bas; if (v > 60) { c.e = Math.min(.35, v / (H * 7)); if (mot === "lourd" && v > H) { secoue = 1; jet(c, 16, "#c99a63", 240); } }
        c.vy = mot === "rebond" ? -Math.max(H * 1.35, v * .82) : v > H * .5 && mot !== "lourd" ? -v * .25 : 0; c.vx *= mot === "froid" ? 1 : Math.exp(-9 * dt); }
      let mur = false; if (c.x < l) { c.x = l; mur = true; c.vx = Math.abs(c.vx) * (mot === "froid" ? .96 : .5); } if (c.x > W - l) { c.x = W - l; mur = true; c.vx = -Math.abs(c.vx) * (mot === "froid" ? .96 : .5); }
      if (c.y < l) { c.y = l; mur = true; c.vy = Math.abs(c.vy) * .4; }
      if (mur && mot === "collant" && !(tient && tient.c === c)) { c.colle = 1; jet(c, 10, "#b9e34a", 120); }
      if (mot !== "leger") c.a *= Math.exp(-10 * dt);
      if (mot === "brulant" && Math.random() < dt * 34) grain.push({ x: c.x + (Math.random() - .5) * s, y: c.y - s * .3, vx: (Math.random() - .5) * 40, vy: -60 - Math.random() * 110, t: 1, c: Math.random() < .5 ? "#ff6a2a" : "#ffd04a" }); }
    if (G.length > 1) { const [a, b] = G; let dx = b.x - a.x, dy = b.y - a.y; const d = Math.hypot(dx, dy) || 1;
      if (mot === "lie") { const f = (d - s * 2.3) * 16; dx /= d; dy /= d; if (d > s * 2.3) { if (!tient || tient.c !== a) { a.vx += dx * f * dt; a.vy += dy * f * dt; } if (!tient || tient.c !== b) { b.vx -= dx * f * dt; b.vy -= dy * f * dt; } } }
      const ox = s - Math.abs(dx = b.x - a.x), oy = s * .92 - Math.abs(dy = b.y - a.y); // elles ne se traversent pas
      if (ox > 0 && oy > 0) { if (ox < oy) { const q = Math.sign(dx || 1) * ox / 2; a.x -= q; b.x += q; } else { const h = dy > 0 ? a : b, q = dy > 0 ? b : a; if (tient && tient.c === h) q.y += oy; else { h.y -= oy; h.vy = Math.min(h.vy, 0); h.vx *= .9; } } } }
    for (const p of grain) { p.t -= dt * 1.3; p.x += p.vx * dt; p.y += p.vy * dt; } grain = grain.filter(p => p.t > 0); };
  const dessine = () => { x.setTransform(k, 0, 0, k, 0, 0); x.clearRect(0, 0, W, H); const s = S(), gy = sol(); if (secoue && !calme) x.translate(0, Math.sin(t * 70) * secoue * 7);
    for (const c of G) { const h = Math.max(0, 1 - (gy - c.y - s / 2) / H); x.fillStyle = "rgba(23,18,63," + .38 * h + ")"; x.beginPath(); x.ellipse(c.x, gy, s * .62 * (.6 + .4 * h), s * .11, 0, 0, 7); x.fill(); }
    if (mot === "lie" && G.length > 1) { const [a, b] = G; for (const [c, l] of [["#17123f", 9], ["#ffd23a", 5]]) { x.strokeStyle = c; x.lineWidth = l; x.lineCap = "round"; x.beginPath(); x.moveTo(a.x, a.y); x.quadraticCurveTo((a.x + b.x) / 2, (a.y + b.y) / 2 + 26, b.x, b.y); x.stroke(); } }
    for (const c of G) { x.save(); x.translate(c.x, c.y + c.e * s / 2); x.rotate(c.a); x.scale(1 + c.e * .7, 1 - c.e); const d = s * 1.06, q = d * .908;
      if (mot === "encore" && c.or > 0) { x.globalAlpha = 1 - c.or; }
      const v = { leger: "rgba(127,240,255,.35)", brulant: "rgba(255,90,42," + (.38 + .12 * Math.sin(t * 9)) + ")", froid: "rgba(196,226,255,.55)", collant: "rgba(185,227,74,.45)", lourd: "rgba(43,20,70,.34)", rebond: "rgba(255,122,192,.35)" }[mot];
      if (im.complete && im.naturalWidth) { if (v) { cal.width = im.naturalWidth; cal.height = im.naturalHeight; y.drawImage(im, 0, 0); y.globalCompositeOperation = "source-atop"; y.fillStyle = v; y.fillRect(0, 0, cal.width, cal.height); } x.drawImage(v ? cal : im, -d / 2, -q / 2 - s * .02, d, q); }
      if (mot === "froid") { x.strokeStyle = "#fff"; x.lineWidth = 4; x.fillStyle = "rgba(214,238,255,.35)"; x.beginPath(); x.roundRect(-d * .56, -q * .57, d * 1.12, q * 1.1, s * .1); x.fill(); x.stroke(); x.beginPath(); x.moveTo(-d * .42, -q * .3); x.lineTo(-d * .2, -q * .44); x.moveTo(-d * .42, -q * .08); x.lineTo(-d * .1, -q * .28); x.stroke(); }
      x.globalAlpha = 1; if (mot === "encore") { x.strokeStyle = "#ffd23a"; x.lineWidth = 5; x.setLineDash([12, 9]); x.strokeRect(-d / 2 - 5, -q / 2 - s * .02 - 5, d + 10, q + 10); }
      x.restore(); }
    for (const p of grain) { x.globalAlpha = Math.max(0, p.t); x.fillStyle = p.c; x.beginPath(); x.arc(p.x, p.y, 3 + 4 * p.t, 0, 7); x.fill(); } x.globalAlpha = 1; };
  const boucle = n => { if (!vu) return; const dt = Math.min(.033, (n - avant) / 1000 || .016); avant = n; avance(dt / 2); avance(dt / 2); dessine(); requestAnimationFrame(boucle); };
  const B = $$(".mots button"); B.forEach(b => b.addEventListener("click", () => { un(B, b); $("#effet").textContent = b.dataset.d; pose(b.dataset.e); }));
  const ou = e => { const r = T.getBoundingClientRect(); return [e.clientX - r.left, e.clientY - r.top]; };
  T.addEventListener("pointerdown", e => { const [a, b] = ou(e), c = G.find(c => Math.abs(c.x - a) < S() * .7 && Math.abs(c.y - b) < S() * .7); if (!c) return; tient = { c, x: c.x, y: c.y, ox: c.x - a, oy: c.y - b }; T.setPointerCapture(e.pointerId); T.style.cursor = "grabbing"; });
  T.addEventListener("pointermove", e => { if (!tient) return; const [a, b] = ou(e); tient.x = a + tient.ox; tient.y = Math.min(b + tient.oy, sol() - S() / 2); });
  T.addEventListener("touchstart", e => { const r = T.getBoundingClientRect(), p = e.touches[0], a = p.clientX - r.left, b = p.clientY - r.top; if (G.some(c => Math.abs(c.x - a) < S() * .7 && Math.abs(c.y - b) < S() * .7)) e.preventDefault(); }, { passive: false });
  const lache = () => { if (tient) { const m = W * 3; tient.c.vx = Math.max(-m, Math.min(m, tient.c.vx)); tient.c.vy = Math.max(-m, Math.min(m, tient.c.vy)); } tient = null; T.style.cursor = ""; }; T.addEventListener("pointerup", lache); T.addEventListener("pointercancel", lache);
  im.onload = () => { if (!vu) dessine(); }; const RO = new ResizeObserver(taille); RO.observe(T);
  const IO = new IntersectionObserver(e => { const v = e[e.length - 1].isIntersecting; if (v && !vu) { vu = true; avant = performance.now(); requestAnimationFrame(boucle); } else if (!v) vu = false; }); IO.observe(T);
}

{ // telechargements : version, poids, et le bon fichier d'abord
  if (/OculusBrowser|Quest/i.test(navigator.userAgent)) { $('[data-pour="quest"]').classList.add("toi"); }
  fetch("https://api.github.com/repos/janintibo-art/aurelune-royaume-des-essences/releases/latest").then(r => r.ok ? r.json() : null).then(v => { if (!v) return;
    const d = new Date(v.published_at).toLocaleDateString("fr-FR", { day: "numeric", month: "long", year: "numeric" }); $("#etat").textContent = "Version " + v.tag_name.replace(/^v/, "") + ", du " + d + ".";
    for (const a of v.assets) { const p = $('[data-taille="' + CSS.escape(a.name) + '"]'); if (p) p.textContent = "Fichier " + a.name.slice(a.name.lastIndexOf(".")) + ", " + Math.round(a.size / 1e6) + " Mo"; } }).catch(() => {});
}
