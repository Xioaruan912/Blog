---
name: apple-cinematic-workflow
description: >-
  苹果工作流 (Apple-style Cinematic Frontend Workflow / apple-cinematic-workflow).
  Trigger immediately when the user mentions "苹果工作流", "苹果风工作流", "Apple工作流",
  or requests a product showcase website, product launch page, creative landing
  page, or scroll storytelling (scrollytelling) experience. Supports tiered
  execution (Light / Standard / Cinematic) and orchestrates Visual Research
  (with taste-skill + real-browser benchmarks), Art Direction + Visual Asset
  Direction + Visual Prototype Gate, mandatory Scroll Storyboarding, Hero-First
  GSAP + ScrollTrigger Motion Engineering, real-browser Visual & Motion QA with
  Core Web Vitals thresholds, and Cross-Stage Aesthetic & Animation Review.
  Do NOT use for standard admin panels, dashboards, CRUD forms, or backend/business logic changes.
---

# 苹果工作流 (Apple-style Cinematic Frontend Workflow)

A tiered, multi-stage production workflow for Apple-caliber product showcase websites, creative landing pages, and scroll-driven narrative experiences.

> Detailed specs, thresholds, and routing tables live in [specs.md](./references/specs.md); artifact templates live in [templates.md](./references/templates.md).

## Execution Tiers & Guardrails

1. **Auto-Route by Tier** (see [specs.md §1](./references/specs.md)):
   - **Light**: Lightweight visual & micro-interaction polish.
   - **Standard**: Regular creative landing pages without heavy scrollytelling.
   - **Cinematic** *(full 6-stage workflow below)*: Product launches, hardware/software showcases, Apple-style presentations, and multi-scene scroll storytelling.
2. **Exclude**: Admin panels, dashboards, internal CRUD tools, routine business logic edits.
3. **Single Design System**: Synthesize **one** unified Design System per project. User requirements and existing project design guidelines always take top priority.
4. **Taste Skill Collaboration & Conflict Rule** (see [specs.md §6](./references/specs.md)): Formally load `taste-skill` (`~/.gemini/config/skills/taste-skill/SKILL.md`) in Stages 1–2 for visual references, asset sourcing, and layout inspiration, and optionally in Stage 5 as a non-duplicate browser check. Never let `taste-skill` override the confirmed Design System or impose its default house style, layout, or motion limits; if it fails to load, report the reason honestly and continue.

---

## Stage 0: Skill & Environment Check

Verify companion skills in `~/.gemini/config/skills/` (or project `.agents/skills/`):

- **Core Design & Audit**: `ui-ux-pro-max`, `frontend-design`, `impeccable`
- **Visual Research & Inspiration**: `taste-skill` (`~/.gemini/config/skills/taste-skill/SKILL.md`, alias `design-taste-frontend`)
- **Emil Kowalski**: `apple-design`, `choreograph`, `animate`, plus direct-read skills `prototype` (`~/.gemini/config/skills/prototype/SKILL.md`) and `review-animations` (`~/.gemini/config/skills/review-animations/SKILL.md`) *(both set `disable-model-invocation: true`, so read them directly in Stages 2 and 6)*
- **GSAP Official**: `gsap-core`, `gsap-timeline`, `gsap-scrolltrigger`, `gsap-react`, `gsap-performance`
- **Motion Registries (optional, restrained)**: Motion Primitives (`motion-primitives.com`), React Bits (`reactbits.dev`)

---

## Stage 1: Visual Research

1. **Attempt to load `taste-skill`** (`~/.gemini/config/skills/taste-skill/SKILL.md`) and draw on its applicable capabilities: curated gallery references, subject/asset sourcing, and layout inspiration. *(If unavailable or any helper script fails, explicitly report why and proceed without claiming invocation.)*
2. Study **2–3 high-craft real websites** in a **real browser** (`/browser` or Playwright), prioritizing Apple product pages alongside standout editorial showcases.
3. Combine `taste-skill` insights with real-browser observations of composition, typography scale, whitespace pacing, focal hierarchy, camera/scene transitions, and motion cadence — **never** copy brand assets.
4. **Deliverable**: `visual-direction.md` (see [templates.md](./references/templates.md)).

---

## Stage 2: Art Direction + Visual Asset Direction + Prototype Gate

1. Collaborate across **`taste-skill` + `apple-design` + `frontend-design`** (grounded by `ui-ux-pro-max` / project tokens as the single Design System).
2. Co-explore **2–3 distinct visual directions** (visual protagonist, composition, typography/proportion, color/surface polarity, hero asset requirements, emotional atmosphere).
3. **Visual Asset Direction** (see [specs.md §2](./references/specs.md)):
   - Build a key visual asset inventory (incorporating applicable `taste-skill` asset ideas where useful) and audit existing/supplied assets for quality and fit.
   - Define an original or licensed asset plan for Hero and key product scenes (never copy Apple brand assets).
   - Specify image (`AVIF`/`WebP`, `fetchpriority="high"`), video, and frame-sequence optimization rules.
4. **Visual Prototype Gate** (see [specs.md §3](./references/specs.md)):
   - Do **not** stop at text descriptions: build **2–3 comparable real visual prototypes** (via `prototype/SKILL.md`) covering at least the **Hero + 1 key visual scene**.
   - Evaluate via **real browser screenshots** (`1440px` & `390px`).
   - **Decision Authority & Hard Gate**: **`apple-design` and user/project requirements decide the final visual direction** (`taste-skill` never overrides the confirmed Design System). Do not start full-page implementation until a direction passes evaluation; if no extra user feedback is given, autonomously select the optimal prototype against the design goals and state the rationale.

---

## Stage 3: Scroll Storyboard (Mandatory for Cinematic — Never Skip)

1. Invoke `choreograph`.
2. Define ordered **Scenes** (core narrative purpose, `0%`→`100%` frames, pinned vs. scrubbed elements, trigger zones, trajectories, copy-to-product reveal order, `1440px` vs. `390px` differences, `prefers-reduced-motion` fallback).
3. Prioritize: Cinematic Product Reveal, Scroll Scrubbing, Sticky/Pinned Storytelling, Parallax Depth, Product Close-up, Smooth Scene Transition, Shared Element Transition. **Never** default every section to generic fade-ins.
4. **Deliverables**: `scroll-storyboard.md` and `motion-spec.md`.

---

## Stage 4: Motion Engineering (Hero First)

Default engine: **GSAP + ScrollTrigger** (`gsap-core`, `gsap-timeline`, `gsap-scrolltrigger`, `gsap-react`, `gsap-performance`, `animate`).

1. **Hero First Gate** (see [specs.md §3](./references/specs.md)):
   - Implement **Hero + 1 representative scroll scene** first and run real-browser visual + motion verification immediately.
   - If it misses the design target, revise the Hero/prototype before building the rest. Only batch-implement remaining scenes after Hero First passes.
2. **Core Engineering Rules**:
   - Bind continuous scroll motion to real scroll progress (`scrub`) and coordinate multi-element sequences with `timeline`; **never** simulate scroll storytelling with `setTimeout`.
   - Separate Desktop/Mobile and `prefers-reduced-motion` via `gsap.matchMedia()`.
   - Clean up all instances in React via `useGSAP()` / `gsap.context()`, and call `ScrollTrigger.refresh()` after webfont/media load.
   - Animate compositor-friendly properties (`transform`, `opacity`); do **not** add Three.js or smooth-scrolling libraries by default.
3. **Optional Component Registries**: Use **Motion Primitives** (`npx shadcn add "https://motion-primitives.com/c/<name>.json"`) for restrained UI micro-interactions and **React Bits** (`npx shadcn@latest add @react-bits/<Component>-TS-TW`) for 1–2 signature accents max — always adapted to the single Design System and `prefers-reduced-motion`.

---

## Stage 5: Visual & Motion QA (Real Browser + Performance Thresholds)

Verify in a real browser (`/browser`, global Python/Node Playwright, or `impeccable` live browser; `taste-skill` browser inspector may assist on demand **without duplicating** already-run checks) — **never** infer pass status from code alone (full protocol in [specs.md §4](./references/specs.md)):

- **Lab Performance Targets**: `LCP ≤ 2.5s`, `CLS ≤ 0.1`, `INP ≤ 200ms` — explicitly distinguish **Lab metrics** from **Field (RUM)** data and never fabricate pass results.
- **Viewports & Checkpoints**: `1440px` & `390px`, `0% / 25% / 50% / 75% / 100%` of every key scene.
- **Dynamic & Lifecycle Tests**: Forward/reverse/fast/continuous scroll, hard reload, resize/rotation, post-load `ScrollTrigger.refresh()` calibration, `prefers-reduced-motion`, and **browser performance trace** for visible jank/long tasks.

---

## Stage 6: Aesthetic & Animation Review (Cross-Stage Feedback Loop)

1. Invoke `impeccable` (`critique`, `bolder`, `polish`, `audit`) and read `~/.gemini/config/skills/review-animations/SKILL.md`.
2. Evaluate originality, composition, typography, scene continuity, motion purpose/tempo, naturalness, performance, and accessibility.
3. **Cross-Stage Routing** (see [specs.md §5](./references/specs.md)): Do not limit fixes to CSS tweaks — route root causes back to **Art Direction** (visual), **Visual Asset Direction** (assets), **Scroll Storyboard** (narrative), **Motion Engineering** (animation), or **Engineering Optimization** (performance). Never mask flaws by piling on extra ornaments or animations.
4. Run at least **2 evidence-based visual inspection rounds** (stop early if genuinely met).
