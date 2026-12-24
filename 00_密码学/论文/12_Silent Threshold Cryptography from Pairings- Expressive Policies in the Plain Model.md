# Silent Threshold Cryptography from Pairings: Expressive Policies in the Plain Model

本文专注的是门限密码

门限密码要求一个可信的处理者去切分密钥 ，产生不同部分进行分发密钥份额

或者用户参与交互式分发协议去获得他们自己的密钥份额

随着技术发展，门限密码也产生了不同的新技术

*   Silent setup：每个用户**独立生成自己的公私钥**，然后发布公钥，通过公开算法得到联合公钥，但是依赖CRS
*   传统门限策略变为一般单调策略：传统策略是 T of N，只关心数量是否达到，一般单调策略可以实现单调布尔公式描述的强大策略

加密者利用公开算法，根据这些公钥和访问策略，计算对应的聚合公钥

但是目前的构建依赖大量的工具和过强的安全，比如：不可区分或者证明者加密

又或者需要一个非交互的知识架构 SNARKs（非常的庞大）

**Silent Setup 改变了密钥生成方式**

本文 主要介绍一个基于配对的Silent setup单调策略签名和加密

最后 这个分布式单调策略 可以特殊针对 门限策略进行优化

并且本方案直接依赖 BBS作为基础方案，使用代数工具进行密钥证明

本方案的安全基于静态的普通模型的 q-type 假设

并且大小都是个位数的群元素

# 1 Introduction

## 门限密码

门限密码是一个常用的密码学组件

比如，在门限签名方案

他的签名 要求只要在N个可信中有T个参与，就可以对某个信息产生签名

相同的 在门限加密方案

他的密文 要求至少有T个同意加密，才允许产生密文

上述过程依赖一个可信的第三方，他用于产生签名密钥/加密密钥的不同份额

并且分发给不同的用户

对于可信的第三方或者处理者，他的权力过于大，具有原始的 MasterKey

由于权力过于集中，不同方案讨论了如何分散可信者的权力

一个方式是直接移除可信第三方，使用分布式密钥生成协议DKG 去构建——基于用户自己的密钥

和Silent Setup不同的是 用户需要交互式协商

这个方式可以确保没有任何人可以掌握MasterKey

但是这个协议会要求协议进行大量的通信和计算，对于系统负担很大

对于传统初始化的时候固定下的 用户/门限数量 可能使用这个还可以

但是如果用户加入，退出或者门限值发生变化，整个系统需要重新初始化

## 分布式密码

那么上述门限密码产生的就是两个问题

*   能不能非交互产生公钥和私钥
*   能不能相互独立

只要非交互产生他们的公私钥，然后把他们的公钥公开到目录中 可能就可以实现协商 也就是 Silent Setup

### 签名

比如 我们可以构建出一个 分布式单调策略签名方案

我们可以得到多个 验证密钥VK\_N

**公开预处理算法的输入是整个指定用户集合的验证公钥vk**

我们后续可以聚合他们得到一个简洁的VK\_φ

个体用户可以基于他们自己的个体签名密钥 对消息进行部分签名

我们也可以使用聚合算法，对所有满足策略的签名进行聚合产生签名

我们要求的是

签名和验证密钥VK 都必须要简洁

那么分布式密码学的安全说明的是：任意未授权的用户集合S 不可以产生任意消息m的聚合签名，使得这个聚合签名通过VK的验证

### 加密

同理我们也可以构建出对应的加密方案

聚合签名聚合所有用户的公钥，产生对应加密密钥 ek\_φ

任意满足解密策略φ 的都可以使用他们自己的个体私钥去产生部分解密

通过集合部分解密，进行聚合，可以恢复加密的明文数据

## 构建分布式密码学

我们可以发现 分布式密码学中的一些分支可以解决我们的门限密码

我们需要注意 分布式密码 是大集合，门限密码只是其中一个分支

```
分布式密码学（Distributed Cryptography）
│
├── 门限密码（Threshold Cryptography）
│   ├── 门限签名
│   └── 门限加密
│
└── 其他分布式密码机制
```

下面就是需要说明到底如何构建出我们的分布式密码学了

我们具有许多数学假设，可以基于配对，可以基于格或者许多其他的通用工具

分布式广播加密是分布式密码学的一种特殊情况 1 of N

任意被授权的用户都可以自己实现加密，而不需要其他用户

我们可以把广播进行推广为 T of N

那么这个时候 需要多个用户的部分解密结果结合，才可以实现最终解密

那么我们把简单基于数量的门限推广为单调布尔策略，最终就转化到了我们的加密方案上了

但是现有的方案大多数都存在一些问题

强大的密码学工具 或者  理想化安全模型

并且在 理想化安全模型 中 全部都使用到了SNARK技术

那么现在的分布式密码学存在下面的问题：

*   **安全性方面：** 依赖理想化模型，难以在 Plain Model 下证明安全性
*   **效率方面：** SNARK 引入额外的复杂度和计算开销
*   **功能方面：** 支持的访问策略有限

## 本文方案

我们会介绍基于配对构建出一个 分布式单调策略签名和加密方案

我们聚焦 低技术 和 直接基于BBS和IBE 方案产生 我们要求的方案

我们会得到两个结果

### 分布式单调策略签名

我们会先实现一个分布式单调策略签名，支任意LSSS所支持的策略

并且我们可以聚合签名只产生3个群元素

并且我们不会依赖 SNARK技术

### 分布式单调策略加密

我们会使用相同的技术，产生构建出一个分布式单调策略加密方案

密文由4个元素和λ-bit的标签组成

在此之前的方案都需要10个群元素，或者依赖于强大的工具

在上述两个贡献中 具有相同的内容

*   和以前的配对方案比较 具有了更短的签名/密文和更少的计算开销
*   将简单门限策略推广为能够通过 LSSS 描述的一般单调策略
*   不再依赖理想化安全模型，在 Plain Model 下证明方案的安全性
*   利用经典双线性配对技术实现上述功能，无需引入 SNARK 等复杂密码学工具

对于安全 更具体的说 我们证明了基于 q-type在普通模型上的静态安全，其中q会随着N的增加而增加

安全证明采用了一个标准划分策略

也就是在归约过程中把不同情况划分开

归约算法既可以模拟攻击者所需要的查询，又可以利用攻击者的成功结果解决数学难题

## 1.1 Our Results

下面会更展开说明本文的贡献是什么

我们会展示一些关于构建 分布式单调策略签名和加密的新概念

下面会开始对各个不同部分说明具体贡献

### 分布式单调策略签名

我们的第一个贡献就是BB 签名方案为基础 构建出分布式单调策略签名方案

并且可以支持通过LSSS描述任意的单调布尔公式

### 通用策略构造：

为了支持N个用户的单调布尔公式

我们需要 CRS\_公开参数 设立为 O(N^2)

每个用户的公钥大小为 O(N)

聚合验证密钥VK 具有6个群元素

个体用户的签名只有2个群元素

最终聚合出来的签名只有3个元素

验证配对只需要3次配对操作

安全依赖于q-type安全假设

![\<img alt="" width="1274" height="329" data-attachment-key="IFBVU2UY" src="attachments/IFBVU2UY.png" ztype="zimage"> | 1274](https://raw.githubusercontent.com/Xioaruan912/pic/main/20261218184058061.png)

本文不止支持简单的门限策略，更加支持了多个门限条件组合的复杂访问策略

### 针对门限T of N策略特殊优化：

对于门限的特殊优化，我们可以修改我们的结构，让CRS达到O(NlogN)级别

聚合验证密钥达到O(logN)级别

可以支持动态门限，即不需要用户重新生成个体密钥，就可以调整门限

### 与已有方案的比较：

在以前的方案，说明过了如何在Silent setup阶段基于配对构建一个门限签名

但是他们的方案主要结合 底层聚合签名和SNARK技术

*   使用底层聚合签名算法生成聚合签名
*   使用 SNARK 证明聚合过程的正确性及参与者满足授权策略

问题主要出现在验证阶段，验证者除了验证聚合签名，还需要验证 SNARK 证明

SNARK 的使用在功能、效率和安全性方面带来了不同影响（有好有坏）：

*   对加权门限的支持：基于SNARK 的方案可以支持加权门限（好处）
*   更长的签名：由于使用SNARK Proof ，会导致签名变得更长
*   理想的模型：已有相关方案的安全分析依赖理想化模型，难以在 Plain Model 下证明安全性

我们的一个签名方向的贡献就是如何把Boneh–Boyen 签名方案方案转化到 分布式单调策略签名方案去

我们会使用简单的双线性配对的代数性质 设计交叉项抵消技术，而不是使用SNARK技术

从而实现

*   聚合验证公钥的正确性认证
*   签名参与者的访问策略检查

这个技术在所有基于配对的架构上都存在

### 分布式单调策略加密

我们可以使用相同的技术构建出 分布式单调策略加密方案

分布式单调策略签名 底层是 Boneh–Boyen Signature （BB 签名）

分布式单调策略加密 底层是 Boneh–Boyen IBE（BB-IBE）

在以前的工作中，依旧需要强大工具和理想安全

并且我们的分不知加密方案可以看作时一个基于Boneh–Boyen 签名方案的见证者加密方案

### 应用在灵活广播加密

分布式单调策略加密 不仅可以在加密方案中使用

**分布式单调策略加密方案还可以用于构建灵活广播加密**

传统分布式广播加密 允许用户独立生成公私钥，并将公钥发布到公共目录中

但是每个用户生成上传后都需要和一个 索引 index 捆绑

并且 广播者只能针对具有**不同索引**的用户集合进行加密

这个在一定程度上限制了 Silent Setup的灵活度

所以我们可以基于本方案的加密方案设计一个灵活广播加密构造

广播者可以选择任意接收者公钥集合

生成简短的密文

集合中的任意接收者都能够使用自己的私钥独立解密

不再依赖于 index索引

## 公开问题

普通门限 可以看作是 数量的满足 也就是 T of N，本文在针对普通门限上进行了优化和提升

加权门限 要求参与用于进入权重计算，只有权重大于等于T 才被允许通过

已有基于 SNARK 的门限密码方案能够支持加权门限策略

而本文针对门限策略的优化构造仅直接支持非加权门限

所以本文留下了一个开放问题：

如何在现有双线性配对构造的基础上，以尽可能小的额外开销支持加权门限策略，同时保留 Silent Setup、简洁性以及 Plain Model 下的安全性证明等优势

# 1.2 Technical Overview

下面进入技术相关内容，首先我们会介绍一下 分布式单调策略签名的密码学原语：

basic syntax of a distributed monotone-policy signature ：

*   `Setup`： 生成公共参考字符串 CRS，为整个密码方案提供公共参数

*   `Key Generation`： 每个用户基于 CRS **独立**生成自己的签名私钥和验证公钥

*   `Perprocessing`：收集**所有个体用户**的vk和访问策略φ

    *   输出一个简短的验证密钥vkφ 和聚合密钥 akφ
    *   单调策略，也就是无论属性如何增加，以前的属性满足，后续依旧满足

*   `Signature aggregation`：收集满足策略的授权用户的个体签名，使用聚合密钥 akφ 进行签名聚合，并且要保证 vkφ 可以正确合法验证

上述就是 分布式单调策略签名 方案的 **简短**密码原语，那么下面说明这个原语的安全以及大小

*   `安全` ：本方案的要求是 聚合签名具有不可伪造性，即使敌手自主选择未授权用户的私钥公钥，也无法构建出一个合法的聚合签名
*   `大小`： 本方案要求聚合的vk和签名必须简短，他们的大小应该独立于系统用户总数 N或者实际参与签名的用户数量S，又或者不可以和策略相关

### 动态策略

由于我们要求 验证开销不依赖策略大小

所以我们需要把策略处理放在 PreProcess 阶段

本方案通过 公开预处理算法， 把策略编码到vk中

并且策略不需要在 系统开始就固定，而是预处理阶段确定

所以如果我们需要修改，只需要重新执行预处理算法即可

用户不需要重新生成自己的公私钥

完美支持了动态策略

下面我们会从BBS 开始说明 因为我们的签名以及加密都是基于BBS方案的

## Boneh-Boyen Signatures

*   存在对称配对群 G和G\_T 并且他们的阶数都是素数p
*   存在一个高效非退化的配对 e:GxG->G\_T
*   g是G的生成元

下面进入 BBS具体方案

*   `KeyGen`：算法从群G和有限域Zp中随机采样 u,h \in\_R G,a\in\_R Z\_p，输出验证密钥vk=(u,h,e(g,g)^a) 签名私钥 sk=a
*   `Signing`：给定一个消息m，输出签名 o=(g^r,g^a(u^mh)^r) 其中r是随机值
*   `Verification`：得到o=(o1,o2)和消息m，通过vk 进行验证 A=e(g,o2)/e(o1,u^mh)

![\<img alt="" width="1437" height="89" data-attachment-key="YRMWN2SW" src="attachments/YRMWN2SW.png" ztype="zimage"> | 1437](https://raw.githubusercontent.com/Xioaruan912/pic/main/20261218184058062.png)

上述是一个 签名方案，那么我们可以很简单的转变为一个传统门限BB签名方案

针对签名私钥 a  我们可以使用 份额代替

a=(a1,….,aN)，然后分发份额， 让用户l获得al

这里主要使用的是 拉格朗日插值法进行

每个用户都可以使用得到的份额进行 个体BB签名

聚合签名收集所有用户的签名后开始聚合算法，实际上就是把所有用户的 签名组件各自连乘

![\<img alt="" width="1449" height="333" data-attachment-key="625BXQUJ" src="attachments/625BXQUJ.png" ztype="zimage"> | 1449](https://raw.githubusercontent.com/Xioaruan912/pic/main/20261218184058063.png)

可以发现 和原始BBS 只是次数发生了变化，其他参数都不变

上述聚合方案是多方签名的基础组件

那么下面我们就需要继续修改 以便达到LSSS任意单调布尔公式支持

我们引入 LSSS 秘密共享矩阵 其中N是用户数量，W是矩阵列数

$$
M\in\mathbb Z_p^{N\times W}
$$

用户l 会通过一个函数 和矩阵的第l行建立联系

构造秘密向量

$$
\mathbf z=(a,z_2,\ldots,z_W)^T
$$

可以发现 其中 z1=a 就是我们的秘密，其他都是随机值

$$
z_2,\ldots,z_W\overset{\$}{\leftarrow}\mathbb Z_p
$$

下面通过行列式结算分发份额

$$
\boldsymbol{\alpha}=M\mathbf z
$$

会得到一个维度为N的列向量，每一行都是一个份额，下面用户就可以得到自己那行的份额了

$$
\alpha_\ell=\mathbf m_\ell^T\mathbf z
$$

线性重构说明的是 合法用户集合 可以依据自己的秘密份额，恢复出完成的 a

存在一组重构系数 $\{\omega_\ell\}_{\ell\in S}$   使得

$$
\sum_{\ell\in S}\omega_\ell\mathbf m_\ell^T
=(1,0,\ldots,0)
$$

那么我们看看直接代入 秘密份额变成啥样

$$
\begin{aligned}
\sum_{\ell\in S}\omega_\ell\alpha_\ell
&=\sum_{\ell\in S}\omega_\ell\mathbf m_\ell^T\mathbf z\\
&=(1,0,\ldots,0)\mathbf z\\
&=a
\end{aligned}
$$

所以在上述方案中，我们只需要把 LSSS添加进去 就可以实现从门限转化为 单调策略

现在每个用户都可以获得自己的 签名，其中r是用户独立选择的随机数

$$
\sigma_\ell=
(g^{r_\ell},
g^{\alpha_\ell}(u^mh)^{r_\ell})
$$

下面需要引入LSSS和聚合，对于满足策略的用户计算

我们需要引入LSSS线性重构参数 $\omega_\ell$

原始的$ \sigma_{\ell,1}=g^{r_\ell} $  变为了带有重构参数并且聚合的 $\sigma_{\mathrm{agg},1}=g^{\sum_{\ell\in S}\omega_\ell r_\ell}$

原始的$ \sigma_{\ell,2}=g^{\alpha_\ell}(u^mh)^{r_\ell}$ 变为了带有重构参数并且聚合的  $\sigma_{\mathrm{agg},2} = g^{\sum_{\ell\in S}\omega_\ell\alpha_\ell} (u^mh)^{\sum_{\ell\in S}\omega_\ell r_\ell}$

那么对于重构性质

$$
\sum_{\ell\in S}\omega_\ell\alpha_\ell=a
$$

所以上述聚合签名转化为了

$$
\sigma_{\mathrm{agg}}
=
\left(
g^R,
g^a(u^mh)^R
\right)
$$

其中的$\omega_\ell r_\ell$ 变为了新的随机值 $R$

可以发现完全保持了 BB签名的样式，说明聚合和LSSS 很合理的嵌入进入BB签名

那么到此 我们就实现了对 BBS的 聚合扩展和LSSS策略扩展

那么下面我们就进入 分布式单调策略签名

## Distributed Monotone-Policy Signatures

虽然上述研究实现了一些功能，但是依旧依赖于一个处理者接受完整密钥 执行LSSS然后分发份额

在分布式设置中，每个用户应该自己独立的产生自己的私钥 a\_i

但是在这个设计下 我们无法保证 可以恢复出 我们需要的目标（因为各自独立）

思考 LSSS 是我们掌握了 密钥a 然后进行切分

我们的目标是 我们具有离散的 a\_i 然后得到 a 进行操作

那么下面我们依旧使用 上述方案来说明 我们看看问题出现在哪里

*   CRS 包含BB签名的公开参数 (u,h)

*   每个独立用户自己从群中采样自己的私钥a 然后发布自己的公钥 vk=e(g,g)^a（对于个体用户依旧符合BB签名方案）

*   M作为LSSS的秘密份额矩阵 支持聚合符合条件的签名，使用之前的聚合算法，聚合者可以得到聚合签名和聚合验证密钥

*   现在留下的问题就是：由于VKagg是基于独立用户产生的，那么也就是无法事先计算公布出去vk是在聚合后动态产生的，所以无法提前公布，验证者就无法得到，我们无法知道vk是否合法

带来一个安全问题 **如何验证者 如何确定得到的 vk\_agg 确实是来自合法用户，并且满足策略？**

存在一个简单的方法

让聚合者的vk\_agg作为聚合签名的一部分，也就是和聚合签名一起发布出去

由于无法固定，那么就和签名一起动态传递 $(\sigma_{\mathrm{agg}},vk_{\mathrm{agg}})$

只要得到签名，也得到了vk\_agg

但是没解决的依旧是 **谁能保证聚合者提供的 vk\_agg 是合法的？**

也就是说如果聚合者是恶意的，那么就可以直接伪造自己的 vk\_agg 从而发布

所以我们需要对聚合者继续约束，要求聚合的密钥一定只能从授权用户中推导出来

而不可以自己选择

我们看看以前的方案是如何处理的：

1.  预处理算法接受所有个体用户的$ \{vk_1,vk_2,\ldots,vk_N\}$ ，输出一个短的摘要Digest

    1.  这个摘要可以理解为对所有用户公钥的承诺
    2.  建立了用户身份与其注册公钥之间的绑定关系
    3.  聚合者就不能随意替换用户的公钥

2.  进入聚合算法

    1.  聚合者开始计算满足策略集合S的vkagg

    2.  生成一个SNARK Proof

        1.  证明说明 vkagg确实是从  Digest的用户公钥中计算得到的
        2.  用户集合 S 满足访问策略

3.  那么现在 聚合签名包含 vkagg SNARK的Proof 和聚合签名

那么对于接收者 验证签名

1.  验证 SNARKs的正确性 确认聚合验证公钥确实来自合法注册用户，并且参与者集合满足策略
2.  验证 聚合签名，和BB一样通过算法验证合法

可以发现 以前方案的核心就是 SNARK

基于SNARK证明，验证者可以验证VKagg确实是从合法授权用户中得到的并且满足策略

但是同时增加了计算开销对系统

那么本次工作的贡献就是 提供了一个代数操作，避免了 SNARK的要求，但是依旧可以验证VKagg的合法性和策略的合法

**用双线性配对中的交叉项抵消，替代 SNARK**

我们设计算法具有两个目标

1.  验证聚合签名验证vkagg是从vkl \in S中合法计算来的
2.  S是合法授权

那么算法包含3个步骤，首先 合法用户的承诺，然后对聚合验证密钥进行认证，最后是策略的认证

预处理阶段 我们得到了 所有用户的 验证公钥，现在需要建立一个承诺 让私钥指数和公开的公钥绑定

我们引入一个随机系数 $ c_1,c_2,\ldots,c_N$  

构造承诺 ：$z=g^{\sum_{i=1}^{N}c_i a_i}$  

这里需要说明的是 每个随机系数和一个用户的私钥绑定在一起

现在我们得到了 所有用户的 公钥vk\_i 和整体公钥承诺 $z$

下面就进行聚合算法得到目标 vk\_agg

下面我们需要验证 这个vk\_agg确实是合法的

下面我们构造一个等式

$$
\prod_{\ell\in S}
e\left(z,g^{\omega_\ell/c_\ell}\right)
$$

并且把 $z$ 代入

$$
\prod_{\ell\in S}
e\left(
g^{\sum_{i\in[N]}c_i\alpha_i},
g^{\omega_\ell/c_\ell}
\right)
$$

下面使用双线性配对性质得到

$$
=
\prod_{\ell\in S}
e(g,g)^{
\sum_{i\in[N]}
\frac{c_i}{c_\ell}\alpha_i\omega_\ell
}
$$

我们可以发现 LSSS出现了 但是 i 不一定为 $\ell$ 所以我们需要分开讨论

### 交叉项分离

**第一种：**$i=\ell$

这个时候等式变为

$$
=
\prod_{\ell\in S}
e(g,g)^{
\sum_{i\in[N]}\alpha_i\omega_\ell
}
$$

不就是我们的 vk\_agg吗

**第一种：**$i\ne\ell$

会产生额外的交叉项，也就是产生一个vk\_agg+误差 这种感觉

$$
\begin{aligned}
&\prod_{\ell\in S}
e\left(z,g^{\omega_\ell/c_\ell}\right)\\
&=
\underbrace{
e(g,g)^{\sum_{\ell\in S}\omega_\ell\alpha_\ell}
}_{\text{目标项 }vk_{\mathrm{agg}}}\\
&\quad\cdot
\underbrace{
\prod_{\ell\in S}
\prod_{\substack{i\in[N]\\i\neq\ell}}
e(g,g)^{(c_i/c_\ell)\alpha_i\omega_\ell}
}_{\text{交叉项}}
\end{aligned}
$$

增加两个变量 让等式更加整洁

$$
\gamma_1=
\prod_{\ell\in S}
(g^{1/c_\ell})^{\omega_\ell}
$$

和

$$
\gamma_2=
\prod_{\ell\in S}
\prod_{\substack{i\in[N]\\i\neq\ell}}
(g^{c_i\alpha_i/c_\ell})^{\omega_\ell}
$$

那么$ \prod_{\ell\in S} e\left(z,g^{\omega_\ell/c_\ell}\right)$ 可以改写为 $\prod_{\ell\in S} e\left(z,\gamma_1\right)$

那么可以完整表示为：

$$
e(z,\gamma_1)
=
vk_{\mathrm{agg}}\cdot e(g,\gamma_2)
$$

这就是等价于我们 $i\ne\ell$ 的情况 vk\_agg + 交叉项

那么我们最后 vkagg可以变化为

$$
vk_{\mathrm{agg}}
=
\frac{e(z,\gamma_1)}{e(g,\gamma_2)}
$$

到这里我们简单梳理下：

1.  聚合者动态生成了 vk\_agg
2.  但是，验证者无法直接相信这个公钥，因为聚合者可能自己伪造
3.  现在通过上述配对等式 我们可以得到 vk\_agg 满足 和 承诺z 有关的一个代数结构
4.  那么验证者 可以基于得到的vk z承诺以及公开信息 去计算vk\_agg 是否满足这个结构，从而判别合法

对于聚合者 发布 vkagg + $\gamma_1$ + $\gamma_2$  (这里是因为需要使用到重构系数 所以需要聚合者发布）

对于验证者 检查vk\_agg 是否满足等式

这样我们就完成了 其中一个目标 对 vk\_agg的合法验证

下面我们需要对这个vk\_agg 是否依据我们需要的策略合法生成进行验证

所以下面我们就要进入策略验证

也就是 要求验证  $\varphi(S)=1$  其中$S$ 是T个参与用户

我们引入一个随机秘密 $s$  并且使用LSSS进行切分

$$
s_1,s_2,\ldots,s_N
$$

这些随机秘密是**专门为了验证策略**而出现的

那么对于满足策略的用户 都得到一个 $s_i$  通过线性重构性质有

$$
\sum_{\ell\in S}\omega_\ell s_\ell=s
$$

下面我们公开 $B=e(g,g)^s$ 这样在不公布 秘密$s$ 的情况下 还可以发布秘密

下面我们修改 原本的承诺 加入 策略秘密份额

$$
z=g^{\sum_{i\in[N]}c_i(\alpha_i+s_i)}
$$

那么这样 一个承诺就包含了 两个内容 一个是对验证密钥的私钥，一个是对策略的秘密份额

我们依旧使用之前的构造 但是代入了 $s$ 我们其实可以 让

然后依旧执行原始 交叉项消除的 完整过程

对于交叉项产生 现在会产生一个新的内容

$$
e(z,\gamma_1)
=
vk_{\mathrm{agg}}\cdot
B\cdot e(g,\gamma_2)
$$

可以发现 B出现在了验证中

那么这样 验证者得到公开信息后 计算 如果等式成立 就可以直接验证 vk\_agg 合法并且满足策略

到此 整个核心技术 实现完毕 我们丢掉了 SNARKs 繁重的证明，基于交叉项的验证 实现了证明合法

## 分布式单调策略签名完整

### Common Reference String

这里就是 CRS 公开字符串，他主要是把信息进行公开，以便大家得到并且计算：

*   Boneh-Boyen（BB）签名方案的公开参数 (u,h)

*   用于**验证聚合验证密钥合法性**的交叉项信息

    *   包含所有随机值  $g^c_i$
    *   参与验证的参数  $g^{1/c_i}$
    *   参与验证的第二个参数  $g^{c_i/c_j}$

*   用于**验证策略合法性**的交叉项信息

    *   包含策略秘密的等式  $B=e(g,g)^{s_1}$  ,其中  $s_1$  就是秘密
    *   参与验证的参数 $g^{c_i s}$ ,其中  $s =(s_1,s_2,\ldots,s_W)$
    *   参与验证的第二个参数  $g^{(c_i/c_j)s}$

### User keys

现在每个用户可以独立 采样 BB签名的签名私钥 $a$ 然后发布他们的VK

并且还需要利用CRS公布的内容 发布一个承诺 $v_{i,j}=(g^{c_j})^{\alpha_i}$  和 $w_{i,j,k} = (g^{c_j/c_k})^{\alpha_i}$

最后构成一个 聚合提示 $ht_i= \left( \{g^{c_j\alpha_i}\}, \{g^{(c_j/c_k)\alpha_i}\} \right)$

这两个提示 是为了让 秘密 $a$ 参与到后续计算中

因为后续计算 承诺$z$的时候我们需要

$$
z=\prod_{i=1}^{N}g^{c_i(m_i^Ts+\alpha_i)}
$$

可是我们是分布式的，聚合者不可以得到 用户的私钥

所以这里是提前发布群元素，以便后续计算顺利进行

### Partial signatures

每个用户基于自己的私钥，对某个消息签名，这样会对一个消息产生 $\ell$ 个合法签名

$$
\sigma_i=
\left(
g^{r_i},
g^{\alpha_i}(u^mh)^{r_i}
\right)
$$

这里直接使用的是 BB签名

### Aggregate verification key

让用户密钥和LSSS结合起来

本身就是原语中的 preprocess 算法

1.  收集所有用户的 $vk_i=e(g,g)^{\alpha_i}$
2.  收集所有用户的Aggregation Hint
3.  得到LSSS策略矩阵
4.  得到 CRS 公开参数

开始计算出承诺 $z=\prod_{i\in[N]}g^{c_i(m_i^Ts+\alpha_i)}$

这个承诺包含了对 所有用户私钥的信息和策略的信息

算法结果输出两个对象

*   $vk_\phi=(G,g,u,h,B,z)$   聚合验证密钥 交给验证者，用于最终验证
*   $ak_\phi= (G,M,z,\{g^{1/c_i},w_i\}_{i\in[N]})$  聚合密钥 交给聚合者，用于计算聚合签名

### Signature aggregation

现在聚合者得到

*   满足策略的用户集合  $S$
*   用户集合 $S$   的个体签名
*   聚合密钥  $ak_\phi$

首先检查 用户集合是否真实满足策略 $ \phi(S)=1$

如果满足，开始寻找重构系数  $ \omega^TM=e_1^T$

分别计算出 三个签名分量

第一个是基于个体签名对随机值$r$ 的聚合 $\sigma_{\mathrm{agg},1} = g^{\sum_{i\in S}\omega_i r_i}$

第二个是对真实数据签名的聚合 $\sigma_{\mathrm{agg},2} = \prod_{i\in S} (\sigma_{i,2}w_i)^{\omega_i}$ ,其中个体签名为 $\sigma_{i,2} = g^{\alpha_i}(u^mh)^{r_i}$

第三个是针对验证者需要的参数的聚合  $ \sigma_{\mathrm{agg},3} = \prod_{i\in S} (g^{1/c_i})^{\omega_i}$

最终合成为一个聚合签名发布

$$
\sigma_{\mathrm{agg}}
=
(\sigma_{\mathrm{agg},1},
\sigma_{\mathrm{agg},2},
\sigma_{\mathrm{agg},3})
$$

基于第三个分量，验证者可以得到足够的信息去计算 代数等式从而验证

### Signature verification

现在验证者得到了

*   聚合验证密钥  $vk_\phi$
*   原始消息  $m$
*   最终聚合签名  $\sigma_{\mathrm{agg}}$

下面开始进行 交叉项验证 计算等式

$$
B\cdot e(g,\sigma_{\mathrm{agg},2})
=
e(\sigma_{\mathrm{agg},1},u^mh)
\cdot e(z,\sigma_{\mathrm{agg},3})
$$

如果等式成立 就输出验证成功 否则失败

上述等式 把交叉项消除、策略验证和签名验证融合到了同一个等式中

在之前 我们学习到 加入LSSS的交叉项验证变为了

$$
e(z,\gamma_1)
=
B\cdot vk_{\mathrm{agg}}\cdot e(g,\gamma_2)
$$

那么对于聚合签名我们可以改写为

$\sigma_{\mathrm{agg},1}=g^R$   $\sigma_{\mathrm{agg},2} = \underbrace{g^A(u^mh)^R}_{\text{BB 聚合签名的第二个分量}} \cdot \underbrace{\gamma_2}_{\text{交叉项补偿}}$   和最终的 $\sigma_{\mathrm{agg},3} = \underbrace{\gamma_1}_{\text{交叉项验证所需的元素}}$

那么最后验证等式 可以分为左右

左边的交叉项来自用户发布的 Hint 和 CRS

右边的交叉项来自 $z$   与 $\gamma_1$  的配对展开

如果相同

说明发布的和用户自己的承诺一致 从而实现了证明

## 安全性证明

下面我们要开始说明下安全性

本方案依赖于 **N-extended Bilinear Diffie-Hellman Assumption**

可以看作是 DBDH假设的扩展

由于 本文CRS带有大量随机参数，以及交叉项信息

所以我们需要考虑敌手即使拥有这么多信息 依旧无法破解方案

所以我们从 DBDH 扩展到了  N-DBDH

敌手得到 $e(g,g)^{abt}$  并且判断是随机的还是基于给定群元素计算产生的

敌手得到的信息也变多了 $g,g^a,g^b,g^t$ 还有 $ \left\{ g^{c_i}, g^{1/c_i}, g^{ab c_i}, g^{t c_i} \right\}_{i\in[N]}$  以及 $ \left\{ g^{c_i/c_j}, g^{ab c_i/c_j} \right\}_{i\neq j}$

可以发现 其实就是把大量的 CRS信息 加入安全假设中

那么我们其实使用 Search 版本安全假设更加简单：

给定敌手

$$
\begin{aligned}
&g,g^a,g^b,\\
&\{g^{c_i},g^{1/c_i},g^{abc_i}\}_{i\in[N]},\\
&\{g^{c_i/c_j},g^{abc_i/c_j}\}_{i\neq j}
\end{aligned}
$$

敌手需要找到 $\tau_0,\tau_1,\ldots,\tau_N\in G$ 使得 $e(g,g)^{ab} = e(g,\tau_0) \cdot \prod_{i\in[N]}e(g^{c_i},\tau_i)$ 成立

那么现在困难问题我们已经确定下来了，我们需要开始进行安全归约

**假设存在一个攻击者，能够伪造本文的聚合签名，那么我们就利用这个攻击者，构造一个算法，解决 Search N-extended BDH 问题**

对于游戏 我们设计的是静态安全——也就是开始之前就确定攻击目标

攻击者需要：

*   选择一个策略矩阵 M
*   选择一个挑战消息 m\*
*   选择一组被攻陷的用户集合 C

这个用户必须要求 $\phi(C)=0$

然后挑战者生成 CRS 和诚实用户的密钥，把相关公开信息交给攻击者

攻击者可以请求诚实用户对其他消息签名，但不能请求挑战消息 m\* 的签名

最后，攻击者需要产生一个能够通过验证的挑战消息聚合签名

如果挑战成功 说明**Search N-extended BDH &#xA0;**&#x4E5F;被解决

## Reducing CRS Size Using Powers

通过上述学习 我们可以发现 CRS 带有太多信息 既包含随机参数 $c_i$ 又包含各种交叉项信息

我们可以划分为两类

$ \{g^{c_i},g^{1/c_i},g^{c_i s}\}_{i\in[N]}$  这一类是 全部N用户都需要有的

$ \left\{ g^{c_i/c_j}, g^{(c_i/c_j)s} \right\}_{i\neq j}$  这一类是 $i \ne j$  的

我们着重观察 第二类 对于每一个 $i$ 都需要额外考虑 $j$  

可以发现 如果对于 N 个 就会产生 $N(N-1)$ 个 从而导致 CRS 和$ O(N^2)$ 相关

那么我们可以尝试使用幂次处理

现在每个$c_i$ 不再独立选择 而是 $c_i=c^i$

可以发现 来自 **一个随机数的 不同幂次**

这样对于原始的$ g^{c_i/c_j}$  就会变为幂次计算 $g^{c^{i-j}}$

那么这样 就会变为了 $2(N-1)$ 和 $O(N)$ 相关了

那么我们还需要考虑 **安全性会不会受到影响？**

对于原始的安全性 需要调整  归约到一个相应的 N-extended bilinear Diffie-Hellman 假设变体

这里不再说明

## Distributed Monotone-Policy Encryption

这里我们进入加密算法的密码原语

我们先梳理加密需要做到什么

N个用户 每个用户自己生成公私钥 这里就是 Silent Setup

现在加密者希望按照一个策略加密消息

只有满足策略的用户集合 才可以**共同解密**得到明文

### Common reference string

CRS 和签名版本一样

包含 BB签名的$(u,h)$

验证密钥的信息项

$$
g^{c_i},\quad g^{1/c_i},\quad g^{c_i/c_j}
$$

验证策略合法的信息项

$$
B=e(g,g)^{s_1},\quad g^{c_i s},\quad g^{(c_i/c_j)s}
$$

直接复用签名版本的CRS即可

### User keys

用户独立采样自己的私钥 $\alpha_i\leftarrow\mathbb Z_p$

计算自己的公钥 $A_i=e(g,g)^{\alpha_i}$  然后发布

并且依旧需要发布自己的 Aggregation Hint

### Aggregated encryption key

根据一组用户的公钥以及 解密策略，预处理生成的聚合公钥

我们需要得到一个公共加密密钥

1.  收集全体用户的公钥
2.  收集全体用户的Aggregation Hint
3.  得到 策略矩阵 M
4.  计算 承诺  $z=\prod_{i\in[N]}g^{c_i(m_i^Ts+\alpha_i)}$
5.  输出公钥  $ ek_\phi=(u,h,B,z)$

加密者得到这个公钥后 直接加密即可

### Ciphertext

加密者 得到 加密密钥  $ ek_\phi=(u,h,B,z)$  准备加密消息 $\mu$

随机选择两个随机数 $ \tau\leftarrow\mathbb Z_p$  和 $t\leftarrow\mathbb Z_p$  

其中 $\tau$ 为标签 $t$ 为加密随机数

下面构造出密文

$$
ct=
\left(
\tau,
B^t\cdot\mu,
g^t,
(u^\tau h)^t,
z^t
\right)
$$

$B^t\mu$ 是被掩盖的原始明文

那么解密必须要先恢复$B^t$ 才可以得到消息

### Partial decryption

个体用户使用自己的私钥 $a_i$ 对  $\tau$  进行签名 产生一个部分解密结果

这里主要是产生 **解密授权**

### Decryption

现在有 一个满足策略的用户集合 $S\subseteq[N]$  并且这些用户具有签名 $ \{\sigma_i\}_{i\in S}$

聚合者利用前面签名方案中的 Aggregate 算法 得到聚合签名 $\sigma_{\mathrm{agg}} = (\sigma_{\mathrm{agg},1}, \sigma_{\mathrm{agg},2}, \sigma_{\mathrm{agg},3})$

首先我们需要验证 授权是否合法，走的是签名方案过程，如果验证授权成立以及策略成立，那么就开始解密

$$
B\cdot e(g,\sigma_{\mathrm{agg},2})
=
e(\sigma_{\mathrm{agg},1},u^\tau h)
\cdot e(z,\sigma_{\mathrm{agg},3})
$$

现在解密者得到这些信息 并且还得到密文 $ct= \left( \tau, B^t\cdot\mu, g^t, (u^\tau h)^t, z^t \right)$

恢复加密掩码

$$
B^t=
\frac{
e(\sigma_{\mathrm{agg},1},(u^\tau h)^t)
\cdot e(z^t,\sigma_{\mathrm{agg},3})
}{
e(g^t,\sigma_{\mathrm{agg},2})
}
$$

最后进行解密

$$
\mu=\frac{B^t\cdot \mu}{B^t}
$$

完整步骤是：

1.  聚合满足策略的用户签名
2.  利用聚合签名和密文中的三个群元素恢复  $B^t$
3.  用  $B^t$   消除密文中的随机掩码

## Specializing to Threshold Policies

到现在为止 我们可以说明 我们的策略 使用嵌入 LSSS构造

LSSS的优点是可以 表达比较丰富的策略

*   门限策略
*   单调布尔公式
*   多个门限的合取

但是也是因为 LSSS 我们的 CRS 变得很大

我们之前说明过 在修改安全的情况下 我们的CRS 可以从 $O(N^2)$ 减少到 $O(N)$

但是实际上是从 $O(WN^2)$ 减少到 $O(WN)$  其中 $W$ 是 LSSS 矩阵的宽度

如果 $W=N$ 那么可以发现 依旧保持了 $O(N^2)$  的关系

$z=\prod_{i\in[N]}g^{c_i(m_i^Ts+\alpha_i)}$  我们可以拆分 $z= \underbrace{\prod_{i\in[N]}g^{c_i m_i^Ts}}_{\text{策略相关部分}} \cdot \underbrace{\prod_{i\in[N]}g^{c_i\alpha_i}}_{\text{用户密钥相关部分}}$

导致CRS 变大的问题出现在 $\prod_{i\in[N]}g^{c_i m_i^Ts}$  因为 $ m_i^Ts$ 依赖于M 从而和\$W\$有关

前面的构造是为了支持任意能够通过 LSSS 描述的单调策略，因此必须保留较强的通用性

但是 如果我们只考虑 T of N 门限策略呢？ 我们可以针对的优化

### Quasi-linear-size CRS

准线性规模的公共参考字符串

如果我们在 Silent Setup 就确定下 M 也就是提前确定好门限策略

那么这样在后续 Preprocessing 阶段 就可以提前计算

由于 策略固定 我在初始化阶段就计算好  $\prod_{i\in[N]}g^{c_i m_i^Ts}$   到时候直接代入即可

并且我们对于交叉项 也可以提前计算

### Dynamic thresholds

在前面我问题中 我们设立了一个预先固定M ，把策略相关计算提前放入CRS，从而降低CRS大小

但是这样就会导致策略非常不灵活

因为 **门限策略在初始化时就已经固定了**

比如 我们预先设立 $T = 3$  

那么此时门限就是只允许支持  $3 of N$  的门限

那么我们希望实现的是 即使系统初始化后，依旧可以动态选择门限，并且还需要保证规模问题

也就是希望门限支持 $T=\{1,2,…..,N\}$

有一个非常简单的方法，就是预先计算所有门限值相关参数

在初始化的时候 针对N个门限值 全部计算完毕，这样可以实现动态选择+Quasi-linear-size CRS

但是会导致验证密钥增加了  $O(N)$  的额外开销

那么下面我们会开始执行一些构造

目的是：希望支持动态门限，但不希望验证密钥或加密密钥的大小因此增加   $O(N)$

### Fixing the policy as part of the CRS

我们重新回顾 之前的 聚合验证密钥 $z=\prod_{i\in[N]}g^{c_i(m_i^Ts+\alpha_i)}$

为了支持 LSSS 其中必须要包含 $g^{c_i s}$

所以导致CRS 大小达到了 $\Omega(NW)$

我们之前的方法是 预先固定+计算，初始化的时候就确定好门限 得到矩阵M

那么 对于 聚合验证密钥的参数

$\prod_{i\in[N]}g^{c_i m_i^Ts}$ 就可以提前计算，到时候只需要给出一个群元素即可

后续只需要结合真实用户的 $g^{c_i\alpha_i}$ 就可以实现计算出 聚合验证密钥

同理 交叉项也需要提前计算

$w_j^0= \prod_{i\neq j}g^{(c_i/c_j)m_i^Ts}$ 也提前计算 并且放入 CRS

可以发现 技术其实和 Quasi-linear-size CRS 完全一致 但是我们后续还有工作 从而实现动态

### Introducing dummy users

我们之前说明过 动态策略 希望支持 T of N

在前面 我们通过 固定策略矩阵实现了预先计算并且写入

但是只可以针对某个固定下的 T

那么就出现了矛盾 我们既需要预先计算写入 又需要支持动态

作者构建出一个新的门限策略

$$
N\text{-out-of-}(2N-1)
$$

这里存在

$N$ 个真实用户

$N-1$ 个虚拟用户

所以后面会产生 $2N-1$ 个总用户

那么此时 我们就得到一个固定门限的策略矩阵 $M\in\mathbb Z_p^{(2N-1)\times N}$

下面我们会把虚拟用户分为两类

第一类是具有随机私钥的虚拟用户，对于用户在 $i\in[N+1,2N-1]$

会让用户随机选择一个 $\gamma_i\leftarrow\mathbb Z_p$，这里是随机且保密的签名密钥

那么对应的验证密钥就是 $vk_i=e(g,g)^{\gamma_i}$

并且 Silent Setup 会把聚合信息加入CRS 中

$g^{c_i\gamma_i}$ 和 $g^{c_i\gamma_i/c_j}$

第二类是具有零私钥的虚拟用户，作者引入一个变量 $K\in[0,N-1]$

当$K$ 被选择 那么前$K$ 个虚拟用户得到随机密钥 剩余都是保留零密钥

我们回到 BB签名中 我们考虑对于 零密钥的签名情况

$$
\sigma=(g^r,(u^mh)^r)
$$

可以发现不需要任何秘密 $a$ 只需要随机选择一个随机值，就可以得到一个签名

那么回到门限 我们现在的门限是

$$
N\text{-out-of-}(2N-1)
$$

也就是需要 至少需要N个用户具有有效签名

但是现在 $N-K-1$  个用户是具有零密钥的，于是可以提供 $N-K-1$  个合法签名

那么对于门限 我们还需要 $T=N-(N-K-1)$ 个签名 也就是$T=K+1$

那么动态 就可以是 不断修改 $K$ 从而实现 对 $T$ 的设置  

那么现在我们 计算密钥就需要把3个部分接入

$$
z=
z_0
\cdot
\prod_{i\in[N]}g^{c_i\alpha_i}
\cdot
\prod_{i\in[N+1,N+K]}g^{c_i\gamma_i}
$$

最后一个部分是 前K个的用户的密钥信息

那么到这里我们其实就实现了 动态门限问题

但是由于 我们具有 $N-1$ 个虚拟用户，那么对于每个虚拟用户都存在$g^{c_i\gamma_i}$

我们希望继续压缩

### Coalescing Dummy Users Using Powers-of-Two

把虚拟用户按照 二次幂 分组

每一组都提前计算群元素 $g^{c_i\gamma_i}$

这里不再说明太多内容

# 1.3 Additional Related Work

本文的目标是设计 分布式单调策略签名和加密

并且从而减少高级密码学原语中的信任假设

许多工作都聚焦于这个特点

比如注册基加密和注册属性基加密

在本文之前，已经对分布式单调策略签名 有过了通用构造

*   基于 SNARKs的配对构造
*   基于 Monotone-Policy BARG 的构造

思想很简单，发布他们的验证密钥，并且聚合验证密钥，给定一个承诺，计算SNARKs的Proof，加入密文一起发送给验证者，验证者计算SNARKsProof 验证从而验证消息

那么他们的缺点也是使用了SNARKs 依赖过强的安全假设

聚合者需要生成 SNARK Proof，因此签名聚合过程的计算开销较大

但是SNARK的优点是 可以生成非常简短的聚合签名大小

还有的方案使用的是单调策略批量论证 Monotone-Policy Batch Argument 代替上述SNARKs构造

不再为每个声明都证明，而是批量证明

# 2 Preliminaries

本节介绍后续方案使用的基本符号和安全性概念。

- $\lambda$：安全参数。
- $n={1,\ldots,n}$，其中 $n\in\mathbb N$。
- $2^S$：集合 $S$ 的幂集（Power Set），即所有子集构成的集合。
- ${x_i}_{i\in S}$：带索引的集合 ${(i,x_i):i\in S}$。
- $x\overset{r}{\leftarrow}S$：从有限集合 $S$ 中均匀随机采样。
- $x\leftarrow D$：按照分布 $D$ 采样。
- $\operatorname{Alg}(x;r)$：随机算法使用随机性 $r$，在输入 $x$ 时产生的输出。
- $\operatorname{poly}(\lambda)$：由关于 $\lambda$ 的某个固定多项式所界定的函数。
- $\operatorname{negl}(\lambda)$：可忽略函数，即对任意 $c\in\mathbb N$，均有 $\operatorname{negl}(\lambda)=o(\lambda^{-c})$。

高效算法是指运行时间关于输入长度为概率多项式时间（PPT）的算法。

对于两个分布族 $D_0={D_{0,\lambda}}*{\lambda\in\mathbb N}$ 和 $D_1={D*{1,\lambda}}_{\lambda\in\mathbb N}$，如果任意高效敌手 $\mathcal A$ 的区分优势均可忽略，则称它们计算不可区分：

$\left|\Pr[\mathcal A(1^\lambda,x)=1:x\leftarrow D_{0,\lambda}]-\Pr[\mathcal A(1^\lambda,x)=1:x\leftarrow D_{1,\lambda}]\right|=\operatorname{negl}(\lambda) $

如果两个分布族的统计距离由可忽略函数界定，则称它们统计不可区分。

关于 LSSS 和素数阶双线性群的其他预备知识，会议版论文指向完整版 [71]。

# 3 Distributed Monotone-Policy Signatures

这里进入分布式单调策略签名的形式化定义（Definition 3.1）。本文支持能够由 one-use LSSS 描述的策略族，包括门限策略和单调布尔公式。

## 基本定义

- $\lambda$：安全参数。
- $\kappa$：策略族参数，不局限于门限策略。
- $\Phi={\Phi_\kappa}_{\kappa\in\mathbb N}$：单调策略族。
- $\mathcal M={\mathcal M_\lambda}_{\lambda\in\mathbb N}$：消息空间。
- $\varphi:2^{[N]}\to{0,1}$：访问策略，其中 $\varphi(S)=1$ 表示用户集合 $S$ 满足策略。

分布式单调策略签名方案由七个高效算法组成：

$\Pi_{\mathrm{DMPS}}=(\operatorname{Setup},\operatorname{KeyGen},\operatorname{Sign},\operatorname{PartialVerify},\operatorname{Preprocess},\operatorname{Aggregate},\operatorname{Verify}) $

## 算法原语

### Setup

$\operatorname{Setup}(1^\lambda,1^\kappa)\to\mathrm{crs} $

输入安全参数和策略族参数，输出公共参考字符串 CRS。

### KeyGen

$\operatorname{KeyGen}(\mathrm{crs})\to(vk,ht,sk) $

每个用户独立生成验证密钥 $vk$、聚合提示 $ht$ 和签名密钥 $sk$。

### Sign

$\operatorname{Sign}(sk,m)\to\sigma $

输入签名密钥和消息 $m\in\mathcal M_\lambda$，输出个体签名 $\sigma$。

### PartialVerify

$\operatorname{PartialVerify}(vk,m,\sigma)\to b $

确定性地验证个体签名，输出 $b\in{0,1}$。

### Preprocess

$\operatorname{Preprocess}(\mathrm{crs},\varphi,\{(vk_\ell,ht_\ell)\}_{\ell\in[N]})\to(vk_\varphi,ak_\varphi) $

输入策略以及全部指定用户的验证密钥和聚合提示，确定性地输出聚合验证密钥 $vk_\varphi$ 和聚合密钥 $ak_\varphi$。

### Aggregate

$\operatorname{Aggregate}(ak_\varphi,\{\sigma_\ell\}_{\ell\in S})\to\sigma_{\mathrm{agg}} $

输入聚合密钥和参与用户的个体签名，确定性地输出聚合签名。

### Verify

$\operatorname{Verify}(vk_\varphi,m,\sigma_{\mathrm{agg}})\to b $

使用聚合验证密钥验证聚合签名，确定性地输出 $b\in{0,1}$。

## 正确性与安全要求

### Signing correctness

对于任意 $\lambda,\kappa\in\mathbb N$ 和消息 $m\in\mathcal M_\lambda$：

$\Pr\left[\operatorname{PartialVerify}(vk,m,\sigma)=1:\begin{array}{l} \mathrm{crs}\leftarrow\operatorname{Setup}(1^\lambda,1^\kappa)\\ (vk,ht,sk)\leftarrow\operatorname{KeyGen}(\mathrm{crs})\\ \sigma\leftarrow\operatorname{Sign}(sk,m) \end{array}\right]=1 $

也就是正常生成的个体签名一定能够通过验证。

### Aggregation correctness

对于合法生成的 CRS 和用户密钥、任意策略 $\varphi\in\Phi_\kappa$、消息 $m\in\mathcal M_\lambda$ 以及满足 $\varphi(S)=1$ 的集合 $S\subseteq[N]$，若所有参与签名均满足

$\forall\ell\in S:\quad\operatorname{PartialVerify}(vk_\ell,m,\sigma_\ell)=1, $

则有

$\Pr\left[\operatorname{Verify}(vk_\varphi,m,\sigma_{\mathrm{agg}})=1:\begin{array}{l} (vk_\varphi,ak_\varphi)=\operatorname{Preprocess}(\mathrm{crs},\varphi,\{(vk_\ell,ht_\ell)\}_{\ell\in[N]})\\ \sigma_{\mathrm{agg}}\leftarrow\operatorname{Aggregate}(ak_\varphi,\{\sigma_\ell\}_{\ell\in S}) \end{array}\right]=1 $

也就是满足策略的合法个体签名可以正确聚合，并通过最终验证。

> 原文 Definition 3.1 的正确性公式中将 PartialVerify 的第一个参数写成了 crs
>
> 这里按照同一定义的算法接口及 Construction 3.2，统一为 vk 或对应用户的 vk。

### Static unforgeability

本文要求注册密钥模型下的静态不可伪造性（Static Unforgeability in the Registered-Key Model）。敌手预先确定策略、挑战消息 $m^*$ 和被腐化用户集合 $C$，且 $\varphi(C)=0$。敌手成功伪造挑战消息聚合签名的概率必须可忽略。具体安全游戏及归约暂不展开。

### Succinctness

聚合验证密钥和聚合签名的大小均由 $\operatorname{poly}(\lambda,\log N)$ 界定，因此验证时间也由该量界定。

## 3.1 Constructing Distributed Monotone-Policy Signatures

本节给出基于配对群的具体构造（Construction 3.2），安全性依赖 N-extended Bilinear Diffie-Hellman 假设。假设的形式化定义及其在通用群模型中的困难性分析见完整版 [71]。

### 基本参数

- $\operatorname{GroupGen}$：素数阶双线性群生成算法，群阶为 $p=p(\lambda)$。
- $N=N(\kappa)$：策略涉及的用户数量。
- $W=W(\kappa)$：one-use LSSS 矩阵的宽度。
- $\varphi=M\in\mathbb Z_p^{N\times W}$：策略对应的秘密共享矩阵。
- $\mathbf m_i^T$：矩阵 $M$ 的第 $i$ 行。
- $\mathcal M={\mathbb Z_{p(\lambda)}}_{\lambda\in\mathbb N}$：消息空间。

以下依次说明七个算法。

### Setup

输入 $1^\lambda,1^\kappa$，生成双线性群描述：

$\mathcal G=(G,G_T,p,e)\leftarrow\operatorname{GroupGen}(1^\lambda) $

随机采样：

$\begin{aligned} g&\overset{r}{\leftarrow}G\setminus\{1\},\\ u,h&\overset{r}{\leftarrow}G,\\ c_i&\overset{r}{\leftarrow}\mathbb Z_p^*,\quad i\in[N],\\ \mathbf s&\overset{r}{\leftarrow}\mathbb Z_p^W. \end{aligned} $

计算 $B=e(g,g)^{s_1}$，输出公共参考字符串（原文式 3.1）：

$\begin{aligned} \mathrm{crs}=\bigl(&\mathcal G,g,B,u,h,\\ &\{g^{c_i},g^{1/c_i},g^{c_i\mathbf s}\}_{i\in[N]},\\ &\{g^{c_i/c_j},g^{(c_i/c_j)\mathbf s}\}_{i\ne j\in[N]}\bigr). \end{aligned} $

其中向量指数表示逐分量计算，例如 $g^{c_i\mathbf s}=(g^{c_i s_1},\ldots,g^{c_i s_W})$。

### KeyGen

每个用户输入 CRS，独立采样签名秘密 $\alpha\overset{r}{\leftarrow}\mathbb Z_p$，计算聚合提示中的两个部分：

$\begin{aligned} \forall i\in[N]:\quad v_i&=(g^{c_i})^\alpha,\\ \forall i\ne j\in[N]:\quad w_{i,j}&=(g^{c_i/c_j})^\alpha. \end{aligned} $

定义 $A=e(g,g)^\alpha$，输出：

$\begin{aligned} vk&=(\mathcal G,g,u,h,A),\\ ht&=(\{v_i\}_{i\in[N]},\{w_{i,j}\}_{i\ne j\in[N]}),\\ sk&=(vk,\alpha). \end{aligned} $

### Sign

输入 $sk=(vk,\alpha)$ 和消息 $m\in\mathbb Z_p$，随机采样 $r\overset{r}{\leftarrow}\mathbb Z_p$，输出个体 BB 签名：

$\sigma=(g^r,g^\alpha(u^mh)^r). $

### PartialVerify

输入 $vk=(\mathcal G,g,u,h,A)$、消息 $m$ 和签名 $\sigma=(\sigma_1,\sigma_2)$，检查：

$A\cdot e(\sigma_1,u^mh)\stackrel{?}{=}e(g,\sigma_2). $

成立则输出 $1$，否则输出 $0$。

### Preprocess

输入 CRS、策略 $\varphi=M$ 和全部指定用户的验证密钥及聚合提示。

为了区分用户与提示内部索引，将第 $\ell$ 个用户的提示记为

$ht_\ell=(\{v_{\ell,i}\}_{i\in[N]},\{w_{\ell,i,j}\}_{i\ne j\in[N]}). $

首先计算包含用户密钥和策略信息的 $z$：

$z=\prod_{\ell\in[N]}g^{\mathbf m_\ell^T(c_\ell\mathbf s)}v_{\ell,\ell}. $

然后对每个 $\ell\in[N]$ 计算交叉项：

$w_\ell=\prod_{\substack{i\in[N]\\i\ne\ell}}w_{i,i,\ell}\cdot g^{\mathbf m_i^T((c_i/c_\ell)\mathbf s)}. $

这里的乘积对整个因子进行连乘。上述两个计算均只需要 CRS、策略矩阵和公开聚合提示，不需要知道用户私钥或 CRS 中的秘密指数。

最后输出：

$\begin{aligned} vk_\varphi&=(\mathcal G,g,u,h,B,z),\\ ak_\varphi&=(\mathcal G,M,z,\{g^{1/c_\ell},w_\ell\}_{\ell\in[N]}). \end{aligned}$

该算法是确定性的。

### Aggregate

输入聚合密钥 $ak_\varphi$ 和参与用户集合 $S\subseteq[N]$ 的个体签名 $\sigma_\ell=(\sigma_{\ell,1},\sigma_{\ell,2})$。

首先检查 $S$ 是否满足策略 $M$，如果不满足则输出 $\bot$。否则找到重构向量 $\boldsymbol\omega\in\mathbb Z_p^N$，满足

$\boldsymbol\omega^TM=\mathbf e_1^T,\qquad \omega_\ell=0\quad\forall\ell\in[N]\setminus S, $

其中 $\mathbf e_1^T=(1,0,\ldots,0)$。

计算三个聚合签名分量：

$\begin{aligned} \sigma_{\mathrm{agg},1}&=\prod_{\ell\in S}\sigma_{\ell,1}^{\omega_\ell},\\ \sigma_{\mathrm{agg},2}&=\prod_{\ell\in S}\left(\sigma_{\ell,2}^{\omega_\ell}w_\ell^{\omega_\ell}\right),\\ \sigma_{\mathrm{agg},3}&=\prod_{\ell\in S}(g^{1/c_\ell})^{\omega_\ell}. \end{aligned} $

输出

$\sigma_{\mathrm{agg}}=(\sigma_{\mathrm{agg},1},\sigma_{\mathrm{agg},2},\sigma_{\mathrm{agg},3}). $

该算法是确定性的。

### Verify

输入聚合验证密钥 $vk_\varphi=(\mathcal G,g,u,h,B,z)$、消息 $m\in\mathbb Z_p$ 和聚合签名，检查原文式（3.2）：

$B\cdot e(g,\sigma_{\mathrm{agg},2})\stackrel{?}{=}e(\sigma_{\mathrm{agg},1},u^mh)\cdot e(z,\sigma_{\mathrm{agg},3}). $

等式成立则输出 $1$，否则输出 $0$。

至此，会议版的具体签名构造结束。构造的正确性分析、安全归约、使用幂次压缩 CRS、分布式单调策略加密及门限策略优化的完整形式化构造均见完整版 [71]，这里不再展开。

完整版：https://eprint.iacr.org/2025/1547
