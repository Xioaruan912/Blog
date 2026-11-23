# 苹果工作流（Apple-style Cinematic Frontend Workflow）

> 一套面向 **Apple 官网级产品展示页、新品发布页、创意落地页、滚动叙事（Scrollytelling）与高动效视觉重构** 的分级前端工作流规范。  
> 支持 **Antigravity / Codex / OpenCode / Claude Code** 跨工具统一触发与执行。

---

## 一、触发词与分级路由（Execution Tiers）

当在对话中明确提及 **「苹果工作流」**（或“苹果风工作流” / “Apple工作流” / `apple-cinematic-workflow`），或请求以下类型任务时自动触发：

| 分级 | 典型适用场景 | 执行流水线范围 |
| :--- | :--- | :--- |
| **Light（轻量级）** | 局部视觉润色、微交互升级、单模块动效优化、README 视觉动效重构 | 跳过重型滚动分镜；执行定向 `frontend-design` / `animate` + 真实浏览器双端复验（`1440px` & `390px`）+ `impeccable polish` |
| **Standard（标准级）** | 常规创意落地页、营销页、作品集（非多幕连续滚动叙事） | 精简视觉调研 → 1–2 套视觉方向 → 轻量动效方案 → Hero First 验证 → 真实浏览器 QA + 1–2 轮 `impeccable` 评审 |
| **Cinematic（完整电影级）** | **产品展示官网、新品发布页、Apple 风格演示、多场景滚动叙事（Scrollytelling）** | **执行完整 6 阶段重型工作流**（含视觉原型门禁、强制滚动分镜、Hero First、Core Web Vitals 实验室门槛与跨阶段根因回退） |
| **不触发（排除项）** | 普通后台管理系统、Dashboard、CRUD 表单、纯后端/业务逻辑修改 | 不进入本工作流，回落至常规 `Global AI Frontend Design Workflow` 或直接跳过 |

### 核心优先级与 `taste-skill` 协同边界

1. **单一设计系统原则（Single Design System）**：用户显式需求与项目既有品牌/设计规范拥有最高优先级；全流程所有 Skill 仅围绕**唯一一套确认的 Design System** 协同，严禁多套风格互相打架。
2. **`taste-skill` 协同与冲突规则**：
   - 在 **Stage 1（视觉调研）** 与 **Stage 2（艺术指导与多原型探索）** 正式调用 `taste-skill`（`design-taste-frontend`），汲取其 247 个精选站点的版式构图、视觉参考与素材灵感；Stage 5 可按需作为非重复浏览器补查。
   - **最终视觉拍板权归 `apple-design` 与项目目标**：严禁让 `taste-skill` 的默认房规覆盖已确认的 Design System 或强行限制 Apple 风格动效；若运行环境无法加载 `taste-skill` 脚本，必须如实说明原因并继续，绝不虚报调用。

---

## 二、配套 Skills 矩阵（Stage 0 检查清单）

| 职责模块 | 关联 Skills | 核心作用 |
| :--- | :--- | :--- |
| **核心设计 & 审美审计** | `ui-ux-pro-max`、`frontend-design`、`impeccable` | 设计系统令牌推导、去 AI 塑料感视觉实现、`critique` / `polish` / `audit` 质量闭环 |
| **视觉参考 & 版式灵感** | `taste-skill`（`design-taste-frontend`） | `scripts/draw.mjs` 抽取差异化构图方向、反模板化版式参考 |
| **Apple 流体交互 & 动效编排** | `apple-design`、`choreograph`、`animate`、`prototype`、`review-animations` | WWDC 流体物理弹簧、主次动效编排（Lead / Support / Decoration）、多原型对比与严苛动效审查 |
| **GSAP 滚动动效工程** | `gsap-core`、`gsap-timeline`、`gsap-scrolltrigger`、`gsap-react`、`gsap-performance` | 时间轴编排、`scrub` 连续滚动绑定、`pin` 锁定叙事、`useGSAP()` 生命周期清理与 60fps 合成层优化 |
| **可选克制组件源** | `Motion Primitives`、`React Bits` | 仅限克制微交互或每页 1–2 处标志性点缀，统一适配项目 Design System 与 `prefers-reduced-motion` |

---

## 三、完整 6 阶段流水线（Cinematic Tier）

```text
Stage 1: Visual Research (taste-skill + 2~3 真实标杆站点浏览器拆解)
   ↓  产出: visual-direction.md
Stage 2: Art Direction + Visual Asset Direction + Visual Prototype Gate [硬门禁]
   ↓  产出: 2~3 套真实可渲染原型 (Hero + 核心场景) + 1440px/390px 截图选型
Stage 3: Scroll Storyboard (choreograph 强制分镜，严禁跳过)
   ↓  产出: scroll-storyboard.md + motion-spec.md
Stage 4: Hero First Motion Engineering [硬门禁]
   ↓  产出: 先实现并真实验证 Hero + 1 个代表性滚动场景，通过后再批量开发其余场景
Stage 5: Visual & Motion QA (真实浏览器双端 + 0%/25%/50%/75%/100% + Lab 性能指标)
   ↓  产出: LCP ≤ 2.5s / CLS ≤ 0.1 / INP ≤ 200ms (严分 Lab 与 Field) + Trace 报告
Stage 6: Cross-Stage Aesthetic & Animation Review (impeccable + review-animations ≥ 2 轮)
      产出: 按根因回退至对应阶段修复，拒绝用冗余 CSS/装饰掩盖底层缺陷
```

### Stage 1：Visual Research（视觉调研）
1. 尝试加载 `taste-skill`（`node <skill>/scripts/draw.mjs --options 3`）获取差异化版式构图灵感。
2. 在**真实浏览器**（`/browser` 或 Playwright）中拆解 **2–3 个高水准真实网页**（优先 Apple 产品页及顶级创意站点），记录构图焦点、字号对比、留白呼吸感、镜头推进与滚动节奏。
3. 提炼可迁移设计原则（**严禁直接复制或盗链 Apple 官方图片、商标或专有字体**），输出 `visual-direction.md`。

### Stage 2：Art Direction + Visual Asset Direction + 视觉原型门禁
1. **协同探索 2–3 套差异化视觉方向**：明确视觉主角、画面极性（Obsidian Dark / Titanium Light）、排版比例与情绪氛围。
2. **视觉素材指导（Visual Asset Direction）**：
   - 梳理全页视觉素材清单，审计现有素材分辨率（核心焦点须 `>= 2x` Retina）、光影一致性与背景融合度；
   - 制定原创 SVG / Canvas / 3D 渲染 / 生成式棚拍素材方案；
   - 静态图采用 `AVIF` / `WebP`，首屏 LCP 元素设置 `fetchpriority="high"` 与明确宽高比（防止 CLS）；帧序列仅在硬件旋转/拆解为核心叙事时按需渐进加载。
3. **Visual Prototype Gate（硬门禁）**：
   - 绝不停留于文字描述：必须构建 **2–3 套真实可渲染的视觉原型**（至少覆盖 **Hero + 1 个关键视觉场景**）；
   - 通过真实浏览器渲染并截取 `1440px` 与 `390px` 截图对比；
   - 由 `apple-design` 与项目目标拍板最优方案后，方可进入全页开发。

### Stage 3：Scroll Storyboard（强制滚动分镜，严禁跳过）
调用 `choreograph`，逐幕（Scene）明确：
- 叙事目的、起始帧（`0%`）与结束帧（`100%`）；
- 固定元素（`Pin`）与连续滚动映射元素（`Scrub`）；
- 主角（`Lead`）、辅助（`Support`）、装饰（`Decoration`）与静止（`Static`）元素的出场顺序与重叠关系；
- 桌面端（`1440px`）与移动端（`390px`）差异，以及 `prefers-reduced-motion: reduce` 无障碍降级方案；
- 优先采用 Cinematic Product Reveal、Scroll Scrubbing、Sticky Storytelling、Parallax Depth、Product Close-up；**严禁整页千篇一律泛化淡入（fade-in）**。

### Stage 4：Motion Engineering（Hero First 动效工程）
1. **Hero First 门禁**：先落地 **Hero + 1 个代表性滚动场景**，立即在真实浏览器中检验视觉质感与滚动跟手度；不达标立即回修原型，通过后再推进其余场景。
2. **GSAP + ScrollTrigger 核心守则**：
   - 连续滚动叙事必须绑定真实滚动进度（`scrub`）与 `gsap.timeline()`，**严禁用 `setTimeout` 伪造滚动叙事**；
   - 使用 `gsap.matchMedia()` 隔离桌面端、移动端与 `prefers-reduced-motion: reduce`；
   - React 环境统一使用 `useGSAP()` / `gsap.context()` 卸载清理，并在字体（`document.fonts.ready`）及首屏媒体加载完毕后调用 `ScrollTrigger.refresh()`；
   - 严格保持合成层属性动画（`transform`、`opacity`、受控 `clip-path`），避免触发 Layout Thrashing。

### Stage 5：Visual & Motion QA（真实浏览器验证与性能门槛）
1. **实验室核心性能门槛（Lab Metrics）**：
   - `LCP ≤ 2.5s`
   - `CLS ≤ 0.1`
   - `INP ≤ 200ms`
   - **诚实原则**：必须明确标注测量值为 **Lab（实验室合成环境）**，并与 **Field（真实用户 RUM / CrUX）** 区分，严禁捏造或推断通过。
2. **全矩阵动态核验**：
   - 视口：`1440px`（桌面）与 `390px`（移动）；
   - 每幕进度快照：`0%`、`25%`、`50%`、`75%`、`100%`；
   - 压力测试：正向滚动、反向回滚状态恢复、快速甩动滚动（flick scroll）、连续 scrub、刷新重载、窗口缩放、`prefers-reduced-motion` 模式，以及浏览器 Performance Trace（排查 `>50ms` 长任务与掉帧）。

### Stage 6：Aesthetic & Animation Review（跨阶段根因回退闭环）
调用 `impeccable`（`critique` / `bolder` / `polish` / `audit`）与 `review-animations` 开展不少于 **2 轮**有截图依据的审查。发现问题时必须按根因回退，**严禁靠堆砌渐变、光晕或额外小动画掩盖缺陷**：

| 根因类别 | 回退阶段 | 修复动作 |
| :--- | :--- | :--- |
| **视觉层次 / 构图失衡** | Stage 2: Art Direction | 重调版式比例、明暗极性、字阶对比或视觉锚点 |
| **素材粗糙 / 光影违和** | Stage 2: Visual Asset Direction | 替换低清素材、修正裁切边缘、统一光影与宽高比 |
| **叙事拖沓 / 镜头割裂** | Stage 3: Scroll Storyboard | 调整场景顺序、Pin 驻留时长或文案与产品揭晓节奏 |
| **动效生硬 / 曲线呆板** | Stage 4: Motion Engineering | 修正时间轴偏移、自定义三次贝塞尔/弹簧参数或 `matchMedia` 断点 |
| **掉帧卡顿 / 布局偏移** | Stage 4: Engineering Optimization | 迁移至 GPU 合成属性、锁定媒体尺寸消除 CLS、优化首屏 LCP |

---

## 四、快速复用：一行提示词触发模板

在日常项目中，可直接复制以下指令给 AI 助手：

```text
请使用「苹果工作流」（Apple-style Cinematic Frontend Workflow）重构/设计当前页面（或 README）：
1. 按任务体量自动匹配 Light / Standard / Cinematic 分级；
2. 保持单一 Design System，完成 2 套以上高质感视觉原型并在真实浏览器（1440px & 390px）截图对比选优；
3. 采用高完成度流体动效编排（Web 页面使用 GSAP + ScrollTrigger；GitHub README 使用原生 60fps CSS + SMIL 高动效 SVG 矩阵，兼容 prefers-reduced-motion）；
4. 完成真实浏览器渲染验证及至少 2 轮 impeccable + review-animations 审美与动效精修。
```

---

## 五、本目录配套规范文件

- [`apple-style-cinematic-frontend.md`](./apple-style-cinematic-frontend.md) — 跨工具共享工作流主文件（可直接挂载至 `~/.agents/workflows/`）
- [`apple-cinematic-workflow/SKILL.md`](./apple-cinematic-workflow/SKILL.md) — Skill 标准入口定义
- [`apple-cinematic-workflow/references/specs.md`](./apple-cinematic-workflow/references/specs.md) — 门禁阈值、素材策略与跨阶段回退技术规范
- [`apple-cinematic-workflow/references/templates.md`](./apple-cinematic-workflow/references/templates.md) — `visual-direction.md`、`scroll-storyboard.md`、`motion-spec.md` 与 QA 报告标准模板
