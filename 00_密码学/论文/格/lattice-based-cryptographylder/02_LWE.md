这里我们进入 LWE难题，LWE也是格密码的一个主要难题

首先我们会说明 LWE定义 然后给出两个变种LWE ，然后说明一下 基于LWE构建的PKE（公钥密码体系方案）

在开始之前 我们约定一下数学内容：

- $ Z_q=\{0,1,2,3,....,q-1\}$ 对于在$Z_q$ 内部的运算 都需要模$q$
- $x \in_R S$ 代表$x$ 是从 $S$ 中随机采样的，满足均匀分布
- 所有的向量都是列向量

# LWE

LWE是 *Regev* 在 2005年提出的

![image-20261207211220124](https://raw.githubusercontent.com/Xioaruan912/pic/main/20261207211220178.png)

> LWE （Learning With Error）包含四个参数 $(m,n,q,B)$ 
>
> - $q$ 是素数
>
> - $s\in_R Z_q^m$
> - $s\in_R [-B,B]^m$，并且$B << q/2$
> - $A\in_R Z_q^{m \times n}$ 这里需要注意 LWE的A 是 $m \times n$ 矩阵 在 SIS中 A是 $n \times m$
> - 向量 $b=As+e(\bmod q) \in Z_q^m$
>
> LWE要求找到目标 $s$ 满足上述内容

这里增加了一个$ Error：e$ 也就是误差，并且误差的取值的范围要小

![image-20261207211548064](https://raw.githubusercontent.com/Xioaruan912/pic/main/20261207211548090.png)

## LWE例子

这里我们给出一个 简单的 LWE例子 来说明 LWE 难题如何解决（因为小所以可以解决）

- $m=5$
- $n=3$
- $q=31$
- $B=2$

初始化 LWE 实例 随机选择  矩阵$A=
\begin{pmatrix}
11 & 3 & 27\\
12 & 21 & 7\\
6 & 23 & 30\\
5 & 6 & 2\\
21 & 0 & 14
\end{pmatrix}$ 和 向量$b=\begin{pmatrix}
25\\
25\\
12\\
29\\
17
\end{pmatrix}$

目标是：找到 $s\in Z_{31}^3$ 和 $e \in [-2,2]^5$ 满足 $b=As+e\pmod q$

我们通过遍历可以得到三个解——不是一个唯一解

$ s_1=(2,11,7)^T$    $ e_1=(-2,0,2,1,1)^T $

$s_2=(27,13,16)^T$ $e_2=(1,-2,1,1,1)^T $

$s_3=(30,9,5)^T $ $e_3=(-2,-1,2,1,-1)^T  $

实际上 我们无法保证 基于公开信息可以计算出唯一的 秘密 s 和 e

因为我们使用了误差e 让他偏移 那么就有可能出现重合问题——所以我们必须要对 LWE的参数慎重选择 从而让LWE解唯一

## 对于参数的选择

我们先要确定 什么会影响解的唯一性的产生

参数就是那四个  $(m,n,q,B)$ 

### B

如果 $B=0$ 那么就会导致$ e=0$ 从而误差消失，变化为一个确定等式，导致LWE难题被高效解决

如果 $B=(q-1)/2$，那么在信息论中，找到$s$ 是不可能的——也就是传输完成后**无法解密**

这个情况下 **误差已经可以取模空间中的任何值** 

那么会导致 无论的你秘密 $s$ 选择什么，总可以找到一个误差$e$ 使得等式  $b=As+e(\bmod q) \in Z_q^m$ 成立

也就是说 $b $ 是完全均匀的——看上去很完美，符合完美安全

我们可以给个例子查看：

> 模7情况下，我们的 误差e 分布假设为 {0,1,2,3,4,5,6} 
>
> 也就是满足了整个模空间 ，那么我们观察 $b=As+e(\bmod q) $ 
>
> 无论 $s$ 取什么值，我们都可以依据相同的概率输出 不同的 $b$——**无论 s 取什么值，b 都是均匀随机的**
>
> 从概率的角度可以认为 和 $s$ 无关了  $P(b\mid s,A)=P(b\mid A)$ 

所以可以发现 $B$不可以太大 否则无法解密，也不能太小 否则LWE可以被高效解决

所以我们设立： $B< q/4$

**Arora–Ge 攻击**：

如果$B$相对于$ \sqrt n$ 增长得太慢，并且样本数量$m$足够大，那么攻击者可以使用 Arora-Ge 攻击，在次指数时间内求解 LWE

这里具体解释下 Arora-Ge 攻击：

我们知道 对于误差 $e$ 我们约束其取值只能在 $[-B,B]^m$ 中 也就是误差的取值其实是有限的

我们可以构造一个连乘等式
$$
f(x)=\prod_{j=-B}^{B}(x-j)
$$
直观可以理解，对于连乘 如果 输入 $x$ 是一个合法误差，那么一定会存在一个 $x-j=0$ 使得$f(x)=0$ 成立（因为是连乘，只要有一个满足，结果就是0）

我们在LWE中构造出 误差的计算等式 $e=b-As (\bmod q)$ 于是我们可以把等式代入
$$
f(b-As)=0(\bmod q)
$$
可以发现 我们成功把误差多项式 转化为了 带有秘密参数的多项式，下面敌手只需要做下面的事情就可以攻击：

1. 不断收集LWE样本
2. 每个样本都构造秘密参数$s$ 多项式 $f(b_i-As_i)=0(\bmod q)$
3. 利用多项式方程组求解技术，尝试恢复$s$

那么我们把这些攻击步骤转化为数学语言就说明：

- $B=o(\sqrt n)$ 的意思就是$B$ 太小
- $m\gg n$ 的意思就是 可以收集多个多项式，远大于秘密向量维度



所以对于$B$ 的选择 既不能让误差太小，也不能让误差大到完全掩盖秘密，还需要考虑解密正确性

### m和n 

对于参数 $m$ 和$n$ 控制向量和矩阵的维度

如果$m \gg n$ 那么就可以说 LWE 能够提高秘密解的唯一性：

我们知道 $m$ 控制方程个数，$n$控制秘密向量的维度，对于一个秘密 取值空间为 $q^n$

通过等式计算 $As$ 会映射到 空间 $q^m $ 上 如果 $m \gg n$ 那么会产生下面的样子	

![image-20261208135052933](https://raw.githubusercontent.com/Xioaruan912/pic/main/20261208135053051.png)

这个时候 我们还没有增加 误差$e$ 如果我们增加 就会转化为下面

![image-20261208135119199](https://raw.githubusercontent.com/Xioaruan912/pic/main/20261208135119244.png)

不唯一性是说，通过计算映射后，带有误差的会和其他映射 产生**重叠** 

但是只要我们不断增加 $m$ 使得空间变大，这种重叠就会变为可忽略——可以理解为从⚪ 转化为一个· 

![image-20261208135302398](https://raw.githubusercontent.com/Xioaruan912/pic/main/20261208135302458.png)

所以对于参数 $m$ 和 $n$ 很简单 我们约定 $m \gg n$

# DLWE-DecisionalLWE

下面我们说明一个 LWE的变种 DLWE——决策型LWE

![image-20261208135653217](https://raw.githubusercontent.com/Xioaruan912/pic/main/20261208135653290.png)

> DLWE 包含四个参数 $(m,n,q,B)$ 其中$q$ 是素数
>
> - $A \in_R Z_q^{m \times n}$
> - $s\in_R Z_q^n$
> - $e\in_R[-B,B]^m$ 并且 $B \ll q/2$
> - $b=As+e(\bmod q)$
> - $r\in_R Z_q^m$
>
> 现在抛出一个硬币决定 $c=b $ 还是 $c=r$ ——他们的选择概率是1/2
>
> 现在把 $(A,c)$ 交给参与者，需要以大于1/2的概率判断出 到底是 $c=b$ 还是 $c=r$

其实和 DH和 DDH 类似 主要是确定 不可区分性

下面我们需要证明 LWE 和  DLWE 等价，也就是判断：（下面是归约的符号）

- LWE $\ll$ DLWE
- LWE $\gg$ DLWE

首先我们证明 DLWE可以归约到 LWE上

给定一个 高效的解决 LWE的算法，并且得到 一个DLWE实例，我们需要构造 LWE的输入，解决LWE从而解决DLWE

1. 初始化DLWE实例$(A,c)$
2. 如果$c=b$ 那么$(A,c)$ 本质上是一个 LWE实例，所以高效解决LWE算法可以解决LWE问题得到答案
3. 如果$c \ne b$ 那么$(A,c)$ 本质上是随机采样，高效解决LWE算法无法解决随机采样得到LWE答案

所以可以依据LWE算法的输出，判断DLWE问题 从而实现归约

现在我们证明 LWE可以归约到 DLWE上

给定一个 高效解决DLWE的算法，并且得到一个LWE实例，我们需要构造DLWE的输入，解决DLWE从而解决LWE

1. 初始化 LWE 实例$(A,b)$ 其中 $b=As+e(\bmod q)$
2. 我们会使用 高效解决DLWE的算法 去检查我们 猜测的 $s=(s_1,s_2,\ldots,s_n)^T$是否满足——验证答案
3. 我们会一位一位进行猜测 首先是第一位 $s_1=d \in Z_q$
4. 再随机生成一个维度为$m$ 的向量 $\Delta \in_R Z_q^m$ 
5. 对原始矩阵 $A$ 的第一列元素加上 $\Delta$ 变为 $A'=\begin{pmatrix} |&|&|\\ a_1+\Delta&a_2&a_3\\ |&|&| \end{pmatrix}$
6. 同时修改公开的 $b'=b+d\Delta$

下面进行猜测

- 如果我们对 $d$ 的猜测是正确的  $A's$ = $As + \Delta s_1=As + d\Delta $

1. $b'=As+e+d\Delta$
2. $b'=A's+e$

可以发现 得到了一个 LWE实例

- 如果我们猜测$d$ 是错误的 也就是 $\ne s_1$ 那么$A's$ = $As + \Delta s_1 \ne As + d\Delta $
- 转化为 $b'=A's+e+(d-s_1)\Delta$ 不是一个合法的 LWE实例

于是 DLWE解决算法可以解决LWE难题，归约完毕



# SSLWE-ShortSecretLWE

下面介绍LWE的第二个变种，短秘密LWE

![image-20261208142407641](https://raw.githubusercontent.com/Xioaruan912/pic/main/20261208142407699.png)

> ssLWE具有四个参数 $(m,n,q,B)$
>
> - $s \in_R[-B,B]^n$
> - $e \in_R[-B,B]^m$ 
> - $B \ll q/2$
>
> 给定 随机矩阵 $A$ 和 $ b $ 找到满足条件的 $s$

可以发现 在 LWE的基础上 对$s$ 约束为短向量了

![image-20261208142551794](https://raw.githubusercontent.com/Xioaruan912/pic/main/20261208142551838.png)

我们依旧可以证明 ssLWE和LWE等价，并且ssLWE和DLWE等价

这里不再说明



下面我们探讨基于 LWE构建出的 PKE（公钥密码体系）

# PKE-LindnerLWEbase

他是 Kyber 方案的基石

Lindner 方案 是对单个比特的加密，它具有三个算法 `KeyGen` `Enc` `Dec` 

对于发送者 Alice 运行 KeyGen 产生自己的公钥和私钥：

- 随机选择 $s\in_R [-B,B]^n$ 和 $e\in_R [-B,B]^m$ ——使用ssLWE
- 随机产生一个矩阵 $A\in Z_q^{n\times n}$
- 计算 $b=As+e(\bmod q)$
- 公钥设立为$(A,b)$ 私钥设立为$s$

Bob使用Alice的公钥加密 一个消息 $m \in \{0,1\}$ ——单比特消息

- 随机选择 $r\in_R [-B,B]^n$ 
- 构建两个误差$ z\in_R [-B,B]^n$ 和 $z' \in_R[-B,B]$
- 计算两个密文组件 $c_1=A^Tr+z(\bmod q)$ 和 $c_2=b^Tr+z'+m\lceil q/2\rceil$
- 最后发送$c=(c_1,c_2)$

后面的 $m\lceil q/2\rceil$ 是对明文进行编码 尽可能拉开两个明文值之间的距离，避免误差影响解密

Alice收到Bob的密文后，使用自己的 私钥$s$ 解密

- $x=c_2-s^Tc_1\pmod q$
- 然后执行 $m=\operatorname{Round}_q(x)$，其中 $ \operatorname{Round}_q(x)= \begin{cases} 0,& |x\operatorname{mods}q|<q/4\\ 1,& \text{otherwise} \end{cases} $ 也就是判定输出的$x$ 到底归类到0还是1

那么本方案的安全来源于 ssLWE困难

这里具体内容 还是去看论文比较合理，我们只要知道可以基于 ssLWE 构建出我们的PQ的PKE算法

到这里 LWE结束

