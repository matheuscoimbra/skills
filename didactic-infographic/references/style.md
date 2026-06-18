# Style spec

The complete visual system behind the infographic. The template encodes all of
this; consult this file when changing colors, adding icons, or building a layout
that deviates from the template.

## Color tokens (CSS variables)

```
--bg:#091020; --bg2:#070c18;        /* page background, dark navy */
--panel:#0f1c30; --panel2:#0c1726;  /* panel card gradient (top -> bottom) */
--pb:rgba(95,160,225,0.32);         /* panel border, thin cool blue */
--blue:#5fb3ee;                     /* primary accent / eyebrow headings */
--teal:#54d6d0;                     /* secondary accent / checkmarks */
--white:#f3f8fd;                    /* subheadings + emphasised words */
--text:#bccddf;                     /* body copy */
--mut:#8497ad;                      /* muted captions */
--green:#79e6a2;                    /* success / pass */
--amber:#f3b653;                    /* warning / blocked */
--orange:#ef7c46;                   /* danger accent (use sparingly) */
```

Background is a radial glow, not flat:
`radial-gradient(130% 110% at 50% -10%, #112643 0%, var(--bg) 50%, var(--bg2) 100%)`

Panels are a vertical gradient `--panel -> --panel2`, a `1.5px solid --pb`
border, `border-radius:13–14px`, and a faint inner glow
`box-shadow: inset 0 0 50px rgba(40,90,150,0.1)`.

## Code syntax colors

```
--c-cmt:#6fae7d;  /* comments  -> .cmt */
--c-kw:#e08a52;   /* keywords  -> .kw  */
--c-str:#8fcf90;  /* strings   -> .str */
--c-fn:#6cc0ee;   /* functions -> .fn  */
--c-num:#d98a6a;  /* numbers   -> .num */
--c-txt:#cfe0f0;  /* default code text */
.hl{color:#f3b653;}  /* highlight a token (regex pieces, key values) */
```

Code blocks use `white-space:pre` so they render exactly as typed. **Wrap long
lines by hand** and indent the continuation — there is no auto-wrap, and
`overflow:hidden` will silently clip anything too wide. The block has a left
accent border (`border-left:3px solid --blue`) and a near-black fill (`#070f1c`).

## Fonts

- Body / headings: **Inter** (weights 800–900 for titles and subheadings).
- Code: **DejaVu Sans Mono** (reliable, clean). Fall back to `monospace`.

Both are commonly available in headless-Chrome environments. If a render comes
back with the wrong font, install Inter / a mono font, or switch the
`font-family` to an available one.

## Type scale (landscape 1840×1060)

```
h1 (title):        42px / 900
.pnum (eyebrow):   18px / 800  (colored: blue, teal, or orange)
.psub (subhead):   23px / 800  (white)
.ptext (body):     15.5px / 1.5 line-height
li (bullets):      14.5px
.code:             14px  (.code.sm -> 13px for tighter blocks)
.tagline:          25px / 900
```

### Portrait 4:5 (1080×1350) adjustments

Keep the same structure, shrink the scale:

```
padding:30px;  h1:31px;  .pnum:15px;  .psub:19px;  .ptext:13.5px;
li:13px;  .code:12.5px (.sm 11.5px);  icon box:50px (svg 32px);  .tagline:20px
gutters: columns gap 16px, col gap 14px, panel padding 14px 17px
```

## Layout skeleton

```
.page (flex column, full height, ~26px padding)
  h1               (centered title; wrap accent words in <span class="ac">)
  .rule            (short gradient underline)
  .panel1          (full width; flex row: .left text  +  .codewrap code)
  .columns         (flex row, flex:1)
    .col           (flex column)  -> panel, panel
    .col           (flex column)  -> panel, panel
  .tagline         (centered, bold)
```

Each `.panel` / `.panel1` opens with a `.phead`:

```html
<div class="phead">
  <div class="icon"><!-- 64x64 line-SVG --></div>
  <div>
    <div class="pnum">1. Eyebrow — Section Topic</div>
    <div class="psub">The one-line point of this panel</div>
  </div>
</div>
<div class="ptext">Two or three lines. <b>Bold the words that matter.</b></div>
<div class="code">...</div>     <!-- or a <ul> of bullets -->
```

Bullets:
```html
<ul>
  <li class="chk"><span class="mk">✓</span><span><b>Label:</b> explanation.</span></li>
  <li class="dot"><span class="mk">›</span><span>secondary note.</span></li>
</ul>
```

## Icon library

All icons are 64×64 line-SVG, `stroke="#5fb3ee"`, `stroke-width="2.4"`,
`fill="none"`, sitting inside the `.icon` glowing square. Accent dots can use
`--green` / `--amber`. Copy one and adapt, or draw a new one in the same style
(thin strokes, rounded caps, one or two filled accent dots max).

**Globe / global / network**
```svg
<svg viewBox="0 0 64 64" fill="none" stroke="#5fb3ee" stroke-width="2.4" stroke-linecap="round">
  <circle cx="32" cy="32" r="12"/>
  <circle cx="32" cy="32" r="25" stroke-opacity=".35"/>
  <line x1="7" y1="32" x2="57" y2="32" stroke-opacity=".35"/>
  <path d="M32 7 C18 18 18 46 32 57 C46 46 46 18 32 7" stroke-opacity=".35"/>
  <circle cx="32" cy="7" r="3.5" fill="#5fb3ee" stroke="none"/>
  <circle cx="57" cy="32" r="3.5" fill="#5fb3ee" stroke="none"/>
  <circle cx="32" cy="57" r="3.5" fill="#5fb3ee" stroke="none"/>
  <circle cx="7" cy="32" r="3.5" fill="#5fb3ee" stroke="none"/>
</svg>
```

**Tag / label / key**
```svg
<svg viewBox="0 0 64 64" fill="none" stroke="#5fb3ee" stroke-width="2.4">
  <path d="M33 7 H53 a4 4 0 0 1 4 4 V31 L31 57 a4 4 0 0 1 -5.6 0 L7 38.6 a4 4 0 0 1 0 -5.6 Z" stroke-linejoin="round"/>
  <circle cx="45" cy="19" r="4.2"/>
</svg>
```

**Magnifier over document / inspect / validate**
```svg
<svg viewBox="0 0 64 64" fill="none" stroke="#5fb3ee" stroke-width="2.4" stroke-linecap="round" stroke-linejoin="round">
  <rect x="9" y="9" width="33" height="46" rx="3"/>
  <line x1="16" y1="21" x2="35" y2="21"/><line x1="16" y1="30" x2="30" y2="30"/>
  <circle cx="43" cy="42" r="11"/><line x1="51" y1="50" x2="58" y2="57"/>
  <path d="M39 42 l3 3 l6 -7" stroke="#79e6a2"/>
</svg>
```

**Traffic signal / gate / outcome**
```svg
<svg viewBox="0 0 64 64" fill="none" stroke="#5fb3ee" stroke-width="2.4">
  <rect x="21" y="6" width="22" height="52" rx="10"/>
  <circle cx="32" cy="21" r="7" fill="#79e6a2" stroke="none"/>
  <circle cx="32" cy="43" r="7" fill="#f3b653" stroke="none"/>
</svg>
```

**Clipboard checklist / benefits**
```svg
<svg viewBox="0 0 64 64" fill="none" stroke="#5fb3ee" stroke-width="2.4" stroke-linecap="round" stroke-linejoin="round">
  <rect x="12" y="11" width="40" height="47" rx="4"/>
  <rect x="24" y="6" width="16" height="9" rx="2" fill="rgba(95,179,238,0.25)"/>
  <path d="M19 25 l3 3 l5 -6" stroke="#79e6a2"/><line x1="32" y1="26" x2="46" y2="26"/>
  <path d="M19 37 l3 3 l5 -6" stroke="#79e6a2"/><line x1="32" y1="38" x2="46" y2="38"/>
  <path d="M19 49 l3 3 l5 -6" stroke="#79e6a2"/><line x1="32" y1="50" x2="46" y2="50"/>
</svg>
```

**Shield + gear / production / protection**
```svg
<svg viewBox="0 0 64 64" fill="none" stroke="#5fb3ee" stroke-width="2.4" stroke-linejoin="round">
  <path d="M32 6 L54 14 V30 C54 44 44 53 32 58 C20 53 10 44 10 30 V14 Z"/>
  <circle cx="32" cy="30" r="8"/>
  <line x1="32" y1="16" x2="32" y2="20"/><line x1="32" y1="40" x2="32" y2="44"/>
  <line x1="18" y1="30" x2="22" y2="30"/><line x1="42" y1="30" x2="46" y2="30"/>
</svg>
```

**Warning funnel / bottleneck / what breaks** (orange accent)
```svg
<svg viewBox="0 0 64 64" fill="none" stroke="#ef7c46" stroke-width="2.4" stroke-linecap="round" stroke-linejoin="round">
  <path d="M8 12 H56 L38 34 V54 L26 48 V34 Z"/>
  <line x1="48" y1="44" x2="48" y2="52"/><circle cx="48" cy="57" r="0.6" fill="#ef7c46"/>
</svg>
```
