# Traceable Secret Sharing: Strong Security and Efficient Constructions

关键词：门限，追踪

# Abstract

我们先说明场景：

> Alice 使用 SSS 去切分自己的 $s$  
>
> 存入服务器 $i$ ，现在有多个腐化服务器
>
> 协商出售自己的份额 $s_i$ 获利
>
> Alice 如何追踪并且问责

在 2021Crypto 中 Goyal 首次提出 追踪秘密共享 这个概念

基于这个他们的方案，可以证明是某个腐化服务器确实泄露了他们的份额

但是他们的缺点是：

秘密份额是秘密的二次方大小 
他们的追踪算法依赖 Goldreich-Levin decoding

本文工作 会展示新的关于 追踪秘密份额的定义和实际构建

在本文模型中

存在 $f < t$ 个被腐化服务器 其中 $f$ 是腐化个数 $t$ 是门限值

他们会基于他们自己的份额构建出一个重构盒子 $R$  

对于重构盒子 只需要输入额外 $t-f$ 个份额 就可以恢复出 秘密 $s$

我们的目标是 通过对 $R$ 的黑盒访问，从而得到腐化服务器的信息

和 Goyal 不同的是 我们的追踪算法 只需要对 $R$ 的访问即可，而不需要 $R$ 的一些代码信息

后续我们基于两个经典的 SSS 方案构建出对应的追踪算法，并且我们的份额只有秘密的两倍——对于 Goyal 的平方是一个提升

第一个方案是基于拉格朗日插值法的 Shamir SSS

第二个方案是基于超平面的 Blakley‘s SSS

并且我们的方案在第二个方案中效率极高，只需要一次有效的访问即可追踪

# 1 Introduction

SSS Secrrt Sharing 是密码学很重要的组件之一

主要思想就是基于门限值，把秘密 $s$ 切分为多个并且下发给不同的 用户，只有满足了门限值 $t$ 个的份额收集，才允许恢复出 $s$ 否则无法恢复

一个实际应用场景就是在不可信的服务器上存储秘密份额

现在我们需要假设 存在 $t$ 的子集 $f$  共谋出售他们的份额，在这个场景下，我们希望 Alice 可以合法追责

### Traceable Secret Sharing

这个问题首次在 Goyal 提出，并且介绍了 追踪门限这个概念

> 存在 SSS 方案，允许某个用户泄露份额的时候，追踪问责是谁泄露了

在大多数实际 SSS 的应用场景中，秘密份额一般是和服务器捆绑的，也就是我们知道秘密份额的索引 $i$ 就可以知道是哪个服务器拥有，比如：

某个服务器 $i$  他拥有 Shamir SSS $(i,f(i))$ ，我们只需要知道 $i$ 的值就可以知道是哪个服务器了

所以 腐化服务器可能会使用混淆函数，集合共谋服务器的份额并且混淆他们

我们希望 追踪门限方案具有 **可追踪性：**

1.  得到泄露的信息是什么
2.  需要出具证明，确实是这些服务器泄露了信息

这个性质可以看作是一个威慑力，虽然无法阻止泄露，但是服务器可以考虑获利与犯罪之间的权衡

我们不仅需要考虑 服务器腐化的情况，依旧需要考虑 Alice 腐化的情况，这就需要第二个性质 **不可诬陷性**

Alice 不可以产生一个虚假的 Proof，诬告一个无辜服务器泄露信息

在 Goyal 的方案中 设计了一个新的 SSS 方案，满足了 可追踪性和不可诬陷性，但是代价是开销和效率

*   他们的份额非常大，起码是安全参数 $a$  的平方，秘密却只有  $\{0,1\}^a$
*   他们的追踪算法依赖于 Goldreich-Levin decoding，导致效率降低

由于上述问题，导致追踪门限算法在实际情况下很难落地

并且 Goyal 可以看作是专门设计的门限方案，和 Shamir SSS 与 Blakley’s SSS 有很大的不同

无法直接从信任 SSS 的用户迁移到可追踪方案

## 1.1 Our results

本文中 我们基于 Shamir SSS 与 Blakley’s SSS  构建出非常高效的可追踪门限

具体来说 本文具有下面的贡献：

*   对于追踪门限给出了新的安全定义
*   展示了一个实际的追踪算法基于 Shamir
*   给出了一个变种的 Blakley 方案并且给出高效的追踪程序

下面我们会一个一个展开说明：

### A stronger security notion

我们首先需要回顾下前人的安全定义

下面说明 Goyal 的模型：

> 存在 子集 $I \in [n]$  并且泄露 $f_I(sh_I)$  
>
> 其中 $f$ 是子集协商的混淆函数
>
> $sh_I$ 是子集内服务器的份额整合起来的
>
> 此时如果 $U_{i \in [k]} I_k \ge t$  那么可以合法恢复，也就是如果得到了大于等于门限值的 份额，就可以得到秘密 $s$  

在上述安全场景下 他们的追踪算法需要获得一些信息才可以追踪 至少一位腐化服务器，并且给出 Proof：

*   需要给定所有的处理后的信息 $f_{I_i}(sh_{I_i})$
*   需要给定 混淆函数 的一些描述  $f_{I_i}$

由于上述要求，导致 Goyal 方案其实很难落地

我们会展示一个本文的模型，只需要很少的信息，就可以进行追踪：

> 给定一个子集 $I$ 其中包含 $f <t$ 个服务器，他们共谋输出一个重构盒子 $R$  用于出售
>
> 这个重构盒子 是黑盒，任何人不知道内部执行代码细节
>
> 腐化服务器把自己的份额，硬编码在重构盒子内部
>
> $R$ 接受外部 $t-f$ 个份额作为参数，并且输出 秘密 $s$

本文的追踪算法 只需要可以对 $R$ 进行输入并且得到输出 就可以实现追踪

但是请注意 如果 $f \ge t$ 本文的方案就无法实现，因为腐化服务器可以直接生成秘密份额 $s$ 并且出售，这样就会导致无法追踪

我们认为本文的模型具有多个优势：

1.  腐化服务器会预先共谋并且产生一些混淆函数处理他们的份额，本文的设立不需要收集任何关于预处理函数的信息，在实际情况中更容易落地
2.  对于 Goyal 的方案，如果把那些信息交给本文方案，这里需要说明的是 对于 Goyal 重构盒子 $R$  可以不输出确切的秘密 $s$  ，但是本文需要

我们还展示了一个通用构造，可以应用在任何秘密共享方案中，但是其存在三个问题

第一个是 追踪者 的 追踪密钥 $tk$ 可以直接恢复出秘密 $s$ ，引入了不确定，并且违背了秘密共享的性质

第二个是 我们要求重构盒子对于正确输入应该每次都正确输出

第三个是 此方案不满足 不可诬陷性

### Tracing leaks in Shamir secret sharing

这里我们会简单说明下 对于 Shamir SSS 我们是如何设计的思想过程

Shamir 使用的是 $T of N$ 门限

基于 $t$ 个点恢复 $t-1$ 阶多项式的原理

假设 $R$ 是一个完美重构盒子 并且硬编码了 $f=t-1$ 个份额在内部

只需要额外输入一个合法份额 $(x^*,y^*)$ 就可以高概率恢复成功 $s$

我们的追踪算法依托于 拉格朗日插值法的代数结构

我们可以观察到 对于 $R$ 的输入 $x^*,y^*$  

我们可以完全将 $y^*$ 替换为以 $x^*$ 的某个多项式的倒数

并且这个多项式的两个根 就是在 $R$ 中硬编码的 $x$ 值

由此我们可以基于设计不同的输入，获得到不同输出，从而固定至少一位腐化服务器

但是如果 $R$ 不是完美的 我们这里还会定义一个 误差 $ε$

我们需要使用算法 来获得一些内容，这里后续会说明

### Tracing leaks in Blakley secret sharing

如果我们使用 Blakley 的 SSS，那么本文的方案就会非常高效

Blakley 使用的是 $T of N$ 门限

基于线性无关的超平面 $H_i$ 可以在空间中确定一个向量的原理

超平面可以理解为比当前空间维度少一维的空间，实际上就是对应一个线性方程

这个向量的首个元素就是我们的秘密 $s$

现在我们的 $R$ 内部硬编码了 $f=t-1$ 个超平面方程，并且输出不再是秘密，而是向量 $x$ (首个元素是秘密)

现在追踪者自己构造一些超平面作为 $R$ 输入

由于不是原始 SSS 的超平面，所以输出的是随机的 $r$ 而不是我们目标 $s$

但是由于超平面的性质，**这个向量一定出现在所有相交的超平面上**

所以我们起码可以确定 $r$ 出现在腐化服务器的超平面上

如果我们的有限域不断增大，这样就可以把诬陷诚实服务器的概率降低，直到只需要一次交互即可确定腐化服务器身份

但是上述内容依赖于 $R$ 输出的是向量而不是秘密 $s$  如果输出的是秘密 那么就失效

针对这个内容我们后续会进行说明如何解决

### Future work

目前是针对 两个大量部署的 SSS 方案构建出的可追踪，所以以后工作可以针对不同的 SSS 看看如何进行有效追踪

## 1.2 Additional Related Work

在 Goyal 介绍追踪门限之前，在加密方案 Chor 就提出过追踪者追踪加密方案

在那个方案中，一个可信机构提出一个加密密钥和 $n$ 个解密密钥

如果腐化的接收者聚集并且产生一个解密盒子 $D$ 可以解密密文，方案要求至少可以追踪到一个腐化接收者的身份

并且这个方向已经发展了许多年，但是这里大多数都建立在私有的线性广播加密上或者带有指纹编码上

本文方向的追踪门限和这些方案具有完全不同的内容，但是不妨碍我们后续发展可以从这些文章中学习到先进技术

并且我们还需要考虑到 腐化追踪者诬陷诚信服务器的问题

在最近 Bellare  提出了一个新的 SSS 方案，叫做 adeptSS 在接受错误的份额的时候会报错，一个未来工作就可以考虑是否可以在这种 SSS 上进行追踪

## 1.3 Notation And Basic Definitions

为了开展下面的内容 这里我们说一些数学相关概念和内容

*   对于整数 $n \in N$   我们使用 $[n]$  表示集合 $\{1,….,n\}$

*   对于分布  $X$  我们使用  $x \leftarrow \$X$  表示从 $X$  中随机采样

*   对于集合 $X$  我们使用  $x \leftarrow\$X$   表示从 $X$  中随机采样

*   对于具有相同区域的两个分布 $X,Y$ 我们使用 $SD(X,Y)$ 表示统计距离 ![\< img alt = "" width = "915" height = "58" data-attachment-key = "AWF7B5GQ" src = "attachments/AWF7B5GQ.png" ztype = "zimage" > | 915](https://raw.githubusercontent.com/Xioaruan912/pic/main/20261224095539834.png)

# 2 Traceable Secret Sharing

这里开始我们会介绍 TTSS 的密码原语，相关性质 和一些基础概念

我们的 TTSS 会从 Goyal 起步，并且增加一些内容

## 2.1 Syntax and Correctness

我们一般使用

$TTSS=(Share,Rec,Trace,Verify)$

表示一个 追踪门限方案

其中 $Share,Rec$ 一般是原始 SSS 方案的架构

我们修改了表示的方法，并且使用的是对称份额分发协议

对于以前的方案是 给定一个 秘密 $s$ 直接产生 $n$ 个份额

对称份额分发 是执行一次 $Share$ 只会产生一个份额，这里会产生一个问题，我们需要份额之间进行联系，所以我们需要确保多项式是一个，所以我们会使用一个 相关性字符串 $p$ 去约束，一般是表示多项式的系数

只要确定下 $p$ 执行多次都是基于一个多项式产生份额，这样可以确保 SSS 正确恢复

### TTSS 的密码原语

*   $Share(1^λ,s,n,t,p)\rightarrow (sh_i,tk_i,vk_i)$ 对于原始秘密共享算法进行一些修改，这里修改为对称份额分发，所以每次是针对一个用户产生

    *   输入：安全参数 秘密 $s$  用户总数 $n$  门限值 $t$
    *   输出：本次调用用户的 秘密份额 $sh_i$   追踪密钥组件 $tk_i$  验证密钥组件 $vk_i$

*   $Rec(\{sh_{i_1},….,sh_{i_t}\}) \rightarrow s$ 这里接受满足门限个的份额，从而成功重构出秘密

*   $Trace^R (tk,1^{1/δ}) \rightarrow (I,\pi)$ 追踪者 授权访问 重构盒子 $R$

    *   输入：追踪密钥 $tk$  误差参数 $δ$
    *   输出：腐化服务器身份集合  $I$  对于这些腐化的证明  $\pi$

*   $Verify(vk,I,\pi) \rightarrow b$ 基于受到的 集合和 Proof，通过 $vk$ 进行验证，确实被腐化输出 1 否则 0

下面我们需要说明的是正确性

![\< img alt = "" width = "1909" height = "445" data-attachment-key = "CF9DUQT9" src = "attachments/CF9DUQT9.png" ztype = "zimage" > | 1909](https://raw.githubusercontent.com/Xioaruan912/pic/main/20261224095539835.png)

对于任意的 秘密 $Rec$ 都可以正确恢复

## 2.2 Security

下面我们需要专门对安全性进行一些说明

包含 保密性 可追踪性 和 不可诬陷性

首先是对这些性质的定义

### 保密性

![\< img alt = "" width = "1909" height = "558" data-attachment-key = "HNJPMTZQ" src = "attachments/HNJPMTZQ.png" ztype = "zimage" > | 1909](https://raw.githubusercontent.com/Xioaruan912/pic/main/20261224095539836.png)

需要说明的是 对于两组不同秘密 $s,s'$

任意 PPT 多项式算法 $D$ 如果只获得 $t-1$ 个份额的话 都无法区分到底是 $s$ 还是 $s'$

上述通过不可区分性 确保了 敌手在 只有 $t-1$ 份额的情况下 的保密性

下面我们需要说明 追踪密钥 $t k$  的泄露不会帮助恢复秘密 $s$ ——追踪保密性

### 追踪保密性

![\< img alt = "" width = "1892" height = "555" data-attachment-key = "HFZ5UJ95" src = "attachments/HFZ5UJ95.png" ztype = "zimage" > | 1892](https://raw.githubusercontent.com/Xioaruan912/pic/main/20261224095539837.png)

在保密性的 $t-1$ 份额的基础上增加了 对应的追踪密钥的输入 $tk$

要求 PPT 多项式获得了这些信息后依旧保证不可区分

### 可追踪性

这里是追踪门限的基本性质，需要保证可以追踪

我们会使用一个实验来说明某个算法具有该性质

*   秘密 $s^*$  并且构建出份额 $sh_1,…,sh_n$
*   $R$  是一个好的重构盒子，总是以高概率输出 $s^*$  ，并且内部硬编码了  $f$  个份额
*   $R(sh'_1,…,sh'_{t-f})$  表示 输入诚实服务器的份额，并且输出结果是  $s^*$

首先我们需要定义出什么是好的重构盒子

![\< img alt = "" width = "1908" height = "406" data-attachment-key = "8SHYNIZQ" src = "attachments/8SHYNIZQ.png" ztype = "zimage" > | 1908](https://raw.githubusercontent.com/Xioaruan912/pic/main/20261224095539838.png)

其实这里就是说 $R$ 在收到 **合法份额** 的时候总是以高概率正确输出 秘密 $s^*$

**请注意 这里说明是合法份额**

下面我们定义一个 **可追踪实验**

![\< img alt = "" width = "1628" height = "732" data-attachment-key = "BZGAZSXY" src = "attachments/BZGAZSXY.png" ztype = "zimage" > | 1628](https://raw.githubusercontent.com/Xioaruan912/pic/main/20261224095539839.png)

第一个步骤可以发现后面是没有用的 可以看作是一个冗余，不需要理解

第二个步骤的 $state$ 可以看作敌手保存的内部状态

需要说明的是 $p$ 是随机选择的参数，主要是约束多项式的系数

可以发现上述实验正确输出 $1$ 的情况只有

**敌手成功构造 good box 并且逃脱**

因为如果 $Trace$ 输出的是正确的 $I$ 实验输出的是 $0$

下面基于上述实验，我们可以给出可追踪性的定义

![\< img alt = "Definition 5 完整定义" width = "1724" height = "420" data-attachment-key = "9QBLYPLZ" src = "attachments/9QBLYPLZ.png" ztype = "zimage" > | 1724](https://raw.githubusercontent.com/Xioaruan912/pic/main/20261224095539840.png)

我们通过三个部分理解

*   $\Pr[\mathsf{ExpTrace}=1]$  说明的是上述实验正确输出 $1$  的概率 也就是之前说的 敌手正确逃脱并且成功构建出好的 Box
*   $\epsilon$   使用一个概率表达不同敌手的攻击能力，可以理解为是一个合理误差
*   $\frac{1}{|\mathcal{SCRT}_\lambda|}$   这里表明的是 随机从秘密空间   $SCRT_\lambda$  选择的一个的概率

主要说明的是

防止的不是敌手偶然猜中秘密，而是敌手 $A$ **利用腐化服务器的份额构造出具有实际重构能力、却无法被正确追踪的 R 的优势是可忽略的**

这里需要解释下 为什么要减去 随机选择的概率

我们希望敌手构建的 $R$  排除 平凡攻击——也就是随机输出一个 $s$ 应对

这样就是完全忽略了 份额 $sh_i$ 只是随机输出一个秘密 $s$ 脱离了我们需要的内容

### 不可诬陷性

下面我们需要说明 腐化追踪者不可以诬陷一个诚实服务器泄露了份额

依旧使用一个诬陷实验说明

![\< img alt = "" width = "1320" height = "607" data-attachment-key = "8L34V9TT" src = "attachments/8L34V9TT.png" ztype = "zimage" > | 1320](https://raw.githubusercontent.com/Xioaruan912/pic/main/20261224095539841.png)

基于上述实验 敌手 A 运行实验输出 1 的情况是 成功伪造出 诬陷子集 $I^*,\pi$ 并且通过验证程序 $Verify$ 的验证

基于上述实验 说明不可诬陷性

![\< img alt = "" width = "1899" height = "308" data-attachment-key = "IYG3V9MB" src = "attachments/IYG3V9MB.png" ztype = "zimage" > | 1899](https://raw.githubusercontent.com/Xioaruan912/pic/main/20261224095539842.png)

也就是方案需要满足，任意多项式概率敌手不可以以不可忽略概率让上述实验成功输出 1

### 和 Goyal 方案的比较

我们说过 我们的原语和性质是基于 Goyal 的，但是也增加了一些修改

我们要求追踪者得到更少的信息，并且增加了更强的安全

在 Goyal 方案中，追踪者需要收集所有的泄露消息 $f_i(sh_i)$ 对于份额混淆函数的 信息 和访问 $R$ 的权力

但是本文实验中，我们只需要 访问 $R$ 的权限即可

但是 Goyal 方案对于 $R$ 只需要输出 平凡消息

本文方案要求输出完整的秘密 $s^*$

在技术层面，Goyal 可以看作是一个分布式并且具有交互的 SSS 协议

他是基于一个处理者和 $n$ 个秘密份额持有者，每次分发都是处理者和份额持有者进行一次 Secure Two-Party Computation

由于使用的是对称份额分发，所以需要执行 $n$  次两方计算协议

*   **分布式**：份额生成过程由多个参与方共同完成，而不是由 Dealer 独立计算
*   **交互式**：Dealer 与份额持有者需要交换协议消息，共同完成计算

本文使用的是一个静态的，集中的 SSS

Dealer 独立执行 $Share$  得到下属内容

$$
\begin{cases}
sh_i & \text{秘密份额}\\
tk_i & \text{追踪密钥组件}\\
vk_i & \text{验证密钥组件}
\end{cases}
$$

服务器只需要接受即可 所以是静态 集中的，因为是 Dealer 自己完成

但是我们可以使用

通用安全多方计算 MPC 转化到分布式协议

# 3 A Useful Fact About Good Reconstruction Boxes

上面我们说明了 我们基于 Goyal 修改后的 追踪门限原语，但是有一个核心问题，他不够通用

这里我们需要介绍一个通用可追踪 Universal Traceability

在开始之前 通用可追踪性要求基于通用重构盒子

他和之前不同的是 **即使接收到随机份额，也可以重构为一个随机秘密**

下面我们需要开始定义这个 好的通用重构盒子

### Universally-good reconstruction boxes

开始之前我们介绍，由于他要求输入的可以是随机字符串，所以我们 原本约束唯一多项式的 $p$ 不应该设立了

下面我们使用到是一组相关性字符串 $C\subseteq\{0,1\}^{\kappa}$

这里的 $k$ 表示 所有可能的相关性字符串

后续我们使用这一组 进行生成

$sh \leftarrow SH_{\lambda,n,t}(C)$  

可以分为三步

1.  $ s \leftarrow\mathcal{SCRT}_\lambda$  从秘密空间中随机选择一个秘密
2.  $\rho\leftarrow C$  从相关字符串子集中随机选择一个相关字符串
3.  调用 $Share$  生成一个份额

这里的目的可以理解为 采样随机份额

![\< img alt = "" width = "1712" height = "404" data-attachment-key = "9Z2IJV6L" src = "attachments/9Z2IJV6L.png" ztype = "zimage" > | 1712](https://raw.githubusercontent.com/Xioaruan912/pic/main/20261224095539843.png)

这里给出 好的通用重构盒子的定义

这里的意思其实就是 如果重构盒子从随机采样得到的份额输入输出的结果 和从随机采样得到的份额输入 Rec 的结果 具有相同拿到高概率

那么就说明我们的通用重构盒子是好的

简单来说 **按照指定的随机分布生成，表现出来的至少和 $Rec$ 算法一样的结果**

下面我们可以使用这个盒子去定义出通用追踪性

现在我们再使用 $Γ$ 作为 **对整个相关性字符串空间的一种划分**

$\Gamma=\{C_1,C_2,\ldots,C_m\}$

1.  **完整覆盖：**&#x6240; 有子集的 ∪ 覆盖完整相关性字符串空间
2.  **互不相交**：每个子集不存在重复 相关性字符串

我们使用 $C_i = \Gamma(p)$ 表示 $p$ 在 子集 $C_i$ 中

下面我们会修改一个 通用追踪实验

![\< img alt = "" width = "1244" height = "674" data-attachment-key = "6S2YFREM" src = "attachments/6S2YFREM.png" ztype = "zimage" > | 1244](https://raw.githubusercontent.com/Xioaruan912/pic/main/20261224095539844.png)

我们可以发现在开始 依旧随机固定下 $p$

其实这里变化的 地方就是 $R$  变为了通用重构盒子

现在的实验要求 R 在指定的随机份额分布下，具有与标准 Rec 算法一致的重构能力

基于上述实验我们说明

### 通用可追踪性

![\< img alt = "" width = "1771" height = "410" data-attachment-key = "FW68UF3A" src = "attachments/FW68UF3A.png" ztype = "zimage" > | 1771](https://raw.githubusercontent.com/Xioaruan912/pic/main/20261224095539845.png)

定义如上，可以发现和可追踪性非常类似

并且依旧排除了 $R$ 平凡攻击的可能

如果敌手 A 在实验中输出结果为 $1$ 的概率可忽略，那么方案就是 通用可追踪的

### 双向 SSS

为了把 通用可追踪和可追踪联系起来

会定义出一个追踪门限的子方案，我们叫做双向方案

![\< img alt = "" width = "1741" height = "532" data-attachment-key = "64SIKJKF" src = "attachments/64SIKJKF.png" ztype = "zimage" > | 1741](https://raw.githubusercontent.com/Xioaruan912/pic/main/20261224095539847.png)

如果这个方案基于通用和标准的可追踪是不可区分的那么就说这个方案是双向的方案

下面的公式是把 标准和通用联系起来

![\< img alt = "" width = "1720" height = "488" data-attachment-key = "AQAVK6Z4" src = "attachments/AQAVK6Z4.png" ztype = "zimage" > | 1720](https://raw.githubusercontent.com/Xioaruan912/pic/main/20261224095539848.png)

# 3 A Scheme Based on Shamir Secret Sharing

这里进入 本文对于 Shamir 的方案

对于 Shmair SSS 不再说明 就是基于拉格朗日插值法 和 多项式进行的秘密共享和恢复

我们聚焦于可追踪的 Shamir SSS

我们会首先说明一个不满足不可诬陷性的方案，然后说明一个完整方案

## 3.1 Overview of our scheme

我们其实 知道 SSS 的秘密点 $x$ 和 服务器身份 $i$ 是对应的 我们只需要知道 是哪个点即可输出服务器身份，但是我们需要注意的是 **我们知道 敌手也知道**

所以敌手可以依据得到的信息，做出错误应答或者拒绝应答 以达到防止追踪的方法

并且论文给出了一个 回答的概率上界（也就是 $R$ **单次查询获得非&#x20;** $\bot$ **响应的概率**）

$$
Q\cdot\frac{\binom{n-(t-f)}{f}}{\binom nf}
$$

**追踪者不知道到底腐化了哪些服务器**

简短解释下上述概率 上述括号为

组合数：$\binom nf=C_n^f=\frac{n!}{f!(n-f)!}$

$Q$ 是追踪者进行查询的次数

$n$ 是用户总数

$f$ 是被敌手腐化的服务器数量

所以这里的概率意思是：

> 追踪者给定 $t-f$ 个份额恰好不包含任何腐化服务器份额的概率

为了避免这个问题，我们希望 构建一个变种 SSS 让他的 $x_i$ 随机从有限域中采样得到

这样 服务器和对应的 $x_i$ 不再具有对应关系 $R$ 也不可以依据得到的份额进行任何拒绝操作

这里可以使用拒绝采样的采样方法进行

### Tracing via polynomial interpolation and factorization

这里进入追踪的细节，主要使用的是 多项式插值法本身以及因式分解进行正确采样

下面考虑的是 完美重构盒子 $R$ ，得到输入并且正确输出 $s$ ，这个 $s$ 在多项式 $q$ 中正好是 $q(0)$

我们现在考虑 $t-1$ 个服务器被腐化 $(x_i,y_i=q(x_i))$ ，追踪者提交 一个 $(x_t,y_t)$ 即可得到正确的秘密

由于得到了 $t$ 个份额，那么 $R$ 执行标准 SSS 重构即可恢复 $s$

$$
s =\sum_{i\in [t]}
\left(
\prod_{k\in [t]\setminus\{i\}}
\frac{x_k}{x_k-x_i}
\right)y_i
$$

我们可以对上述公式拆分，可以简单看作是下面：

$$
s = A(x_t)+B(x_t)y_t
$$

前面可以看作是 腐化贡献，后面是外部输入贡献，可以发现 上述简化公式把 $y_t$ 独立出来了，以便后续追踪

$$
\begin{aligned}
s ={}&
\underbrace{
\sum_{i\in [t-1]}
\left(
\prod_{k\in [t]\setminus\{i\}}
\frac{x_k}{x_k-x_i}
\right)y_i
}_{\text{内部腐化份额的贡献}}\\[8pt]
&+
\underbrace{
\left(
\prod_{k\in [t-1]}
\frac{x_k}{x_k-x_t}
\right)y_t
}_{\text{外部输入份额的贡献}}
\end{aligned}
$$

下面我们继续构造输入 $(x_t,y_t+1)$ 由于我们输入的是错误的，所以会得到一个错误的秘密 $s'$

$$
\begin{aligned}
s'={}&
\underbrace{
\sum_{i\in [t-1]}
\left(
\prod_{k\in [t]\setminus\{i\}}
\frac{x_k}{x_k-x_i}
\right)y_i
}_{\text{内部腐化份额的贡献}}\\[8pt]
&+
\underbrace{
\left(
\prod_{k\in [t-1]}
\frac{x_k}{x_k-x_t}
\right)(y_t+1)
}_{\text{外部输入份额的贡献}}
\end{aligned}
$$

通过简单构造上述 减法可以得到

$$
\prod_{k\in [t-1]}
\frac{x_k-x_t}{x_k}
=(s'-s)^{-1}
$$

可以发现其中我们知道了 除了 $x_k$ 以外的所有内容 ，我们可以简化为：

$$
h(X)=\prod_{k\in [t-1]}\frac{x_k-X}{x_k}
$$

可以发现 对于上述内容， $h$ 的根正好都是腐化服务器对应的 $x_i$

追踪核心思想：

我们虽然不知道 现在的 $h$ 多项式，但是我们可以基于构造 $t-1$ 个不同的 $x_t$ 作为输入，最终可以得到 横坐标完全不同的 $t$ 个点，基于拉格朗日插值法，可以唯一恢复出 目标 $h$ 得到多项式后，计算所有的根，就是对应的所有腐化服务器 $x_i$

### Sharing and reconstruction

核心思想就结束了，现在我们给出算法 Share 和 Reconstruction，并且需要说明下面给出的内容不满足 不可诬陷性

首先是 Share 接受安全参数，秘密和门限信息，输出 $(sh,tk,vk)$

![\< img alt = "" width = "1874" height = "839" data-attachment-key = "UHJYDYMT" src = "attachments/UHJYDYMT.png" ztype = "zimage" > | 1874](https://raw.githubusercontent.com/Xioaruan912/pic/main/20261224095539849.png)

可以发现这里的 $p$ 就是对应 SSS 多项式的系数，基于 随机选择的点进行输出，下面是 $Rec$ 可以看作是标准 SSS 算法

![\< img alt = "" width = "1482" height = "263" data-attachment-key = "MBWFYPNL" src = "attachments/MBWFYPNL.png" ztype = "zimage" > | 1482](https://raw.githubusercontent.com/Xioaruan912/pic/main/20261224095539850.png)

下面我们需要讨论追踪算法，但是需要一个新的内容

## 3.2 Tracing Imperfect Reconstruction Boxes

对于追踪算法，我们其实已经知道了核心过程是什么样子，但是我们不可以基于上述核心过程进行，上述核心过程的 $R$ 永远会输出 秘密，也就是说他是个 **完美的重构盒子**

但是对于不完美——可能输出 终止或者错误信息 那么他输出正确的秘密 只可以看作是一个不可忽略概率罢了

所以如果直接使用上述 **不同输入的拉格朗日插值法进行追踪**，那么我们一定会失败，为了解决这个问题，我们需要使用算法进行

我们在算法层面可以发现 **使用包含错误求值点的数据进行标准多项式插值&#x20;**&#x53EF; 以转化为  **Reed-Solomon 码（RS 码）的列表译码问题**

这里其实是计算机上的一个困难问题，定义如下：

![\< img alt = "" width = "1530" height = "256" data-attachment-key = "TGT8YQSS" src = "attachments/TGT8YQSS.png" ztype = "zimage" > | 1530](https://raw.githubusercontent.com/Xioaruan912/pic/main/20261224095539851.png)

简单来说 给定多项式次数上界 $k$

并且给你 $N$ 个可能包含错误的求值点

$C$ 个 **至少需要匹配的求值点数量**

你要保证找出一组多项式经过这 $C$ 个点

可以发现 我们通过问询 $R$ 可以得到 $N$ 个点，但是我们需要恢复 $h$  

由于 $R$ 的回答不一定正确，所以我们可以使用 RS 算法，得到一组 可选多项式

这里具体算法我们不展开 说明下即可 只要是任何可以解决 RS 问题的 算法都可以使用，本文使用 Guruswami-Sudan

![\< img alt = "" width = "1514" height = "152" data-attachment-key = "8L6VB5KN" src = "attachments/8L6VB5KN.png" ztype = "zimage" > | 1514](https://raw.githubusercontent.com/Xioaruan912/pic/main/20261224095539852.png)

1.  追踪者执行追踪核心思想得到 $N$  个点
2.  追踪者设立  $C$  说明  **最低匹配求值点数量**，也就是后续输出的多项式起码要有这么多在上
3.  追踪者执行 算法得到一组  $h$

到这里 我们起码得到了 一组可能的多项式

### The tracing algorithm

完整追踪方案 包含一组预估的 多项式 $h$

我们直接替换追踪插值法恢复 $h$ 为 RS 问题算法

然后使用因式分解 对可选多项式 $h$ 每个都进行，对于每个多项式，我们都检查他的根是否是正确的 $x_i$ ——使用 $tk_i$

最终 我们会以高概率确定唯一 $h$ 得到腐化服务器多项式

到这里完整追踪算法思想结束

![\< img alt = "" width = "1524" height = "681" data-attachment-key = "CYLNU68D" src = "attachments/CYLNU68D.png" ztype = "zimage" > | 1524](https://raw.githubusercontent.com/Xioaruan912/pic/main/20261224095539853.png)

1.  $tk$  为  $q $  所有的分发点
2.  追踪者通过多次查询  $R$  ，获得  $N$   个关于目标多项式  $h(X)$  的求值点（具体细节不展开了）可以发现这里输入的都是随机份额
3.  执行 RS 解决算法 得到一组候选多项式  $h$
4.  对每个多项式 通过因式分解得到所有的根，检查所有多项式的所有根是否都在  $tk$  中，如果有不在的就移除
5.  选择第一个作为我们的腐化多项式，通过 $tk$   让腐化根和服务器 ID 联系，出局证明

很多细节内容没有展开，下面我们需要关注为什么 我们选择第一个作为我们的腐化多项式——基于下面证明可以说 只有一个多项式会高概率留下

![\< img alt = "" width = "1502" height = "439" data-attachment-key = "RR3IDR5K" src = "attachments/RR3IDR5K.png" ztype = "zimage" > | 1502](https://raw.githubusercontent.com/Xioaruan912/pic/main/20261224095539854.png)

这里说明的是 对于任意敌手腐化，他成功逃脱的概率具有上界——**破坏通用可追踪性的概率**

下面我们需要证明的是两个内容

1.  证明真实多项式  $h^*(X)$  以高概率进入候选列表  $ \mathcal H$
2.  证明错误候选多项式以高概率被筛选掉

由于下属概率论内容过多并且杂 这里不进入展开了

## Learning f

之前的追踪算法为

$$
\operatorname{Trace}^{R}(tk, f,1^{1/\epsilon})
$$

可以发现需要输入 被腐化服务器个数

这里是针对 追踪者不知道 被腐化的个数怎么办

我们可以简单使用 **从最大的可能腐化数量开始，逐渐递减尝试**

$t-1,t-2$ 进行不断学习 直到达到本次的 $f$

从大到小是因为 如果我们大于真实腐化的输出，说明里面一定包含一个诚实服务器

但是 之前的定理我们说明过了  **错误候选多项式的根碰巧对应诚实服务器的概率很小**

所以很低的概率才会包含

## 3.3 Adding Non-Imputability

上述 方案 不提供不可诬陷性

下面我们会说明一个完整的 TS 方案 提供

由于之前提供给追踪者的信息过强

$tk=x_1,….,x_i$

于是被腐化的追踪者 可以依据 $tk$ 随意指控

所以本方案我们需要找到一个 实现隐藏起来的 $x_i$ 但是追踪者追踪后又可以实现关联的方法

本方案使用一个单向函数 追踪者只直到单向函数的输出值 而不知道原始 $x_i$

对于最后 通过 RS 得到目标根后，计算单向函数比较值即可，只需要针对上述方案进行一些修改即可

1.  修改 Share 的 $tk=vk=u=F(x)$   而不是直接写入  $x_i$
2.  追踪算法按照以前的过程计算出 H 对于最后下证明的时候，计算出根然后计算 F 即可比较

这样就可以实现不可诬陷性，因为追踪者的能力受到了约束

![\< img alt = "" width = "1531" height = "266" data-attachment-key = "M9RBE94Y" src = "attachments/M9RBE94Y.png" ztype = "zimage" > | 1531](https://raw.githubusercontent.com/Xioaruan912/pic/main/20261224095539855.png)

这里是在说明 如果存在敌手能够成功诬陷诚实服务器，那么就可以利用该敌手破坏单向函数 $F$ 的单向性

# 4 A Scheme Based on Blakley Secret Sharing

下面进入超平面版本的 SS 这里说明如何追踪变种的 Blakley 秘密方案 首先会说明对原始方案的扩展，然后说明基于扩展版本的变种

首先说明 Blakley 的 SS 方案是什么

在 Blakley 中 秘密被编码在 有限域中的一个 点的坐标中，处理者会选择 **门限维度 $t$ 的有限域中随机点 $x$**

让他的第一个坐标设立为 秘密 $s $

$$
\mathbf x =
(\underbrace{s}_{1\text{ 维秘密}},
\underbrace{x_2,\ldots, x_t}_{t-1\text{ 维随机值}})
\in\mathbb F_p^t
$$

对于秘密份额持有者，会持有一个经过 $x$ 的超平面

只要你的有限域够大，那么 $t$ 个 超平面会以高概率交于一个点，于是就可以恢复出 秘密向量 $x$

我们可以构造 $n$ 个超平面，分发给不同用户

从而实现了 $T of N$

对安全来说，任意 $k$ 个超平面相交 会构建出 $t-k$ 子空间，对于简单说明，我们假设这个子空间维度为 1

也就是存在一个有限域上的直线，排除垂直于 $x$ 轴，那么每个点都具有不同的横坐标

也就是说，没有揭示任何关于秘密坐标的横坐标信息

对于构建追踪，我们需要把 秘密 $s$ 编码为 门限有限域中的一个完整的点 ——也就是 $t$ 维度全是秘密

幼稚的想法是把秘密作为所有超平面的交集点（从一个坐标变为一个向量）$ \mathbf x=\mathbf s=(s_1,\ldots,s_t)$

可以发现是完全不安全的

即使不是将全部坐标作为秘密，而是仅将前 $k$ 个坐标作为秘密

$$
\mathbf x =(\underbrace{s_1,\ldots, s_k}_{秘密},
\underbrace{x_{k+1},\ldots, x_t}_{随机量})
$$

那么获得 $t-k+1$  个线性独立的超平面，就会泄露秘密的信息

### Our extended Blakley scheme

我们需要满足：

1.  秘密设计为是  $t$  维的
2.  少于  $t$   个份额不能泄露秘密的信息

我们不会使用前面的 方法进行，而是使用 更多的随机技术，把秘密分散到交点 $x$ 的多个坐标中

假设我们需要把秘密为 $\mathbf s=(s_1,\ldots,s_t)\in\mathbb F_p^t$

下面我们把其随机切分出 $t$ 个向量 $r_1,….,r_t$

$r_i$ 就是随机向量，并且 满足 $r_1+r_2+….+r_t=s$

下面对所有的向量都生成 $n$ 个超平面 这样就会有 $tn$ 个

下面 $n$ 个服务器各自获得 $r_i$ 的 $t$ 个超平面

进行秘密恢复的话 只需要让 $t$ 个服务器，各自恢复出对应的 随机向量，然后计算 $r_1+r_2+….+r_t=s$

对于安全方面，我们考虑敌手获得了  $t-1$ 个腐化服务器的份额 那么敌手就拥有 $t(t-1)=t^2-t$ 个超平面

那么对于剩下的超平面数量为 $t^2-(t^2-t)=t$ 个

说明依旧存在 $t$ 个随机超平面 用于隐藏信息

假设敌手 认为 $s^*$ 为秘密 并且只得到了 $t-1$ 份额

如果这个是真实秘密 那么就需要满足：

$$
\begin{cases}
r_{1,1}+r_{2,1}+r_{3,1}= s^*_1\\
r_{1,2}+r_{2,2}+r_{3,2}= s^*_2\\
r_{1,3}+r_{2,3}+r_{3,3}= s^*_3\\
....
\end{cases}
$$

那么现在 由于秘密的维度是 $t$ 所以存在 $t$ 个这种方程

于是敌手即使猜测出 秘密，也不可以基于自己手上的内容判断到底是不是 秘密 $s$

基于上述内容 保证了 敌手得到 $t-1$ 个超平面 依旧无法得到秘密

我们把上述方案叫做 $Blakley+$

![\< img alt = "" width = "1477" height = "333" data-attachment-key = "928AFSP2" src = "attachments/928AFSP2.png" ztype = "zimage" > | 1477](https://raw.githubusercontent.com/Xioaruan912/pic/main/20261224095539856.png)

对于 Share 可以发现

$p$ 解析出 $t-1$ 个随机向量 $r_i$

基于这个得到了 $r_1$  ，保证了 $s=r_1+....+r_t$

下面超平面我们使用一个方程表示：

$$
H^{(j)}:\quad a_1X_1+a_2X_2+a_3X_3 = b_j
$$

我们现在只需要把 系数和最后的值 设立为秘密即可

对于重构算法 接受 $t$ 个份额 输出秘密 $s$

![\< img alt = "" width = "1474" height = "404" data-attachment-key = "8LF87WNW" src = "attachments/8LF87WNW.png" ztype = "zimage" > | 1474](https://raw.githubusercontent.com/Xioaruan912/pic/main/20261224095539857.png)

1.  对得到的份额解析解析 得到 方程的系数和值
2.  对于每个 复原他的原始 仿射方程 其中 $R_j$  为不定项，如果我们收集到满足门限个 就可以基于  $t$  个方程恢复出  $t$  个不定式
3.  得到不定式就是我们的 随机向量 $r_i$
4.  基于  $s=r_1,….,r_t$  得到秘密输出

下面我们需要说明  Rec 具有高概率在得到对应内容的时候复原出秘密 $s$

只要说明 如果对于系数都是线性无关的，就可以具有唯一解复原出 $r_i$ 所以概率变为 系数 $a$ 线性无关的概率

![\< img alt = "" width = "912" height = "145" data-attachment-key = "9XCZL9ML" src = "attachments/9XCZL9ML.png" ztype = "zimage" > | 912](https://raw.githubusercontent.com/Xioaruan912/pic/main/20261224095539858.png)

下面我们可以针对 服务器拥有份额数优化

每个服务器都包含 $t$ 对 $(a_{i,j},b_{i,j})$ 一个群元素大小可以认为是 $logp$ 那么大小总共就是 $t(t+1)logp$  

$a$ 是 $t$ 维度向量 $b$ 是内积结果

我们可以发现的是 $a$ 实际上是随机向量 各自之间是独立的

我们可以使用伪随机发生器 $G$ 并且给定 seed 去让他随机产生，这样我们可以减少到 $\lambda + t log p$

另一个方法是 使用 $\epsilon-biased sets$ **小偏差集合**

这一种具有较短随机表示的集合

其采样结果在特定测试下与均匀随机分布的偏差很小

最后一个方法 可以直接公开所有的 $a$ 这样不会导致安全问题的出现

这些系数向量本身是独立于秘密随机生成的

下面就是说明上面变种的安全性， 这里不会具体展开 只给出定理

![\< img alt = "" width = "1454" height = "96" data-attachment-key = "Y97LIBVF" src = "attachments/Y97LIBVF.png" ztype = "zimage" > | 1454](https://raw.githubusercontent.com/Xioaruan912/pic/main/20261224095539859.png)

给出具体的保密性误差上界

![\< img alt = "" width = "1472" height = "103" data-attachment-key = "FYJ3LVH9" src = "attachments/FYJ3LVH9.png" ztype = "zimage" > | 1472](https://raw.githubusercontent.com/Xioaruan912/pic/main/20261224095539860.png)

**证明随机生成的系数矩阵以极高概率满秩，也就是线性无关保证恢复秘密**

到这里我们的变种  Blakley+ 的秘密共享结束，下面我们需要讨论他的追踪问题

## 4.2 The Basic Tracing Procedure

下面说明 扩展方案的 追踪如何进行 我们会首先介绍一个追踪，追踪者需要知道所有消息份额 是什么以及如何分配的

如何计息介绍 基于修改追踪密钥 $tk$ 和 追踪算法 从而取消这些消息的依赖并且证明他具有 不可诬陷性

首先简单回顾，在 Blakley+ 中 秘密是有限域中的一个点，Share 算法随机采样 $t$ 个向量 $r_i$ 并且保证求和为 $s$，基于门限信息 $n$ 生成 $n$ 个超平面方程 交付给服务器

对于任意一个服务器，都拥有 $t$ 个超平面方程，这些超平面方程经过 $r_1,….,r_t$

$$
(H_i^{(1)},\ldots, H_i^{(t)})
$$

**（因为现在一个 $r$ 需要超平面的重构，一个份额具有 $t$ 个 $r$ )**

基于上述方案 我们先说下超平面

$$
H_i^{(j)}
$$

*   $i$  表示第几个服务器
*   $j$  表示这个服务器的 第几个超平面

追踪密钥由 第二个直接随机向量和第一个的超平面信息组成，可以发现我们直接把重构 $s$ 的能力下放给 $tk$

$$
tk =(\mathbf r_2,\ldots,\mathbf r_t,
H_1^{(1)},\ldots, H_n^{(1)})
$$

**第&#x20;** $i$ **个服务器的** 验证密钥 $vk$ 由  其份额的所有超平面组成

$$
vk =(H_i^{(1)},\ldots, H_i^{(t)})
$$

为了简单分析，我们设立 敌手腐化了 $t-1$ 个服务器，也就是得到了 $t-1$ 个份额

由于 $R$ 只需要一个份额了，下面我们尝试提交一个随机份额给他（基于 $tk$ 已知信息）

1.  **要求经过 $ r_2,…,r_t$**  追踪者随意构建出对应超平面
2.  对于第一个  直接随机生成超平面，**不要求经过 $r_1$**

于是 追踪算法 提交上述构造的

  

$$
sh = (H^{(1)},..., H^{(t)})
$$

如果 $R$ 是 good 就会以高概率返回一个不真实的 $s'$

由于我们提交的随机份额 对于 **$ H^{(2)},…,H^{(t)}$**   是真实经过的超平面，所以对于重构 $R$ 可以合法合理的恢复出 **$ r_2,…,r_t$**  

但是 $H^{(1)}$ 我们是随机选择的 所以一定会确定下一个虚假的 $r_1'=s'-(r_2,…,r_t )$

这个时候追踪者遍历追踪密钥中的所有第一组超平面 检查哪些超平面包含 $\mathbf r_1'$

由于 $R$ 输出是正确的，所以 $r_1'$ 一定会出现在腐败服务器的第一超平面上，相反，如果服务器不是腐败，那么在概率上是 独立于其第一服务器的

到此 blakeley+的追踪算法思想结束

![\< img alt = "" width = "1617" height = "789" data-attachment-key = "9R3SJUSH" src = "attachments/9R3SJUSH.png" ztype = "zimage" > | 1617](https://raw.githubusercontent.com/Xioaruan912/pic/main/20261224095539861.png)

1.  解析  $tk$  得到所有相关信息
2.  构造上述核心思想中的随机份额
3.  提交给 $R$  得到 $s$
4.  计算 $r_1=s-(r_2,…,r_k)$
5.  查询自己的 $tk$  得到所有 腐化服务器集合 $I$
6.  检查是否和腐化服务器数量一致，如果是就输出集合和证明

可以发现 这里追踪算法也还是需要提前知道腐化服务器个数的

我们也可以发现 上述方案不具备 不可诬陷性，追踪者由于掌握的 $vk$ 可以随意构造 Proof 诬陷，下面先说明 TB 具有通用可追踪性

![\< img alt = "" width = "1558" height = "268" data-attachment-key = "4CPH5JK7" src = "attachments/4CPH5JK7.png" ztype = "zimage" > | 1558](https://raw.githubusercontent.com/Xioaruan912/pic/main/20261224095539862.png)

对于证明我这里不具体展开

## 4.3 Adding Non-Imputability

很明显 由于 $tk$ 和 $vk$ 掌握的信息过大，腐化追踪者可以诬陷任意一个无辜服务器

根本原因是 $(a_{i,1},b_{i,1})$ 被告知追踪者

下面我们发现，其实追踪者完全掌握 $(a_{i,1},b_{i,1})$ 是没必要的

所需要的是能够判断是否为某一点的能力

引入一个同态单向函数 使得 经过计算后，我们可以基于密文验证 是否相同

全同态允许追踪者基于加密后验证 $⟨a_{i,1}, r_1⟩ = b_{i,1}$

由此 如果服务器是诚信的，追踪无法进行任何诬陷
