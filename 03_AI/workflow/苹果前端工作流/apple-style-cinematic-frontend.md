# 苹果工作流 (Apple-style Cinematic Frontend Workflow)

## 一、执行强度分级与触发规则

| 分级 | 适用任务 | 执行范围 |
| :--- | :--- | :--- |
| **Light** | 轻量视觉润色、微交互升级、局部动效优化 | 跳过重型分镜与多原型对比；执行定向 `frontend-design` / `animate` + 真实浏览器复验（`1440px` & `390px`）+ `impeccable polish` |
| **Standard** | 常规创意落地页、营销页、作品集（非多幕滚动叙事） | 精简视觉调研 → 1–2 方向 → 轻量动效方案 → Hero First → 真实浏览器 QA + 1–2 轮 `impeccable` 评审 |
| **Cinematic** | **产品展示网站、新品发布页、Apple 风格演示、多场景滚动叙事（Scrollytelling）** | **默认执行下方完整 6 阶段重型工作流** |
| **不触发（排除）** | 普通后台管理系统、Dashboard、CRUD 表单、纯业务逻辑修改 | 不进入本流程，回落至常规 `Global AI Frontend Design Workflow` 或跳过 |

**优先级与冲突边界**：
1. **用户需求与项目既有设计规范最高优先**，全流程只维护**唯一一套 Design System**。
2. **`taste-skill` 协同规则**：在 Stage 1–2 正式参与（视觉参考、素材选择、布局灵感），Stage 5 可选非重复辅助；**由 `apple-design` 与项目需求决定最终视觉方向**，不得强制套用 `taste-skill` 默认风格/布局/动效限制或覆盖 Design System；若无法加载，如实报告原因并继续，绝不虚报调用。

---

## 二、完整执行顺序（Cinematic 级 6 阶段）

### Stage 0：环境与 Skill 检查
核对当前工具实际发现的 Skills，优先读取项目 `.agents/skills/` 或全局 `~/.agents/skills/` 下的 `SKILL.md`。记录加载失败或工具不可用的项目：
- 核心设计 & 评审：`ui-ux-pro-max`、`frontend-design`、`impeccable`
- 视觉参考与灵感：`taste-skill`（在 Codex 与 OpenCode 中读取 `design-taste-frontend/SKILL.md`）
- Emil Kowalski：`apple-design`、`choreograph`、`animate`，以及显式直读的 `prototype`、`review-animations`
- GSAP 官方：`gsap-core`、`gsap-timeline`、`gsap-scrolltrigger`、`gsap-react`、`gsap-performance`
- 可选克制组件源：**Motion Primitives**（`motion-primitives.com`）、**React Bits**（`reactbits.dev`）

---

### Stage 1：Visual Research（视觉调研）
- **调用**：`taste-skill` + 真实浏览器（Codex 优先用可用的浏览器工具，OpenCode 优先用已配置的浏览器工具，两者均可用 Playwright）
- **执行**：
  1. 必须尝试加载 `taste-skill`，利用其视觉参考库、素材选择与布局灵感能力（如加载/脚本受限则明确报告原因并继续）。
  2. 在真实浏览器中研究 **2–3 个高质量真实网站**（优先 Apple 产品官网，不限其他优秀案例），观察构图、字体、留白、视觉焦点、镜头切换与动效节奏。
  3. 将两类调研结果融合提炼为可迁移设计原则，**禁止复制任何品牌素材**。
- **产出**：`visual-direction.md`

---

### Stage 2：Art Direction + Visual Asset Direction + Visual Prototype Gate
- **调用**：`taste-skill` + `apple-design` + `frontend-design` + `ui-ux-pro-max` + `prototype`（显式直读）
- **执行**：
  1. **多方向协同探索**：共同提出 **2–3 套差异化视觉方向**（视觉主角、页面构图、排版与空间比例、色彩/明暗极性、素材要求、情绪氛围）。
  2. **Visual Asset Direction（视觉素材指导）**：
     - 建立关键视觉素材清单，审计现有素材分辨率/光影/适配度；
     - 为 Hero 与核心产品场景制定原创或授权素材方案（不照搬 Apple 素材）；
     - 明确静态图（`AVIF`/`WebP`、`fetchpriority="high"`）、视频、帧序列的使用与性能优化策略。
  3. **Visual Prototype Gate（视觉原型门禁 — 硬门禁）**：
     - 不止于文字描述，必须制作 **2–3 套实际可比较的视觉原型**（至少包含 **Hero + 1 个关键视觉场景**）；
     - 使用真实浏览器截图（`1440px` & `390px`）对比评估；
     - **最终方向由 `apple-design` 与项目需求拍板**；若无用户额外反馈，允许 AI 依据明确设计目标自主选出最优方案并说明理由；未通过评估前**禁止开始完整页面实现**。
- **产出**：更新 `visual-direction.md`（含素材清单、原型截图对比与选型结论）

---

### Stage 3：Scroll Storyboard（滚动分镜 — 强制不可跳过）
- **调用**：`choreograph`
- **执行**：
  - 逐 Scene 定义：核心内容与叙事目的、起始/结束画面（`0%`→`100%`）、固定/Pin 元素、随滚动连续变化（Scrub）元素、触发区域、运动轨迹、文字与产品出场顺序、桌面（`1440px`）与移动端（`390px`）差异、`prefers-reduced-motion` 降级方案。
  - 优先采用：Cinematic Product Reveal、Scroll Scrubbing、Sticky/Pinned Storytelling、Parallax Depth、Product Close-up、Smooth Scene Transition、Shared Element Transition；**严禁全页千篇一律淡入**。
- **产出**：`scroll-storyboard.md`、`motion-spec.md`

---

### Stage 4：Motion Engineering（Hero First 动效工程）
- **调用**：`gsap-core`、`gsap-timeline`、`gsap-scrolltrigger`、`gsap-react`、`gsap-performance`、`animate`（可选克制引入 Motion Primitives / React Bits）
- **执行**：
  1. **Hero First 门禁**：正式开发时，**先完成 Hero + 1 个代表性滚动场景**并立即做真实视觉与动效验证；若未达标优先回修原型，通过后再批量开发其余场景。
  2. **核心工程规范**：
     - 连续滚动动画绑定真实 `scrub`，多元素编排使用 `timeline`，禁止 `setTimeout` 模拟；
     - 通过 `gsap.matchMedia()` 区分桌面/移动端及 `prefers-reduced-motion`；
     - React 项目使用 `useGSAP()` / `gsap.context()` 彻底清理，字体与媒体加载完成后执行 `ScrollTrigger.refresh()`；
     - 优先动画化 `transform` / `opacity`，不默认引入 Three.js 或平滑滚动库。
  3. **组件库克制边界**：Motion Primitives 用于克制的 UI 微交互，React Bits 每页最多 1–2 处标志性点缀，统一适配项目 Design System 与 `reduced-motion`。
- **产出**：可运行的生产级页面与 GSAP 动效实现

---

### Stage 5：Visual & Motion QA（真实浏览器验证 + 性能门槛）
- **调用**：使用当前工具可用的真实浏览器或 Playwright。可按需使用 `impeccable` Live Browser 或 `taste-skill` 补查。记录实际运行环境及未能验证的项目，避免重复检查。
- **验收门槛**：
  - **实验室核心指标（Lab）**：`LCP ≤ 2.5s`、`CLS ≤ 0.1`、`INP ≤ 200ms`（**必须明确区分 Lab 实验室数据与 Field/RUM 真实用户数据，不得虚构通过**）。
  - **覆盖矩阵**：`1440px` 桌面端 & `390px` 移动端；每 Scene `0% / 25% / 50% / 75% / 100%` 进度核验；正向/反向/快速/连续滚动；重载、窗口缩放与旋转；资源加载后 `ScrollTrigger.refresh()` 布局校准；`prefers-reduced-motion` 降级；**浏览器性能 Trace/长任务卡顿检查**。
- **产出**：关键进度截图、动态滚动核查与 QA 评分卡

---

### Stage 6：Aesthetic & Animation Review（跨阶段反馈闭环）
- **调用**：`impeccable`（`critique` / `bolder` / `polish` / `audit`）+ `review-animations`（显式直读）
- **执行**：
  - 从视觉原创性、构图层次、排版品质、画面连续性、动效目的与节奏、运动自然度、性能、可访问性 8 维评审。
  - **跨阶段根因回退（禁止仅靠叠加装饰/CSS 微调掩盖缺陷）**：
    - 视觉问题 → 回退 **Stage 2 Art Direction**
    - 素材问题 → 回退 **Stage 2 Visual Asset Direction**
    - 叙事问题 → 回退 **Stage 3 Scroll Storyboard**
    - 动画问题 → 回退 **Stage 4 Motion Engineering**
    - 性能问题 → 回退 **Stage 4 工程优化**
  - 默认至少 **2 轮**有依据的视觉复查（提前达标即止，不做多余改动）。
- **产出**：评审修复记录与最终验收截图

---

## 三、配置文件索引

- Windows 全局入口为 Codex 的 `~/.codex/AGENTS.md` 与 OpenCode 的 `~/.config/opencode/AGENTS.md`。
- WSL 使用各工具对应的全局 `AGENTS.md`，通过挂载路径读取同一份工作流。
- [详细门禁与技术规范](./apple-style-cinematic-frontend-references/specs.md)
- [产物与项目级规则模板](./apple-style-cinematic-frontend-references/templates.md)
