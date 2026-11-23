# Apple-style Cinematic Frontend Workflow — Technical Specs & Gates

Detailed operational rules supporting [SKILL.md](../SKILL.md).

---

## 1. Execution Intensity Tiers

Route every qualifying frontend request to one of three tiers before starting:

| Tier | Typical Request | Pipeline Scope |
| :--- | :--- | :--- |
| **Light** | Visual polish, micro-interactions, section motion upgrade, targeted landing page refresh | Skip heavy Storyboard & multi-direction prototypes; run focused `frontend-design` / `animate` + real-browser QA (`1440px` & `390px`) + `impeccable` `polish`. |
| **Standard** | Creative landing page, marketing site, portfolio with selective scroll reveals (non-scrollytelling) | Abbreviated Visual Research → 1–2 visual directions → lightweight motion plan → Hero First → real-browser QA + 1–2 `impeccable` review rounds. |
| **Cinematic** | Product launch/showcase, Apple-style presentation, multi-scene scroll storytelling (scrollytelling) | **Full 6-stage workflow**: Visual Research → Art Direction + Visual Asset Direction + Visual Prototype Gate → Mandatory Scroll Storyboard → Hero First Motion Engineering → Full QA Thresholds → Cross-Stage Review Loop. |

> Standard admin panels, dashboards, CRUD forms, and backend/business logic edits remain **outside** this workflow (handled by the standard Global AI Frontend Design Workflow or skipped).

---

## 2. Visual Asset Direction (Stage 2)

Every Cinematic (and hero-driven Standard) page must define a **Visual Asset Direction** before implementation:

1. **Key Visual Asset Inventory**: Enumerate every required asset (Hero product render/photo, close-up macro shots, exploded/cutaway views, ambient videos or frame sequences, UI mockups, typography/iconography).
2. **Real Asset Quality & Fit Audit**: Inspect any user-supplied or existing repo assets for resolution (`>= 2x` Retina where focal), lighting consistency, background blendability, aspect-ratio integrity, and focal clarity. Flag weak assets early rather than hiding them under CSS filters.
3. **Original or Licensed Hero Asset Plan**: Specify how Hero and key product scenes will be sourced (custom product renders, licensed photography, bespoke SVG/canvas diagrams, or generated studio-lit imagery via `image-generator`).
4. **Media & Optimization Strategy**:
   - **Static Images**: Modern formats (`AVIF` / `WebP` with fallback), responsive `srcset`/`sizes`, explicit `width`/`height` or `aspect-ratio` to prevent CLS, `fetchpriority="high"` + preload on LCP Hero image, `loading="lazy"` below the fold.
   - **Video**: Short muted loops (`MP4` H.264/H.265 + `WebM`), compressed bitrate, explicit `poster` frame matching frame 0, never block initial paint.
   - **Frame Sequences (Canvas Scrubbing)**: Only when scroll-scrubbed 3D/hardware rotation is central to the narrative; progressive loading (load frame 0 + keyframes first, then remaining frames), DPR-capped canvas, downscaled mobile sequence or static fallback on `390px` / `prefers-reduced-motion`.
5. **Originality Guardrail**: Study Apple pages for lighting, framing, and pacing — **never** copy or hotlink Apple brand assets, hardware renders, or proprietary typography.

---

## 3. Visual Prototype Gate & Hero First

### Visual Prototype Gate (End of Stage 2)
- Text-only descriptions of 2–3 visual directions are **insufficient** for Cinematic builds.
- Build **2–3 actual, comparable visual prototypes** (using `~/.gemini/config/skills/prototype/SKILL.md` or lightweight isolated routes/components) covering at least the **Hero** and **one key visual scene**.
- Capture and compare **real browser screenshots** (`1440px` and `390px`) of each prototype.
- **Decision Rule**:
  - If the user is reviewing interactively, wait for direction selection before Stage 3/4 full build.
  - If running autonomously without extra user feedback, evaluate each prototype against the stated product goals, select the strongest direction, and document the selection rationale before proceeding.

### Hero First (Start of Stage 4)
- Do **not** build all scenes in one batch.
- Implement the **Hero** plus **one representative scroll scene** first.
- Run a real-browser visual + scroll motion check immediately.
- If the visual craft, asset integration, or scroll feel falls short of the design target, **revise the Hero/prototype first** instead of continuing to build remaining scenes.
- Only after Hero First passes verification, batch-implement the remaining scenes.

---

## 4. Quality Acceptance Thresholds (Stage 5)

### Core Web Vitals & Motion Performance Targets (Lab)
- **LCP** (Largest Contentful Paint): `≤ 2.5s`
- **CLS** (Cumulative Layout Shift): `≤ 0.1`
- **INP** (Interaction to Next Paint): `≤ 200ms`

**Lab vs. Field Honesty Rule**:
- Browser/Playwright/Lighthouse/Performance API measurements are **lab metrics** (synthetic environment), NOT real-user field data (RUM / CrUX).
- Always label reported numbers explicitly as **Lab** (with viewport/network/hardware context) and note when **Field (RUM)** data is unavailable. Never fabricate or extrapolate pass results.

### Mandatory Functional & Motion Checks
1. **Desktop (`1440px`) & Mobile (`390px`)** real motion execution (not static DOM inspection).
2. **Per-Scene Progress Verification**: Capture and inspect `0%`, `25%`, `50%`, `75%`, `100%` of every key scene.
3. **Scroll Stress Tests**: Forward scroll, reverse scroll (clean state recovery), fast/flick scroll, continuous scrubbing, hard reload, window resize, and orientation change.
4. **Reduced Motion (`prefers-reduced-motion: reduce`)**: Verify clean static or minimal-motion presentation with full content legibility and zero broken pins/hidden text.
5. **Post-Load `ScrollTrigger` Calibration**: Verify `ScrollTrigger.refresh()` runs after webfonts (`document.fonts.ready`) and hero/media dimensions settle so trigger start/end markers do not drift.
6. **Performance Recording**: Use browser performance tracing / frame timing (`PerformanceObserver` long tasks / Chrome DevTools trace / Playwright CDP trace) to check for visible jank, dropped frames, or main-thread stalls (>50ms long tasks during scroll).

---

## 5. Cross-Stage Feedback Loop (Stage 6)

Aesthetic & animation review (`impeccable` + `~/.gemini/config/skills/review-animations/SKILL.md`) must diagnose root causes rather than applying superficial CSS tweaks:

| Root Cause Category | Return To Stage | Required Action |
| :--- | :--- | :--- |
| **Visual / Hierarchy / Composition** | Stage 2: Art Direction | Rework layout proportions, polarity, typography scale, or focal anchor. |
| **Asset / Media Quality** | Stage 2: Visual Asset Direction | Replace weak renders/photos, fix lighting/cutouts, or adjust framing/aspect ratios. |
| **Story / Pacing / Scene Flow** | Stage 3: Scroll Storyboard | Revise scene sequence, pin duration, copy-to-visual timing, or transition type. |
| **Motion Feel / Curve / Scrub Sync** | Stage 4: Motion Engineering | Fix GSAP timeline offsets, easing, `matchMedia`, or scrub/pin release mechanics. |
| **Jank / CLS / Slow Paint** | Stage 4: Engineering Optimization | Move to compositor-only transforms, optimize media/LCP, eliminate layout thrashing. |

- **Anti-Bandaid Rule**: Never pile on extra gradients, glows, particles, or secondary animations to mask a weak layout, weak typography, or weak hero asset.

---

## 6. Skill Priority & Taste Skill Integration

- **Primary Authority**: User requirements and existing project design guidelines always win. `apple-cinematic-workflow` orchestrates `ui-ux-pro-max`, `taste-skill`, `apple-design`, `frontend-design`, `prototype`, `choreograph`, `gsap-*`, `animate`, `impeccable`, and `review-animations` under **one unified Design System**.
- **`taste-skill` (`~/.gemini/config/skills/taste-skill/SKILL.md`) Active Role**:
  - **Stage 1 (Visual Research)**: Must attempt to load `taste-skill` for visual reference directions, asset sourcing, and layout inspiration, combining its output with real-browser benchmark research.
  - **Stage 2 (Art Direction)**: Collaborates with `apple-design` and `frontend-design` to generate 2–3 comparable visual prototypes. **`apple-design` and project requirements hold final decision authority** on the selected direction.
  - **Stage 3–6**: Existing `choreograph`, GSAP, browser QA, `impeccable`, and `review-animations` pipeline remains intact. `taste-skill`'s browser inspector (`scripts/inspect.mjs`) may assist on demand in Stage 5, **never duplicating** checks already performed by `/browser`, Playwright, or `impeccable`.
- **Conflict & Fallback Rules**:
  - Never enforce `taste-skill`'s default house style, layout rules, or motion restrictions when they conflict with user intent, project guidelines, `apple-design`, `choreograph`, or the confirmed Design System.
  - If `taste-skill` is missing or fails to load/run (e.g., Node runtime mismatch for helper scripts), report the exact reason and proceed honestly — never claim it was invoked.
