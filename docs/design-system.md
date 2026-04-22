# Design system — Thrēd

Extracted from PRD §7 + mocks. Normative for every pixel shipped.

## 1. Principles

- **Swiss, clinical, calm.** Nothing cutesy. Nothing noisy. Every screen looks like it shipped.
- **Privacy legible in the layout.** White space is the message: this app is not trying to hold your attention.
- **No gamification.** Streaks shown as data; never celebrated.
- **Accessibility is default.** VoiceOver, Dynamic Type, no color-only signal.

## 2. Color

| Token | Value | Use |
|---|---|---|
| `ink` | `#0E1020` | Primary text, dark backgrounds |
| `indigo` | `#2B2D7A` | Brand accent, section fills |
| `coral` | `#D85A30` | **Alerts only** — safety flags, central node, primary CTA when action is committing/consequential |
| `paper` | `#F4F1EA` | Light mode background |
| `paper-2` | `#EAE6DC` | Elevated surfaces in light mode |
| `rule` | `rgba(14,16,32,.14)` | Hairlines, dividers |
| `mute` | `rgba(14,16,32,.58)` | Secondary text |

Dark mode: invert `ink` ↔ `paper`. Never change `coral`.

**Forbidden**: gradients, glow, blur-for-decoration, drop shadows > 2px blur, any other accent color.

## 3. Typography

| Role | iOS | Web |
|---|---|---|
| Display | SF Pro Display | Fraunces 400 |
| Body | SF Pro Text | Inter 400/500 |
| Mono/labels | SF Mono | JetBrains Mono |

Scale (1920 design px, scale down proportionally on iPhone):
- Display: 76–128px, weight 400, tracking -0.025em
- Title: 28–34px, weight 500, tracking -0.02em
- Body: 16–20px, weight 400
- Caption/mono: 10–13px, letter-spacing 0.08–0.14em, uppercase for chrome

Minimum body text on phone: **15px**. Minimum on deck: **24px**.

## 4. Network visualisation (the hero artifact)

- **Nodes** = circles. Central node filled `coral`. Peripheral nodes outlined `ink`, 2px stroke. Radius ∝ centrality (12–36px).
- **Edges** = straight lines. Thickness ∝ |weight|, 1.5–4px. `ink` at 45–75% opacity.
- **Lag-1 edges** = dashed `6 6`. Contemporaneous = solid.
- **Labels** always inside or right of node; never rotated.
- **No force-directed jiggle** once settled — static after 300ms damping.

## 5. Tone of voice

- Direct. Never cutesy.
- Never uses "feelings" gratuitously.
- Never pushes or guilts.
- Never speaks as "I". No chatbot persona.
- Never celebrates streaks.
- Clinical register without jargon: *"Your mood is the central node. It's most strongly connected to your sleep."*
- Not: *"Let's check in! 🧠 How are we feeling today?"*

## 6. Components

- **Buttons**: 2–3px radius, never pill unless it's a filter chip. `ink`/`coral` primary. 44pt min hit target on phone.
- **Lists**: inset cards, 26px radius (iOS convention), 0.5px separators.
- **Cards**: 1px `rule` border, 0–2px radius, no shadow.
- **Inputs**: underline only, no box-fill in light mode.
- **Safety banner**: 3px `coral` left border, 8% `coral` background, mono label.

## 7. Motion

- Transitions: 200ms, `cubic-bezier(0.2, 0.7, 0.3, 1)`.
- Network reveal: nodes fade in, edges grow out over 600ms.
- **Never** bounce, spring past, or celebrate.
