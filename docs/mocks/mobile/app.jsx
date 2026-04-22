// Thrēd — mobile mockups (6 screens in a design canvas)

const INK = '#0E1020';
const INDIGO = '#2B2D7A';
const CORAL = '#D85A30';
const PAPER = '#F4F1EA';
const PAPER2 = '#EAE6DC';
const MUTE = 'rgba(14,16,32,.58)';
const RULE = 'rgba(14,16,32,.14)';

const fontStack = "'Inter','SF Pro Text',-apple-system,system-ui,sans-serif";
const serif = "'Fraunces',Georgia,serif";
const mono = "'JetBrains Mono',ui-monospace,monospace";

// ─── Small primitives ───────────────────────────────────────
const Eyebrow = ({ children, style }) => (
  <div style={{ fontFamily: mono, fontSize: 10, letterSpacing: '.14em', textTransform: 'uppercase', color: MUTE, fontWeight: 500, ...style }}>{children}</div>
);

const Logo = ({ color = INK, size = 18 }) => (
  <span style={{ fontFamily: serif, fontWeight: 500, fontSize: size, color, display: 'inline-flex', alignItems: 'center' }}>
    Thr<span style={{ display:'inline-block', width: 14, height: 1.5, background: color, margin: '0 3px', verticalAlign: 4 }} /> ēd
  </span>
);

// ═══════════════════════════════════════════════════════════
// SCREEN 01 — Onboarding intro
// ═══════════════════════════════════════════════════════════
function ScreenOnboarding() {
  return (
    <div style={{ width: '100%', height: '100%', background: INK, color: '#EFECE3', padding: '96px 28px 36px', boxSizing: 'border-box', display: 'flex', flexDirection: 'column', fontFamily: fontStack }}>
      <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center' }}>
        <Logo color="#EFECE3" size={16} />
        <span style={{ fontFamily: mono, fontSize: 10, letterSpacing: '.14em', opacity: .5 }}>01 / 05</span>
      </div>

      <div style={{ marginTop: 56 }}>
        <div style={{ fontFamily: mono, fontSize: 10, letterSpacing: '.14em', color: CORAL, marginBottom: 18 }}>WELCOME</div>
        <h1 style={{ fontFamily: serif, fontWeight: 400, fontSize: 40, lineHeight: 1.05, letterSpacing: '-0.02em', margin: 0 }}>
          Thrēd learns<br/>the pattern of<br/>your symptoms.
        </h1>
        <p style={{ marginTop: 24, fontSize: 15.5, lineHeight: 1.55, opacity: .7, maxWidth: 300 }}>
          Three 15-second check-ins a day for two weeks. Your first personal network appears on day 14 — the loops and bridges that hold your anxiety or depression in place.
        </p>
      </div>

      <div style={{ marginTop: 40, borderTop: '1px solid rgba(255,255,255,.15)', paddingTop: 24, display: 'flex', flexDirection: 'column', gap: 16 }}>
        {[
          ['01', 'Everything stays on your phone.'],
          ['02', 'No account. No email. No analytics.'],
          ['03', 'Open source. AGPLv3.'],
        ].map(([n, t]) => (
          <div key={n} style={{ display: 'flex', gap: 14, fontSize: 14 }}>
            <span style={{ fontFamily: mono, opacity: .45, fontSize: 11, paddingTop: 2 }}>{n}</span>
            <span>{t}</span>
          </div>
        ))}
      </div>

      <div style={{ marginTop: 'auto', display: 'flex', flexDirection: 'column', gap: 12 }}>
        <button style={{ height: 52, borderRadius: 3, background: CORAL, border: 'none', color: '#fff', fontFamily: fontStack, fontSize: 15, fontWeight: 600, letterSpacing: '.01em' }}>Begin — 3 minutes</button>
        <button style={{ height: 44, border: '1px solid rgba(255,255,255,.22)', background: 'transparent', color: '#EFECE3', fontFamily: fontStack, fontSize: 14, borderRadius: 3 }}>I already have an account</button>
      </div>
    </div>
  );
}

// ═══════════════════════════════════════════════════════════
// SCREEN 02 — Daily check-in (sliders)
// ═══════════════════════════════════════════════════════════
function Slider({ label, value, lowLabel, highLabel, color = INK }) {
  const pct = value * 10;
  return (
    <div style={{ marginBottom: 26 }}>
      <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'baseline', marginBottom: 12 }}>
        <span style={{ fontSize: 17, fontWeight: 500, letterSpacing: '-0.01em' }}>{label}</span>
        <span style={{ fontFamily: serif, fontSize: 28, fontWeight: 400, color }}>{value}<span style={{ fontSize: 14, color: MUTE, marginLeft: 2 }}>/10</span></span>
      </div>
      <div style={{ position: 'relative', height: 4, background: RULE, borderRadius: 2 }}>
        <div style={{ position: 'absolute', left: 0, top: 0, height: '100%', width: pct + '%', background: color, borderRadius: 2 }} />
        <div style={{ position: 'absolute', left: `calc(${pct}% - 10px)`, top: -8, width: 20, height: 20, borderRadius: '50%', background: '#fff', border: `2px solid ${color}`, boxShadow: '0 2px 6px rgba(0,0,0,.08)' }} />
      </div>
      <div style={{ display: 'flex', justifyContent: 'space-between', marginTop: 10, fontSize: 11, color: MUTE, fontFamily: mono, letterSpacing: '.06em', textTransform: 'uppercase' }}>
        <span>{lowLabel}</span><span>{highLabel}</span>
      </div>
    </div>
  );
}

function ScreenCheckIn() {
  return (
    <div style={{ width: '100%', height: '100%', background: PAPER, color: INK, padding: '62px 24px 36px', boxSizing: 'border-box', display: 'flex', flexDirection: 'column', fontFamily: fontStack }}>
      <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center' }}>
        <span style={{ fontSize: 13, fontWeight: 500, color: MUTE, letterSpacing: '-0.005em' }}>Tue · April 21 · morning</span>
        <span style={{ fontFamily: mono, fontSize: 11, color: MUTE }}>DAY 9 / 14</span>
      </div>

      <div style={{ marginTop: 28 }}>
        <Eyebrow style={{ color: CORAL }}>CHECK-IN · 00:15</Eyebrow>
        <h2 style={{ fontFamily: serif, fontWeight: 400, fontSize: 32, lineHeight: 1.1, letterSpacing: '-0.02em', margin: '10px 0 4px' }}>How is it, right now?</h2>
        <p style={{ fontSize: 13, color: MUTE, margin: 0 }}>Three items picked for today by pattern. Slide to answer.</p>
      </div>

      <div style={{ marginTop: 36, borderTop: `1px solid ${RULE}`, paddingTop: 24 }}>
        <Slider label="Mood" value={4} lowLabel="low" highLabel="good" color={INK} />
        <Slider label="Rumination" value={7} lowLabel="quiet" highLabel="looping" color={CORAL} />
        <Slider label="Sleep last night" value={5} lowLabel="barely" highLabel="rested" color={INK} />
      </div>

      <div style={{ marginTop: 'auto' }}>
        <div style={{ display: 'flex', gap: 8, marginBottom: 16, flexWrap: 'wrap' }}>
          {['work', 'family', 'sleep', 'health', 'nothing'].map((t, i) => (
            <span key={t} style={{
              padding: '6px 11px',
              borderRadius: 2,
              fontSize: 12,
              fontFamily: mono,
              letterSpacing: '.03em',
              background: i === 0 ? 'rgba(216,90,48,.14)' : 'rgba(14,16,32,.05)',
              color: i === 0 ? CORAL : MUTE,
              border: i === 0 ? `1px solid rgba(216,90,48,.35)` : '1px solid transparent',
            }}>{t}</span>
          ))}
        </div>
        <button style={{ height: 52, width: '100%', borderRadius: 3, background: INK, color: '#fff', border: 'none', fontFamily: fontStack, fontSize: 15, fontWeight: 600 }}>Save check-in</button>
        <div style={{ textAlign: 'center', marginTop: 14, fontSize: 12, color: MUTE }}>Tap <span style={{ color: INK, fontWeight: 500 }}>+ journal</span> to add a note</div>
      </div>
    </div>
  );
}

// ═══════════════════════════════════════════════════════════
// SCREEN 03 — Network reveal (the hero moment)
// ═══════════════════════════════════════════════════════════
function ScreenNetwork() {
  const nodes = [
    { id: 'mood', x: 180, y: 260, r: 26, central: true },
    { id: 'sleep', x: 70, y: 140, r: 17 },
    { id: 'rumin.', x: 290, y: 130, r: 17 },
    { id: 'worry', x: 290, y: 380, r: 16 },
    { id: 'energy', x: 70, y: 380, r: 15 },
    { id: 'social', x: 200, y: 70, r: 14 },
  ];
  const edges = [
    ['mood','sleep', 3.2, false],
    ['mood','rumin.', 2.6, false],
    ['mood','worry', 2.8, false],
    ['mood','energy', 2, false],
    ['mood','social', 1.4, true],
    ['sleep','social', 1, false],
    ['rumin.','worry', 1, true],
  ];
  const pos = Object.fromEntries(nodes.map(n => [n.id, n]));

  return (
    <div style={{ width: '100%', height: '100%', background: PAPER, color: INK, padding: '56px 0 30px', boxSizing: 'border-box', display: 'flex', flexDirection: 'column', fontFamily: fontStack }}>
      <div style={{ padding: '0 24px', display: 'flex', justifyContent: 'space-between', alignItems: 'center' }}>
        <Logo size={16} />
        <div style={{ display: 'flex', gap: 16, fontFamily: mono, fontSize: 11, color: MUTE }}>
          <span>APR 7 – 21</span>
          <span>14d</span>
        </div>
      </div>

      <div style={{ padding: '0 24px', marginTop: 20 }}>
        <Eyebrow style={{ color: CORAL }}>YOUR NETWORK · FIRST REVEAL</Eyebrow>
        <h2 style={{ fontFamily: serif, fontWeight: 400, fontSize: 28, lineHeight: 1.1, letterSpacing: '-0.02em', margin: '8px 0 0' }}>
          <span style={{ fontStyle: 'italic', opacity: .55 }}>Mood</span> is your hub.
        </h2>
      </div>

      <div style={{ flex: 1, position: 'relative', margin: '10px 0' }}>
        <svg viewBox="0 0 360 480" width="100%" height="100%" style={{ display: 'block' }}>
          {edges.map(([a, b, w, dash], i) => {
            const A = pos[a], B = pos[b];
            return <line key={i} x1={A.x} y1={A.y} x2={B.x} y2={B.y} stroke={INK} strokeWidth={w} opacity={.45 + w * 0.08} strokeLinecap="round" strokeDasharray={dash ? '5 5' : undefined} />;
          })}
          {nodes.map(n => (
            <g key={n.id}>
              {n.central ? (
                <circle cx={n.x} cy={n.y} r={n.r} fill={CORAL} />
              ) : (
                <circle cx={n.x} cy={n.y} r={n.r} fill={PAPER} stroke={INK} strokeWidth="1.8" />
              )}
              <text x={n.x} y={n.y + 4} textAnchor="middle" fontFamily={fontStack} fontSize={n.central ? 12 : 11} fontWeight="600" fill={n.central ? '#fff' : INK}>
                {n.id}
              </text>
            </g>
          ))}
        </svg>
      </div>

      <div style={{ padding: '0 24px' }}>
        <div style={{ background: '#fff', border: `1px solid ${RULE}`, padding: 18, borderRadius: 2 }}>
          <div style={{ display: 'flex', alignItems: 'center', gap: 8, marginBottom: 10 }}>
            <div style={{ width: 6, height: 6, borderRadius: '50%', background: CORAL }} />
            <span style={{ fontFamily: mono, fontSize: 10, letterSpacing: '.12em', textTransform: 'uppercase', color: MUTE }}>Interpretation · generated on device</span>
          </div>
          <p style={{ margin: 0, fontFamily: serif, fontSize: 16, lineHeight: 1.5, letterSpacing: '-0.005em' }}>
            Your mood is the central node. It's most strongly tied to your sleep and your rumination. Four times this month, a night under 6 hours preceded a next-day mood drop.
          </p>
        </div>
        <div style={{ display: 'flex', gap: 10, marginTop: 14 }}>
          <button style={{ flex: 1, height: 46, borderRadius: 3, background: INK, color: '#fff', border: 'none', fontFamily: fontStack, fontSize: 13.5, fontWeight: 600 }}>Share with clinician</button>
          <button style={{ width: 46, height: 46, borderRadius: 3, border: `1px solid ${RULE}`, background: '#fff' }}>
            <svg width="18" height="18" viewBox="0 0 18 18" fill="none"><path d="M3 9h12M3 4h12M3 14h8" stroke={INK} strokeWidth="1.5" strokeLinecap="round"/></svg>
          </button>
        </div>
      </div>
    </div>
  );
}

// ═══════════════════════════════════════════════════════════
// SCREEN 04 — Trends / history
// ═══════════════════════════════════════════════════════════
function ScreenTrends() {
  const moodPts = [6,5,6,4,5,3,4,5,6,7,6,7,8,7];
  const rumPts  = [3,4,3,6,5,7,6,5,4,3,4,3,2,3];

  const w = 320, h = 120, pad = 4;
  const toPts = (arr, scale) => arr.map((v, i) => `${pad + (i/(arr.length-1))*(w-pad*2)},${h - pad - (v/10)*(h-pad*2)}`).join(' ');

  return (
    <div style={{ width: '100%', height: '100%', background: PAPER, color: INK, padding: '56px 24px 30px', boxSizing: 'border-box', display: 'flex', flexDirection: 'column', fontFamily: fontStack, overflow: 'auto' }}>
      <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center' }}>
        <span style={{ fontSize: 13, color: MUTE }}>History</span>
        <div style={{ display: 'flex', gap: 4, background: '#fff', borderRadius: 3, border: `1px solid ${RULE}`, padding: 3 }}>
          {['14d', '30d', '3m'].map((x, i) => (
            <span key={x} style={{ padding: '5px 11px', fontSize: 11, fontFamily: mono, letterSpacing: '.06em', borderRadius: 2, background: i === 0 ? INK : 'transparent', color: i === 0 ? '#fff' : MUTE }}>{x}</span>
          ))}
        </div>
      </div>

      <h2 style={{ fontFamily: serif, fontWeight: 400, fontSize: 30, lineHeight: 1.05, letterSpacing: '-0.02em', margin: '20px 0 4px' }}>
        Your fourteen days.
      </h2>
      <p style={{ fontSize: 13, color: MUTE, margin: 0 }}>12/14 check-ins · streak 9 · one night flagged</p>

      <div style={{ marginTop: 28, background: '#fff', border: `1px solid ${RULE}`, padding: 18 }}>
        <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'baseline', marginBottom: 6 }}>
          <span style={{ fontSize: 14, fontWeight: 500 }}>Mood</span>
          <span style={{ fontFamily: serif, fontSize: 24 }}>6.1<span style={{ fontSize: 11, color: MUTE, marginLeft: 3 }}>avg</span></span>
        </div>
        <svg viewBox={`0 0 ${w} ${h}`} width="100%" height={h}>
          <line x1={pad} x2={w-pad} y1={h/2} y2={h/2} stroke={RULE} strokeDasharray="2 3"/>
          <polyline fill="none" stroke={INK} strokeWidth="2" points={toPts(moodPts)} />
          {moodPts.map((v, i) => <circle key={i} cx={pad + (i/(moodPts.length-1))*(w-pad*2)} cy={h - pad - (v/10)*(h-pad*2)} r="2.5" fill={INK}/>)}
        </svg>
      </div>

      <div style={{ marginTop: 14, background: '#fff', border: `1px solid ${RULE}`, padding: 18 }}>
        <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'baseline', marginBottom: 6 }}>
          <span style={{ fontSize: 14, fontWeight: 500, color: CORAL }}>Rumination</span>
          <span style={{ fontFamily: serif, fontSize: 24, color: CORAL }}>4.3<span style={{ fontSize: 11, color: MUTE, marginLeft: 3 }}>avg</span></span>
        </div>
        <svg viewBox={`0 0 ${w} ${h}`} width="100%" height={h}>
          <line x1={pad} x2={w-pad} y1={h/2} y2={h/2} stroke={RULE} strokeDasharray="2 3"/>
          <polyline fill="none" stroke={CORAL} strokeWidth="2" points={toPts(rumPts)} />
          {rumPts.map((v, i) => <circle key={i} cx={pad + (i/(rumPts.length-1))*(w-pad*2)} cy={h - pad - (v/10)*(h-pad*2)} r="2.5" fill={CORAL}/>)}
        </svg>
      </div>

      <div style={{ marginTop: 20 }}>
        <Eyebrow>PATTERN DETECTED · 4 OCCURRENCES</Eyebrow>
        <div style={{ background: INK, color: '#EFECE3', padding: 16, marginTop: 10, borderRadius: 2 }}>
          <div style={{ fontFamily: serif, fontSize: 17, lineHeight: 1.45 }}>
            Sleep &lt; 6h <span style={{ opacity: .55 }}>→</span> next-day mood drop ≥ 2 points.
          </div>
          <div style={{ fontFamily: mono, fontSize: 10, opacity: .55, marginTop: 10, letterSpacing: '.1em' }}>APR 8 · APR 11 · APR 15 · APR 19</div>
        </div>
      </div>
    </div>
  );
}

// ═══════════════════════════════════════════════════════════
// SCREEN 05 — Journal entry (with safety flag)
// ═══════════════════════════════════════════════════════════
function ScreenJournal() {
  return (
    <div style={{ width: '100%', height: '100%', background: PAPER, color: INK, padding: '56px 24px 30px', boxSizing: 'border-box', display: 'flex', flexDirection: 'column', fontFamily: fontStack, overflow: 'auto' }}>
      <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center' }}>
        <span style={{ fontSize: 13, color: MUTE }}>Journal</span>
        <span style={{ fontFamily: mono, fontSize: 11, color: MUTE }}>24 ENTRIES</span>
      </div>

      <h2 style={{ fontFamily: serif, fontWeight: 400, fontSize: 28, lineHeight: 1.1, margin: '16px 0 14px', letterSpacing: '-0.02em' }}>A quiet thread.</h2>

      <div style={{ display: 'flex', flexDirection: 'column', gap: 16 }}>
        {/* entry 1 */}
        <div style={{ background: '#fff', border: `1px solid ${RULE}`, padding: 18 }}>
          <div style={{ display: 'flex', justifyContent: 'space-between', fontFamily: mono, fontSize: 10, letterSpacing: '.1em', color: MUTE, marginBottom: 10 }}>
            <span>TUE · APR 21 · 09:14</span>
            <span>→ EVENING CHECK-IN</span>
          </div>
          <p style={{ fontFamily: serif, fontSize: 16, lineHeight: 1.5, margin: 0 }}>
            Bad night. Woke at 4 and couldn't get back. Kept replaying the thing with M. — nothing new, just loops. Skipped the walk.
          </p>
          <div style={{ display: 'flex', gap: 6, marginTop: 12, flexWrap: 'wrap' }}>
            {['sleep', 'rumination', 'conflict'].map(t => (
              <span key={t} style={{ padding: '3px 9px', fontSize: 10, fontFamily: mono, background: PAPER2, letterSpacing: '.05em', textTransform: 'uppercase', color: MUTE }}>{t}</span>
            ))}
          </div>
        </div>

        {/* entry 2 with safety banner */}
        <div style={{ background: '#fff', border: `1px solid ${RULE}`, padding: 18, position: 'relative' }}>
          <div style={{ display: 'flex', justifyContent: 'space-between', fontFamily: mono, fontSize: 10, letterSpacing: '.1em', color: MUTE, marginBottom: 10 }}>
            <span>MON · APR 20 · 23:48</span>
            <span style={{ color: CORAL }}>FLAGGED · PASSIVE</span>
          </div>
          <p style={{ fontFamily: serif, fontSize: 16, lineHeight: 1.5, margin: 0, opacity: .85 }}>
            Thought again about not being here. Not a plan. Just tired of being tired.
          </p>
          <div style={{ marginTop: 14, padding: '12px 14px', background: 'rgba(216,90,48,.08)', borderLeft: `3px solid ${CORAL}`, fontSize: 12.5, lineHeight: 1.5 }}>
            <div style={{ fontFamily: mono, fontSize: 10, letterSpacing: '.1em', color: CORAL, marginBottom: 4 }}>SAFETY CHECK</div>
            Thrēd detected passive ideation. You're not alone — tap for <span style={{ fontWeight: 600, color: CORAL }}>crisis resources</span> or reach your clinician.
          </div>
        </div>

        <div style={{ background: '#fff', border: `1px solid ${RULE}`, padding: 18 }}>
          <div style={{ display: 'flex', justifyContent: 'space-between', fontFamily: mono, fontSize: 10, letterSpacing: '.1em', color: MUTE, marginBottom: 10 }}>
            <span>SUN · APR 19 · 18:02</span>
            <span>+ VOICE</span>
          </div>
          <p style={{ fontFamily: serif, fontSize: 16, lineHeight: 1.5, margin: 0 }}>
            First walk in a week. Felt smaller afterwards, in a good way.
          </p>
          <div style={{ display: 'flex', gap: 6, marginTop: 12, flexWrap: 'wrap' }}>
            <span style={{ padding: '3px 9px', fontSize: 10, fontFamily: mono, background: PAPER2, letterSpacing: '.05em', textTransform: 'uppercase', color: MUTE }}>exercise</span>
            <span style={{ padding: '3px 9px', fontSize: 10, fontFamily: mono, background: PAPER2, letterSpacing: '.05em', textTransform: 'uppercase', color: MUTE }}>mood ↑</span>
          </div>
        </div>
      </div>
    </div>
  );
}

// ═══════════════════════════════════════════════════════════
// SCREEN 06 — Share with clinician (QR)
// ═══════════════════════════════════════════════════════════
function ScreenShare() {
  // Stylised QR (abstract)
  const cells = [];
  for (let y = 0; y < 21; y++) {
    for (let x = 0; x < 21; x++) {
      const seed = (x * 7 + y * 13 + x*y) % 5;
      if (seed < 2) cells.push([x, y]);
    }
  }
  // Corner finder squares (hand-placed)
  const corners = [[0,0], [14,0], [0,14]];

  return (
    <div style={{ width: '100%', height: '100%', background: PAPER, color: INK, padding: '56px 24px 30px', boxSizing: 'border-box', display: 'flex', flexDirection: 'column', fontFamily: fontStack }}>
      <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center' }}>
        <span style={{ fontSize: 13, color: MUTE }}>Share · step 3 of 3</span>
        <span style={{ fontFamily: mono, fontSize: 11, color: MUTE }}>24H TTL</span>
      </div>

      <div style={{ marginTop: 20 }}>
        <Eyebrow style={{ color: CORAL }}>FOR DR. MILLER</Eyebrow>
        <h2 style={{ fontFamily: serif, fontWeight: 400, fontSize: 30, lineHeight: 1.05, letterSpacing: '-0.02em', margin: '8px 0 4px' }}>Scan to decrypt.</h2>
        <p style={{ fontSize: 13, color: MUTE, margin: 0 }}>The key lives in the QR. Nothing is stored on a server.</p>
      </div>

      {/* QR card */}
      <div style={{ margin: '28px 0 20px', background: '#fff', border: `1px solid ${RULE}`, padding: 24, display: 'flex', justifyContent: 'center' }}>
        <svg viewBox="0 0 21 21" width="220" height="220" style={{ shapeRendering: 'crispEdges' }}>
          <rect width="21" height="21" fill="#fff"/>
          {cells.map(([x,y], i) => <rect key={i} x={x} y={y} width="1" height="1" fill={INK}/>)}
          {/* finder patterns */}
          {corners.map(([x,y], i) => (
            <g key={i}>
              <rect x={x} y={y} width="7" height="7" fill="#fff"/>
              <rect x={x} y={y} width="7" height="7" fill="none" stroke={INK} strokeWidth="1"/>
              <rect x={x+2} y={y+2} width="3" height="3" fill={INK}/>
            </g>
          ))}
          {/* center logo pill */}
          <rect x="9" y="9" width="3" height="3" fill={CORAL}/>
        </svg>
      </div>

      <div style={{ background: '#fff', border: `1px solid ${RULE}`, padding: 14, fontFamily: mono, fontSize: 11, lineHeight: 1.7 }}>
        <div style={{ display: 'flex', justifyContent: 'space-between', color: MUTE }}><span>WINDOW</span><span style={{ color: INK }}>Apr 7 – 21 · 14d</span></div>
        <div style={{ display: 'flex', justifyContent: 'space-between', color: MUTE }}><span>INCLUDES</span><span style={{ color: INK }}>Network · Trends · Meds</span></div>
        <div style={{ display: 'flex', justifyContent: 'space-between', color: MUTE }}><span>JOURNAL</span><span style={{ color: INK }}>Excluded</span></div>
        <div style={{ display: 'flex', justifyContent: 'space-between', color: MUTE }}><span>CIPHER</span><span style={{ color: INK }}>AES-256-GCM</span></div>
      </div>

      <div style={{ marginTop: 'auto', display: 'flex', gap: 8 }}>
        <button style={{ flex: 1, height: 48, borderRadius: 3, background: INK, color: '#fff', border: 'none', fontFamily: fontStack, fontSize: 14, fontWeight: 600 }}>Also download PDF</button>
        <button style={{ width: 48, height: 48, borderRadius: 3, border: `1px solid ${RULE}`, background: '#fff' }}>
          <svg width="18" height="18" viewBox="0 0 18 18" fill="none"><path d="M9 2v11M4 8l5 5 5-5M2 15h14" stroke={INK} strokeWidth="1.5" strokeLinecap="round" strokeLinejoin="round"/></svg>
        </button>
      </div>
    </div>
  );
}

// ═══════════════════════════════════════════════════════════
// Device wrapper — omit title so screens draw their own chrome
// ═══════════════════════════════════════════════════════════
function Phone({ children, dark }) {
  return (
    <IOSDevice width={320} height={693} dark={dark}>
      <div style={{ position: 'absolute', inset: 0, top: 0 }}>
        {children}
      </div>
    </IOSDevice>
  );
}

// ═══════════════════════════════════════════════════════════
// App
// ═══════════════════════════════════════════════════════════
function App() {
  return (
    <DesignCanvas>
      <DCSection id="thred-mobile" title="Thrēd — iOS mockup" subtitle="Six screens · the full loop · iPhone 15 · 402 × 874">
        <DCArtboard id="01-onboarding" label="01 · Onboarding" width={320} height={693}>
          <Phone dark><ScreenOnboarding /></Phone>
        </DCArtboard>
        <DCArtboard id="02-checkin" label="02 · Daily check-in" width={320} height={693}>
          <Phone><ScreenCheckIn /></Phone>
        </DCArtboard>
        <DCArtboard id="03-network" label="03 · Network reveal" width={320} height={693}>
          <Phone><ScreenNetwork /></Phone>
        </DCArtboard>
        <DCArtboard id="04-trends" label="04 · Trends & patterns" width={320} height={693}>
          <Phone><ScreenTrends /></Phone>
        </DCArtboard>
        <DCArtboard id="05-journal" label="05 · Journal & safety" width={320} height={693}>
          <Phone><ScreenJournal /></Phone>
        </DCArtboard>
        <DCArtboard id="06-share" label="06 · Share with clinician" width={320} height={693}>
          <Phone><ScreenShare /></Phone>
        </DCArtboard>
      </DCSection>
    </DesignCanvas>
  );
}

ReactDOM.createRoot(document.getElementById('root')).render(<App/>);
