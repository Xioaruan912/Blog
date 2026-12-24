之前我们学习过了 SIS格 下面进入 LWE格，并且把LWE问题导入格中

# LWE Lattice

首先我们回顾一下 LWE难题

![image-20261210144144642](https://raw.githubusercontent.com/Xioaruan912/pic/main/20261210144144740.png)

> LWE 带有4个参数 $(n,m,q,B)$，
>
> - 随机选择一个秘密 $s \in_R Z_q^n$
> - 随机选择一个误差 $e \in_R [-B,B]^m$
> - 随机选择一个矩阵 $A \in_R Z_q^{m \times n}$
>
> 基于上述内容计算一个等式 $b=As+e (\bmod q)$
>
> 我们需要找到满足等式的$z$

那么 LWE 的困难性就是寻找到这个 向量$z$



下面我们给出 LWE Lattice 的定义，依旧是没说明他是满足格的，他现在**只是一个满足等式的整数集合**

![image-20261210144720892](https://raw.githubusercontent.com/Xioaruan912/pic/main/20261210144721298.png)

> 使用一个符号$L_A$标识满足等式的向量$y$的集合，这个集合所有的$y$ 都满足 $Az=y(\bmod q)$
>
> - 其中 $z$ 是可以任意选择的

无论$z$ 如何选择，只要确定下来，并且$y$ 可以满足等式，那么向量$y$ 就是在格中



那么下面我们和 SIS格一样 证明他是一个整数格，他是满秩格，他是 $q$ -元格

# LWE格是整数格

首先说明他是整数格，和SIS格一样，满足三个条件：非空，封闭和离散，就可以说明他是一个离散加法子群

从而满足格定义

- 非空：取$z=0$，就有 $y=0$，所以一定有零向量
- 加法封闭：两个满足条件的向量相加，仍然满足条件
- 取负封闭：一个满足条件的向量取负，仍然满足条件
- 离散：所有向量都属于 $\mathbb Z^m$，都是整数，所以间隔一定为1 离散的

这里都比较简单，并且你可以自己依据LWE格定义证明出来，所以不再说明

# LWE是满秩格

那么下面说明满秩，依旧是使用子格说明，并且如果子格是满秩的，那么LWE格至少是满秩的
$$
q\mathbb Z^m=\{qx:x\in\mathbb Z^m\}
$$
这里依旧是说明 是 $q$ 倍向量的集合

我们改写写为 
$$
d=qx
$$
我们现在需要说明 $d$ 是 $L_A$ 的点 也就是代入验证

我们之前说了 LWE格 的$z$ 可以任意取值
$$
L_A=\{y\in\mathbb Z^m:
Az=y\pmod q,\ \text{某个 }z\in\mathbb Z^n\}
$$
现在我们直接取特殊值 $z=0$ ，现在把$d=qx \in  q\mathbb Z^m$ 代入LWE格中，检查他是否在LWE格中

显然有 $ qx\equiv0\pmod q $ 所以 $ A\cdot0\equiv qx\pmod q $ 成立

那么这里说明的是 $z=0 $ 构建出的格 是 $L_A$的子格，并且这个特殊子格是满秩的

由于只要有子格是满秩，那么$L_A$ 就满秩，从而证明出来 $L_A$ 满秩



# LWE的格基和体积

现在我们知道了 LWE格的定义，他是满秩的 并且知道了确实是一个格

下面我们需要知道他的格基，我们对原始随机矩阵进行一些修改 以便达到我们的格基

那么依旧和SIS格类似，我们拆分原始的 矩阵$A \in_R Z_q^{m\times n}$ 简化

现在拆分为两个部分
$$
A=
\begin{pmatrix}
A_1\\
A_2
\end{pmatrix}
$$
其中 $A_1 \in Z_q^{n \times n}$ 和$A_2 \in Z_q^{(m-n) \times n}$

现在我们**假设 $A_1$ 在 模$q$ 下可逆**

我们构造出一个新的矩阵
$$
D_2=A_2A_1^{-1}\pmod q
$$
最后就可以构造出 LWE格的格基矩阵
$$
D=
\begin{pmatrix}
I_n&0\\
D_2&qI_{m-n}
\end{pmatrix}
$$


为什么这样？

我们把$A$ 改造 那么对我们需要找的 $y$ 也改造 $y= \begin{pmatrix} y_1\\ y_2 \end{pmatrix} $

其中  $y_1 \in Z^n$ 和$y_2 \in Z^{m-n}$

由于 $y\in L_A$ 所以我们可以说明满足上述等式
$$
\begin{cases}
y_1=A_1z\pmod q\\
y_2=A_2z\pmod q
\end{cases}
$$
在之前我们说了 $A_1$ 可逆 那么我们可以计算出 $ z=A_1^{-1}y_1\pmod q $

现在代入$ y_2=A_2A_1^{-1}y_1\pmod q $

在上面我们定义了 一个新的矩阵 $D_2=A_2A_1^{-1}\pmod q $

所以可以完全转化为
$$
y_2 =D_2y_1\pmod q
$$
由于是同余的，也就是说 是 $q$ 的整数倍 这个整数 $c\in\mathbb Z^{m-n}$

于是得到了
$$
y_2=D_2y_1+qc
$$
现在我们写成矩阵相乘的形式
$$
\begin{pmatrix}
y_1\\
y_2
\end{pmatrix}
=
\begin{pmatrix}
I_n&0\\
D_2&qI_{m-n}
\end{pmatrix}
\begin{pmatrix}
y_1\\
c
\end{pmatrix}
$$
可以发现 后面的 $y_1,c$ 都是整数向量 前面不就是我们的基 $D$

这里不就是格 的定义吗

> $y_1,y_2$ 是格内点
>
> $D$ 是一个矩阵
>
> $y_1,c$ 是整数向量
>
> 满足格内点是基的整数线性组合

那么我们还可以计算出 $L_A$ 的体积 使用 格体积公式
$$
vol(L_A)=\det(D)=q^{m-n}\neq0
$$



# LWE和BDD

这里会讲 LWE 和 格上一个难题关联起来，从而让 LWE 和格联系起来

我们再次回顾 LWE难题
$$
b=As+e\pmod q
$$
知道 $b,A$找到满足上述等式的$s$

我们的 LWE格定义如下：
$$
L_A=\{y\in\mathbb Z^m:
As\equiv y\pmod q,\ \exists s\in\mathbb Z^n\}
$$
只要是满足后面等式的$y$  都属于格 ，下面我们把LWE和LWE格联系起来

我们可以基于 LWE格 把 $As$ 替换为 $y$ （**基于LWE难题中真正的 秘密$s$ 代入到 LWE格中**）

那么 LWE难题可以变为：
$$
b=y+e\pmod q
$$
我们移项可以得到
$$
b-y=e \pmod q
$$
开始计算欧几里得范数
$$
\|b-y\|_2=\|e\|_2\leq\sqrt m B
$$
后面的 $\sqrt m B$  是因为我们说明误差都不允许超过 $[-B,B]^m$

那么到这里 上述公式证明了 **我们要寻找的格点** $y$**，距离已知向量** $b$ **很近**

![image-20261210155153296](https://raw.githubusercontent.com/Xioaruan912/pic/main/20261210155153461.png)

那么如果我们成功找到了满足离$b$ 很近的唯一格点 $y$ 就可以解决LWE问题，基于 LWE格的定义：
$$
As\equiv y\pmod q
$$
可以发现由于没有误差，我们可以直接恢复出 秘密$s$ 从而解决LWE问题

那么这个时候 我们把等式的 LWE问题 转化到了 格上求离 $b$ 近的格点问题了

上述难题就是 BDD难题

##  Bounded Distance Decoding（有界距离解码）

他的定义是：

![image-20261210155346130](https://raw.githubusercontent.com/Xioaruan912/pic/main/20261211092115122.png)

> - 一个格 $L=L(D)$
> - 一个已知向量 $b$
> - 一个距离上限 $\alpha$
>
> 保证在距离$b$不超过$ \alpha$的范围内，存在唯一的格点$y$

那么他主要找的就是 离 $b$ 很近的一个格点，从而解决 LWE难题

那么现在我们思考 能不能 把 $BDD_a $转化到 SVP问题上



# BDD to SVP

上面我们说明了  $BDD_a$ 难题是什么，主要是找到距离内的格点，并且是要唯一的，满足等式
$$
\|b-y\|_2\leq\alpha
$$
我们为了 让 BDD 转移到 SVP 上 

可以构建一个新的格 $L'$ 他的格基 $D'= \begin{pmatrix} D&-b\\ 0&\alpha \end{pmatrix} $

可以发现维度上升到 $m+1$

那么在格中的构建一个特殊向量表示为：
$$
v'=
\begin{pmatrix}
v-cb\\
c\alpha
\end{pmatrix}
$$
其中 $v\in L,\quad c\in\mathbb Z $



那么我们看如何把BDD转化到SVP上

现在令：
$$
v=y,\quad c=1
$$
那么在新格中就存在一个向量
$$
\widetilde v=
\begin{pmatrix}
y-b\\
\alpha
\end{pmatrix}
$$
**可以发现这里把 BDD难题 $y-b$ 嵌入到了矩阵中** 这样就可以通过新格解决SVP 从而解决 BDD

下面我们只需要证明，满足条件情况下，这个就是最短向量，那么不就说明 这个时候 $y-b$ 最近吗

他的长度为
$$
\|\widetilde v\|_2
=
\sqrt{\|y-b\|_2^2+\alpha^2}
\leq\sqrt2\alpha
$$
我们从 SVP问题可以知道 新格的最短向量就是  $\lambda_1(L')$ ：
$$
\lambda_1(L')\leq\sqrt2\alpha
$$
我们希望 **新格中我们构造出来的特殊向量，比原来格** $L$ **中任何非零向量都短**

所以约定  $\alpha<\lambda_1(L)/\sqrt2$

从而就有 $\lambda_1(L')<\lambda_1(L)$

那么到这里 我们可以说明的是 新格的这个向量比原始格的最短非零向量更短 

主要是基于条件    $\alpha<\lambda_1(L)/\sqrt2$，但是我们还没说明 这个向量是新格的最短非零向量

下面可以证明：

对于新格中最短非零向量 只可以是
$$
\pm
\begin{pmatrix}
y-b\\
\alpha
\end{pmatrix}
$$
这里的证明比较繁琐，需要证明$c=0,c\ge2$ 的情况的矛盾性，然后说明 $c=1,c=-1$ 的合理性

那么这个转换方法就是 **Primal Attack using a Kannan Embedding**

# LWE困难性

在2005年 Regev 证明了 平均情况下的LWE困难性

说明了 如果 SIVP 是困难的 那么 LWE 是平均情况下困难的

具体内容可以去看 2005年的 Regev的 LWE论文

那么到这里 LWE 其实差不多就结束了 都是依据类似SIS的说明过程
