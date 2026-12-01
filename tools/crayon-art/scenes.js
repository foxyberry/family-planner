// Holiday scenes behind the home clock (spec A1 "Holiday scene", issue 023): 900 x 1032, full look.
// node scenes.js <deps> <outdir>  -> <outdir>/<key>.svg (key: the holiday's name as a file name, or school-break)
const path = require('path'); const fs = require('fs'); const { createRequire } = require('module');
const [depsDir, outDir] = process.argv.slice(2); const DEC = 1;
const rough = createRequire(path.join(path.resolve(depsDir), 'package.json'))('roughjs');
const gen = rough.generator(); const INK = '#2B2833'; let seed = 7; const ns = () => (seed += 13);
const P = (d, o) => gen.toPaths(gen.path(d, { seed: ns(), ...o })).map((p) => `<path d="${p.d}" fill="${p.fill && p.fill !== 'none' ? p.fill : 'none'}"${p.stroke && p.stroke !== 'none' ? ` stroke="${p.stroke}" stroke-width="${p.strokeWidth}" stroke-linecap="round" stroke-linejoin="round"` : ''}/>`).join('');
const crayon = (d, c, ang, gap = 7, op = 0.3) => P(d, { roughness: 2, bowing: 2, fill: c, fillStyle: 'solid', stroke: 'none' }).replace(/<path /g, `<path opacity="${op}" `) + P(d, { roughness: 2.2, bowing: 2, fill: c, fillStyle: 'hachure', hachureAngle: ang, hachureGap: gap, fillWeight: 2.4, stroke: 'none' });
const line = (d, w = 3.5, c = INK) => P(d, { roughness: 1.3, bowing: 1.5, stroke: c, strokeWidth: w, disableMultiStroke: true });
const circ = (cx, cy, r) => `M${cx - r} ${cy}A${r} ${r} 0 1 0 ${cx + r} ${cy}A${r} ${r} 0 1 0 ${cx - r} ${cy}Z`;
const shape = (d, c, ang, gap, op, w = 3.5) => crayon(d, c, ang, gap, op) + line(d, w);
const round = (s) => s.replace(/-?\d+\.\d+/g, (m) => { const v = (+m).toFixed(DEC); return DEC ? v.replace(/\.?0+$/, '') : v; });

// ---- beach (school holiday) ----
function beach() {
  let s = '';
  s += crayon('M0 0H900V700C700 690 300 690 0 700Z', '#BFE6F7', -30, 10, 0.35);
  s += crayon('M0 690C250 676 650 676 900 690V820H0Z', '#5FC0E8', 20, 7, 0.45) + line('M0 692C250 678 650 678 900 692', 3);
  for (const [x, y] of [[120, 745], [380, 760], [700, 740], [560, 790]]) s += line(`M${x} ${y}c10 -8 20 -8 30 0s20 8 30 0`, 3, '#2E86BE');
  s += crayon('M0 815C220 800 680 800 900 815V1032H0Z', '#F6D79A', 40, 8, 0.5) + line('M0 816C220 801 680 801 900 816', 3);
  s += shape(circ(800, 92, 54), '#FFD23F', -40, 5, 0.5);
  for (let a = 0; a < 360; a += 40) { const t = a * Math.PI / 180; s += line(`M${800 + 66 * Math.cos(t)} ${92 + 66 * Math.sin(t)}L${800 + 88 * Math.cos(t)} ${92 + 88 * Math.sin(t)}`, 4, '#F2A81D'); }
  for (const [x, y] of [[110, 120], [600, 60]]) { const d = `M${x} ${y}c0 -30 40 -40 55 -20c10 -25 55 -20 55 8c25 -2 32 30 8 38H${x}c-25 0 -25 -26 0 -26z`; s += shape(d, '#FFFFFF', 10, 6, 0.9, 3); }
  s += line('M96 990L150 770', 5);
  { const d = 'M58 800C70 720 230 700 262 760C220 748 196 760 178 776C160 758 120 760 100 786C86 776 70 786 58 800Z'; s += shape(d, '#F7A8CF', 50, 6, 0.6); s += line('M120 718C128 740 132 760 140 780M190 712C188 740 182 760 178 776', 3); }
  { const d = 'M700 990V900H726V880H746V900H770V860H796V840H816V860H840V900H864V880H884V990Z'; s += shape(d, '#F2B661', -35, 6, 0.6); s += line('M806 840V806', 3) + shape('M806 806L834 816L806 826Z', '#E5484D', 0, 4, 0.8, 2.5); s += line('M780 990V950C780 932 806 932 806 950V990', 3); }
  s += crayon(circ(560, 980, 26), '#FFFFFF', 0, 6, 0.9) + line('M534 980C548 960 572 960 586 980', 8, '#E5484D') + line(circ(560, 980, 26), 3.5);
  s += line('M300 990c6 -18 26 -18 32 0z', 3) + line('M640 1010c5 -14 20 -14 25 0z', 3);
  return s;
}

function flake(x, y, r) { let s = ''; for (let a = 0; a < 180; a += 60) { const t = a * Math.PI / 180; s += line(`M${x - r * Math.cos(t)} ${y - r * Math.sin(t)}L${x + r * Math.cos(t)} ${y + r * Math.sin(t)}`, 3, '#7FB3D5'); } return s; }
// ---- Christmas: snowy hill, a crayon fir tree, presents, a garland of bulbs ----
function tree(x, y, k) { // x,y = trunk bottom centre
  let s = '';
  const tr = `M${x - 12 * k} ${y}V${y - 34 * k}H${x + 12 * k}V${y}Z`; s += shape(tr, '#A0673A', 90, 5, 0.6, 3);
  const tiers = [[0, 120], [70, 96], [130, 70]];
  for (const [dy, w] of tiers) { const b = y - 30 * k - dy * k; const d = `M${x - w * k} ${b}L${x} ${b - 110 * k}L${x + w * k} ${b}C${x + w * k * 0.4} ${b + 10 * k} ${x - w * k * 0.4} ${b + 10 * k} ${x - w * k} ${b}Z`; s += shape(d, '#3FA66A', 60, 6, 0.55); }
  const top = y - 30 * k - 130 * k - 110 * k;
  const star = []; for (let i = 0; i < 10; i++) { const r = (i % 2 ? 11 : 26) * k, t = (-90 + i * 36) * Math.PI / 180; star.push(`${x + r * Math.cos(t)} ${top + r * Math.sin(t)}`); }
  s += shape(`M${star.join('L')}Z`, '#FFD23F', -40, 4, 0.7, 3);
  for (const [dx, dy, c] of [[-60, -60, '#E5484D'], [40, -80, '#2F6FD0'], [-20, -150, '#FFD23F'], [36, -190, '#E5484D'], [-30, -230, '#2F6FD0'], [10, -110, '#F7A8CF']]) s += shape(circ(x + dx * k, y - 30 * k + dy * k, 9 * k), c, 0, 4, 0.8, 2.5);
  return s;
}
function present(x, y, w, h, c, rib) {
  let s = shape(`M${x} ${y}H${x + w}V${y - h}H${x}Z`, c, -30, 6, 0.55);
  s += line(`M${x + w / 2} ${y}V${y - h}M${x} ${y - h / 2}H${x + w}`, 6, rib);
  s += line(`M${x + w / 2} ${y - h}c-20 -24 -34 -4 0 0c20 -24 34 -4 0 0`, 3.5, rib);
  return s;
}
function garland(x0, x1, y, n) {
  let s = ''; const seg = (x1 - x0) / n; const cols = ['#E5484D', '#FFD23F', '#3FA66A', '#2F6FD0'];
  for (let i = 0; i < n; i++) { const a = x0 + i * seg; s += line(`M${a} ${y}Q${a + seg / 2} ${y + 34} ${a + seg} ${y}`, 3); }
  for (let i = 0; i < n; i++) { const cx = x0 + (i + 0.5) * seg, cy = y + 17 + 4; s += shape(`M${cx - 8} ${cy}C${cx - 10} ${cy + 22} ${cx + 10} ${cy + 22} ${cx + 8} ${cy}Z`, cols[i % 4], 0, 3, 0.85, 2.5); }
  return s;
}
function christmas() {
  let s = '';
  s += crayon('M0 0H900V760C700 740 300 740 0 760Z', '#D7ECF5', -30, 10, 0.4);
  s += crayon('M0 750C200 700 420 720 560 760C700 730 820 720 900 740V1032H0Z', '#FFFFFF', 35, 9, 0.9);
  s += crayon('M0 750C200 700 420 720 560 760C700 730 820 720 900 740V1032H0Z', '#BFE0F2', 35, 14, 0.15);
  s += line('M0 750C200 700 420 720 560 760C700 730 820 720 900 740', 3);
  for (const [x, y] of [[870, 240], [16, 350], [880, 430], [300, 90], [600, 96], [20, 600]]) s += flake(x, y, 11);
  s += garland(220, 900, 18, 8);
  s += tree(64, 1012, 0.66);
  s += present(700, 1004, 84, 66, '#E5484D', '#3FA66A') + present(796, 1004, 66, 50, '#2F6FD0', '#FFD23F') + present(734, 938, 54, 40, '#FFD23F', '#E5484D');
  s += line('M560 1010c-8 -50 30 -60 34 -40', 7, '#E5484D') + line('M560 1010c-8 -50 30 -60 34 -40', 2.5) ; // candy cane
  return s;
}

// ---- New Year's Day: daytime crayon fireworks, balloons, confetti ----
function burst(cx, cy, r, c) { let s = ''; for (let a = 0; a < 360; a += 30) { const t = a * Math.PI / 180; s += line(`M${cx + r * 0.3 * Math.cos(t)} ${cy + r * 0.3 * Math.sin(t)}L${cx + r * Math.cos(t)} ${cy + r * Math.sin(t)}`, 4, c); s += line(circ(cx + r * 1.12 * Math.cos(t), cy + r * 1.12 * Math.sin(t), 2), 3, c); } return s; }
function balloon(x, y, c, k = 1) { const d = `M${x} ${y}C${x - 34 * k} ${y - 4 * k} ${x - 38 * k} ${y - 70 * k} ${x} ${y - 74 * k}C${x + 38 * k} ${y - 70 * k} ${x + 34 * k} ${y - 4 * k} ${x} ${y}Z`; return shape(d, c, -40, 5, 0.6, 3) + line(`M${x} ${y}c-10 30 12 50 -4 ${90 * k}`, 2.5); }
function confetti(pts) { const cols = ['#E5484D', '#FFD23F', '#3FA66A', '#2F6FD0', '#F7A8CF']; return pts.map(([x, y], i) => line(`M${x} ${y}l${10 + (i % 3) * 3} ${i % 2 ? -6 : 6}`, 5, cols[i % 5])).join(''); }
function newyear() {
  let s = '';
  s += crayon('M0 0H900V800C700 790 300 790 0 800Z', '#CFE9F6', -30, 10, 0.35);
  s += crayon('M0 790C250 776 650 776 900 790V1032H0Z', '#9BD58A', 30, 8, 0.5) + line('M0 791C250 777 650 777 900 791', 3);
  s += burst(250, 50, 38, '#E5484D') + burst(652, 48, 38, '#2F6FD0') + burst(806, 176, 32, '#F2A81D');
  s += balloon(50, 930, '#E5484D', 0.8) + balloon(110, 900, '#FFD23F', 0.8) + balloon(96, 980, '#2F6FD0', 0.65);
  s += confetti([[330, 30], [560, 40], [880, 300], [14, 470], [200, 990], [620, 1000], [400, 1014], [700, 870], [880, 690]]);
  { const d = 'M760 1000L800 900L840 1000Z'; s += shape(d, '#F7A8CF', 40, 6, 0.6); s += line('M770 975H830M780 950H820', 4, '#FFD23F'); s += shape(circ(800, 896, 8), '#FFD23F', 0, 3, 0.9, 2.5); }
  return s;
}

// Key = the holiday's name in sg-public-holidays.json as a file name (Domain `HolidayScene.fileName`),
// or school-break. Each scene starts from the same seed, so one scene's change never moves another.
fs.mkdirSync(outDir, { recursive: true });
for (const [key, fn] of [['school-break', beach], ['christmas-day', christmas], ['new-years-day', newyear]]) {
  seed = 7; const body = fn();
  fs.writeFileSync(path.join(outDir, `${key}.svg`), round(`<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 900 1032" width="900" height="1032">${body}</svg>\n`));
}
console.log('ok');
