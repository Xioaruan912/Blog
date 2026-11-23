# Apple-style Cinematic Frontend Workflow — Artifact Templates

Use these concise templates to keep deliverables structured and scannable.

---

## 1. `visual-direction.md` (Stage 1 & Stage 2 Output)

```markdown
# Visual Direction

## Product Context & Execution Tier
- **Product**:
- **Audience & Goal**:
- **Execution Tier**: Light / Standard / Cinematic
- **Core Emotional Takeaway**:

## Reference Benchmark Analysis (2–3 Real Sites)
### Reference 1: <Name> (<URL>)
- **Composition & Focal Point**:
- **Typography & Whitespace**:
- **Camera / Scene Transitions**:
- **Scroll & Motion Cadence**:
- **Transferable Principle (No Brand Asset Copying)**:

## Extracted Design Principles
1. ...
2. ...

## Visual Asset Direction
### Key Visual Asset Inventory
| Slot / Scene | Asset Type | Source Plan (Original / Licensed / Generated) | Format & Optimization | Fallback / Mobile |
| :--- | :--- | :--- | :--- | :--- |
| Hero | Product render / photo | ... | AVIF/WebP, `fetchpriority="high"` | Cropped 390px render |

- **Existing Asset Audit**: (Resolution, lighting consistency, focal fit, gaps)
- **Media Strategy**: (Static vs. Video vs. Frame Sequence rules; no Apple brand assets)

## Visual Prototype Gate Comparison (2–3 Real Prototypes)
- **Direction A**: <Summary + screenshot findings>
- **Direction B**: <Summary + screenshot findings>
- **Direction C**: <Summary + screenshot findings>
- **Selected Direction & Rationale**: (User-confirmed or autonomous selection grounded in design goals)

## Unified Design System Tokens
- **Palette & Surface Polarity**:
- **Typography Scale & Rhythm**:
- **Spacing & Breakpoints**:
```

---

## 2. `scroll-storyboard.md` (Stage 3 Output)

```markdown
# Scroll Storyboard

## Narrative Arc Overview
- Scene 1 (Hero): <Title> — <One-line purpose> [Hero First Gate]
- Scene 2 (Representative Scroll Scene): <Title> — <One-line purpose> [Hero First Gate]
- Scene 3+: ...

## Scene Breakdown

### Scene 1: <Scene Name>
- **Narrative Purpose**:
- **Technique**: (Cinematic Product Reveal / Sticky Storytelling / Scroll Scrubbing / Parallax Depth / Product Close-up / Shared Element Transition)
- **Start Frame (0%)**:
- **End Frame (100%)**:
- **Pinned / Fixed Elements**:
- **Continuously Scrubbed Elements**:
- **Trigger Zone**: `start` / `end` / pin duration
- **Motion Trajectories**:
- **Copy vs. Product Sequence**:
- **Desktop (1440px) vs. Mobile (390px) Differences**:
- **`prefers-reduced-motion` Fallback**:
```

---

## 3. `motion-spec.md` (Stage 3 Output)

```markdown
# Motion Specification

## Global Motion System
- **Engine**: GSAP + ScrollTrigger (`gsap.matchMedia()` + React `useGSAP()` cleanup)
- **Animated Properties Allowlist**: `transform` (`x`, `y`, `scale`, `rotate`), `opacity`, controlled `clip-path`
- **Easing & Tempo Tokens**:
- **Reduced Motion Strategy**:

## Scene Timelines & Triggers
| Scene | Trigger Element | Start / End | Pin | Scrub | Key Timeline Labels & Offsets | Mobile Adaptation |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| Scene 1 | `#scene-1` | `top top` / `+=200%` | Yes | `0.6` | `0.0` hero scale -> `0.4` headline -> `0.8` handoff | Unpinned / shorter `+=100%` |

## Refresh & Performance Checklist
- [ ] `ScrollTrigger.refresh()` after webfont (`document.fonts.ready`) & hero media load
- [ ] `will-change` used sparingly and cleaned up
- [ ] Zero `setTimeout` scroll hacks
- [ ] No Three.js or smooth-scroll library unless explicitly justified
```

---

## 4. QA Acceptance Scorecard (Stage 5 Output)

```markdown
# Visual & Motion QA Report

## Metrics (Lab vs. Field)
- **Lab LCP** (target ≤ 2.5s): <measured value> (Tool / Viewport / Context)
- **Lab CLS** (target ≤ 0.1): <measured value>
- **Lab INP** (target ≤ 200ms): <measured value>
- **Field (RUM / CrUX)**: Not available in local dev (never fabricated)
- **Performance Trace / Jank Check**: <long tasks >50ms, dropped frames, findings>

## Scene & Interaction Matrix
- [ ] Desktop `1440px` & Mobile `390px` real motion verified
- [ ] Per-scene progress checkpoints (`0%`, `25%`, `50%`, `75%`, `100%`)
- [ ] Forward, reverse, fast/flick scroll & continuous scrubbing
- [ ] Hard reload, resize, orientation change & post-load `ScrollTrigger.refresh()`
- [ ] `prefers-reduced-motion: reduce` fallback verified

## Cross-Stage Routing (If Issues Found)
- Issue → Root Cause Stage (Art Direction / Visual Asset Direction / Scroll Storyboard / Motion Engineering / Performance) → Fix & Re-verify
```

---

## 5. Optional Project-Root `AGENTS.md` Snippet (Shared by Antigravity & Codex)

```markdown
## Apple-style Cinematic Frontend Workflow

Route by intensity tier:
- **Light**: Targeted visual & motion polish.
- **Standard**: Creative landing page without heavy scrollytelling.
- **Cinematic**: Full Apple-style product showcase / scroll storytelling.

For Cinematic pages, follow `~/.gemini/config/skills/apple-cinematic-workflow/SKILL.md`:
1. Visual Research -> `visual-direction.md`
2. Art Direction + Visual Asset Direction + Visual Prototype Gate (2–3 real browser-verified prototypes before full build)
3. Mandatory Scroll Storyboard -> `scroll-storyboard.md` & `motion-spec.md`
4. Hero First Motion Engineering (Hero + 1 key scroll scene verified before batch-building the rest; GSAP + ScrollTrigger)
5. Visual & Motion QA (Lab targets: LCP ≤ 2.5s, CLS ≤ 0.1, INP ≤ 200ms; 1440px & 390px; 0%–100% scenes; trace; lab vs. field honesty)
6. Cross-Stage Aesthetic & Animation Review (`impeccable` + `review-animations`, >= 2 rounds; route root causes back to earlier stages)

Do NOT trigger for dashboards, admin panels, or routine business logic. Keep `taste-skill` auxiliary/opt-in only.
```
