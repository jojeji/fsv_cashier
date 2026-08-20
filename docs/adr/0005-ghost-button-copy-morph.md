---
status: accepted
---

# Ghost starts as a button copy and morphs into a row during the Sog-Flug

The ghost introduced in ADR 0004 renders `_SessionGhostCard` (the *destination* row layout: icon left, label middle, price right) stretched into the *source* button's rect from the very first frame. On larger buttons this reads as an oversized, distorted row snapping down to a small card — the "outside-in" look that prompted this revision, rather than the intended lift-and-shrink of the tapped button itself.

We now render the ghost as a true visual copy of the tapped button (centered icon, button-styled label/price) and morph its internal layout toward the Positionsliste row style continuously across the whole Sog-Flug, not just at the end. This makes the ghost read as a literal continuation of the button rather than an unrelated card that happens to start big.

Further refinements decided alongside this:

- **Motion stays two-phase**: a brief in-place lift-off (unchanged from ADR 0004), then a travel phase that now accelerates (`Curves.easeIn`-style) toward the target instead of the previous `easeInOutCubicEmphasized` — this is what produces the "sucked in" feel. The lift-off phase itself is not accelerated; only the travel phase changes curve.
- **Fade-out is unchanged**: still spread continuously across the full duration with an ease-in curve, per ADR 0004. We considered holding the ghost opaque until the last moment for a more literal "swallowed" look, but kept the existing fade to avoid re-litigating a part of ADR 0004 that wasn't actually the problem.
- **Total duration stays 820ms** — enough time for the morph and acceleration to read clearly without feeling rushed.
- **Target rect stays the fixed top-left corner of the session panel** (`_flightTargetRect`, unchanged) — precise enough given the newest-first list already places new entries there (ADR 0003).
- **The button's InkWell ripple is suppressed** for this tap. Two simultaneous feedback effects (ripple + lifting ghost) competed for attention; the ghost alone is now the sole tap feedback for action buttons.

## Consequences

The ghost widget needs to know both the button's rendering (icon/label/price layout as shown in `_ActionTile`) and the row's rendering (`_SessionGhostCard`'s current layout), and interpolate between them, rather than rendering a single fixed layout. This is more animation state than a straight `_SessionGhostCard` copy, but is what makes the effect track the actual tapped button instead of an oversized, unrelated card.
