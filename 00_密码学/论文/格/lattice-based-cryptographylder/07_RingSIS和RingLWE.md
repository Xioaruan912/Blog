上面我们学习了什么是环 什么是循环格和反循环格

下面我们进入 Ring SIS

# Ring SIS

这个结构在2006年提出的

我们一般都使用反循环格定义RingSIS

定义如下：

![image-20261215183108027](https://raw.githubusercontent.com/Xioaruan912/pic/main/20261215183108161.png)

> 和SIS一样具有4个参数 $RingSIS(n,\ell,q,B)$：
>
> - 随机选择 $a_1,a_2,...a_\ell \in_RR_{q'}$ 
> - 满足的公式为：$a_1z_1+a_2z_2+..+a_\ell z_\ell=0 (\bmod q)$
> - 要求所有的 $|z_i| \le B$ 并且不可以全部都是0
>
> 我们需要找到满足上述条件的所有 $z_i$

需要说明的是 如果我们找到了 所有的$z=(z_1,z_2,..,z_\ell)$ 并且确实是解

那么 $xz=(xz_1,xz_2,..,xz_\ell)$ 也是解

我们看 如果我们找到了 说明存在$z_i$ 满足 $a_1z_1+a_2z_2+..+a_\ell z_\ell=0 (\bmod q)$

那么我们对此乘上$x$ 可以发现 $xa_1z_1+xa_2z_2+..+xa_\ell z_\ell=0 (\bmod q)$

依旧是满足的 $a_1(xz_1)+a_2(xz_2)+..+a_\ell (xz_\ell)=0 (\bmod q)$

但是这里其实有一个条件不一定满足 就是
$$
\|xz_i\|_\infty\leq B
$$
等后续我们说明 Ring SIS 架构的时候会解释

# RingSIS矩阵表达形式

下面我们可以尝试通过 反循环矩阵设立RingSIS

我们对所有的$a_i$ 构建出以其为生成元的理想，然后得到对应的反循环矩阵
$$
A=[\overline{\operatorname{circ}}(a_1)
\mid\cdots\mid
\overline{\operatorname{circ}}(a_\ell)]_{n\times m}
$$
由于$z_i$ 全部都是未知数 展开后如下： $z_i(x)=z_{i,0}+z_{i,1}x+\cdots+z_{i,n-1}x^{n-1} $ 

我们基于多项式和向量对应的关系，转化到向量上（每个多项式）：
$$
\mathbf z_i=
\begin{pmatrix}
z_{i,0}\\
z_{i,1}\\
\vdots\\
z_{i,n-1}
\end{pmatrix}
$$
下面我们把所有的多项式向量拼接起来
$$
\mathbf z=
\begin{pmatrix}
\mathbf z_1\\
\mathbf z_2\\
\vdots\\
\mathbf z_\ell
\end{pmatrix}
$$
于是我们就可以完美转化上述RingSIS到矩阵表达形式上
$$
A\mathbf z=0\pmod q
$$
那么对于RingSIS求解问题就完全转化为：
$$
\begin{cases}
A\mathbf z=0\pmod q\\
\mathbf z\in[-B,B]^m\\
\mathbf z\neq0
\end{cases}
$$
所以其实Ring SIS 可以看作SIS 但是其矩阵是反循环矩阵的特殊形式

原始论文中 Lyubashevsky 和 Micciancio 的证明结果说明了：

平均情况下求解 Ring-SIS，至少与最坏情况下求解反循环格上的近似最短向量问题一样困难

# RingSIS example

下面可以给出一个 RingSIS的例子

> - $q=59$
> - $n=4$
> - $f(x)=x^4+1$
> - $R_q=Z_{59}[x]/x^4+1$
> - $\ell=3$
> - $B=2$

下面我们随机选择 $a_i$
$$
a_1=(10,0,16,51)^T
a_2=(41,10,54,16)^T
a_3=(11,17,39,5)^T
$$
那么我们要解决的问题就是 找到 $z_1,z_2,z_3 \in R_q$ 使得$a_1z_1+a_2z_2+a_3z_3=0$ 成立 并且 $|z_i| \le 2$

基于Ring 的循环矩阵转化 我们可以得到$a_i$ 对应的组合循环矩阵
$$
A=
\left(
\begin{array}{rrrr|rrrr|rrrr}
10&8&43&0&41&43&5&49&11&54&20&42\\
0&10&8&43&10&41&43&5&17&11&54&20\\
16&0&10&8&54&10&41&43&39&17&11&54\\
51&16&0&10&16&54&10&41&5&39&17&11
\end{array}
\right)
$$
那么下面就是线性方程组求解问题

利用高斯消元简化矩阵
$$
A'=
\begin{pmatrix}
1&0&0&0&48&6&43&45&7&3&58&57\\
0&1&0&0&14&48&6&43&2&7&3&58\\
0&0&1&0&16&14&48&6&1&2&7&3\\
0&0&0&1&53&16&14&48&56&1&2&7
\end{pmatrix}
$$
我们可以发现 循环矩阵的 秩 最少是 $n=4$ 因为前面具有4个线性无关的向量个数

所以我们有 8个自由变量和4个依赖变量

下面我们为4个变量构建等式
$$
\begin{aligned}
r_1={}&11r_5+53r_6+16r_7+14r_8\\
&+52r_9+56r_{10}+r_{11}+2r_{12}
\end{aligned}

$$

$$
\begin{aligned}
r_2={}&45r_5+11r_6+53r_7+16r_8\\
&+57r_9+52r_{10}+56r_{11}+r_{12}
\end{aligned}
$$

$$
\begin{aligned}
r_3={}&43r_5+45r_6+11r_7+53r_8\\
&+58r_9+57r_{10}+52r_{11}+56r_{12}
\end{aligned}
$$


$$
\begin{aligned}
r_4={}&6r_5+43r_6+45r_7+11r_8\\
&+3r_9+58r_{10}+57r_{11}+52r_{12}
\end{aligned}
$$
按理来说 我们基于上述等式 确定8个自由变量后就可以得到解

但是我们说明了 我们要的4个依赖变量需要满足 $\le B$ 

这个就是问题的难点，基于上述等式 我们可以求解，但是对于解 不一定满足我们要求

解共有 
$$
59^8\approx1.468\times10^{14}
$$
个可能

那么在上述 146 万亿个解中 只存在 24个满足条件的解——可以发现难度之大

我们选 选出一个解
$$
z_1=(1,2,-1,2,-1,2,0,-2,1,0,0,0)
$$
由于之前说过 $z$ 是一个解 那么 $xz$ 也是 所以我们可以得到多个循环
$$
z_2=(1,1,0,0,-2,-2,0,0,-2,2,-1,2)
$$

$$
z_3=(1,2,-2,1,-1,2,2,0,0,2,2,-2)
$$

我们只需要验证 $z_1$ 即可

我们下面把向量转化为多项式，验证其大小是否在规定范围内，并且满足等式即可



# 构建抗碰撞单向函数

我们之前基于 循环格 构建了一个单向函数，他满足压缩和单向，但是不满足碰撞

因为循环矩阵存在第一行乘上单位向量恒等的性质

下面我们介绍基于 反循环格构建的单向函数，其具有抗碰撞性质

我们现在初始化 设立使用反循环环作为初始化条件

![image-20261215192404026](https://raw.githubusercontent.com/Xioaruan912/pic/main/20261215192404080.png)

哈希函数计算方式依旧和之前一样

我们下面说明 如果 Ring SIS 是困难的，那么这个哈希函数具有抗碰撞性

攻击者的目的是找到两个不同的输入 
$$
z,z'\in\{0,1\}^m
$$
使得哈希输出相同

和之前一样 如果哈希相同 下面式子成立
$$
A(z-z')\equiv0\pmod q
$$
下面我们构造向量 $r=z-z'$

那么问题转化到 
$$
Ar\equiv0\pmod q
$$
由于 $z,z'$ 都是二进制 那么对于 $r$ 取值就只有
$$
r\in\{-1,0,1\}^m
$$
那么现在我们就可以说明 $|r|\le B$

下面我们收拾我们现在有的内容
$$
\begin{cases}
Ar=0\pmod q\\
\|r\|_\infty\leq1\\
r\neq0
\end{cases}
$$
**我们通过寻找哈希函数的碰撞，恰好得到了一个 $B=1$ 的 Ring-SIS 问题的解！**

但是我们说过 Ring SIS 是困难的， 所以不可能存在这个碰撞 归约完毕

# RingSIS vs SIS

可以发现 我们把SIS的矩阵转化到反循环矩阵

原始SIS 只需要存储 $mn$ 个元素

但是Ring SIS 需要存储 $m$ 个元素 因为都可以通过循环得到

# RingLWE

RingLWE是在2010年提出的

我们使用$ S_B$ 表示多项式环基于反循环多项式构建 $R_q=Z_q[x]/(x^n+1)$

并且系数都是在 $[-B,B]$ 中

下面就是 RingLWE的定义

![image-20261215193112870](https://raw.githubusercontent.com/Xioaruan912/pic/main/20261215193112914.png)

> 随机选择一个 $s\in_R R_q$
>
> 随机选择误差 $e_1,e_2,...,e_k \in_R S_B$
>
> 随机选择向量 $a_1,a_2,....,a_k \in_R R_q$
>
> 需要计算等式 $b_i=a_is+e_i \in R_q$
>
> 我们给定 $a_i$ 和 $b_i$ 找到满足条件的$s$

下面我们依旧可以转化到矩阵表达上

我们使用反循环矩阵 竖着拼接
$$
A=
\begin{pmatrix}
A_1\\
A_2\\
\vdots\\
A_k
\end{pmatrix}
$$
所有误差也是
$$
\mathbf e=
\begin{pmatrix}
\mathbf e_1\\
\mathbf e_2\\
\vdots\\
\mathbf e_k
\end{pmatrix}
$$
那么我们等式就可以完全转化为
$$
\underbrace{
\begin{pmatrix}
A_1\\
A_2\\
\vdots\\
A_k
\end{pmatrix}
}_{kn\times n}
\underbrace{\mathbf s}_{n\times1}
+
\underbrace{
\begin{pmatrix}
\mathbf e_1\\
\mathbf e_2\\
\vdots\\
\mathbf e_k
\end{pmatrix}
}_{kn\times1}
=
\underbrace{
\begin{pmatrix}
\mathbf b_1\\
\mathbf b_2\\
\vdots\\
\mathbf b_k
\end{pmatrix}
}_{kn\times1}
\pmod q
$$
简写为 
$$
A\mathbf s+\mathbf e=\mathbf b\pmod q
$$
Ring-LWE 是矩阵$A$具有特殊结构的 LWE 问题

RingLWE 的安全 在论文中被证明 如果 LWE是安全的那么就具有安全

平均情况下求解 Ring-LWE，至少与使用量子计算机求解最坏情况下反循环格上的 $\operatorname{SIVP}_\gamma$ 问题一样困难

最后我们给出基于 RingLWE 的PKE

![image-20261215194752759](https://raw.githubusercontent.com/Xioaruan912/pic/main/20261215194752904.png)

可以发现 这里加密的就不再是单个比特了

那么到这里 RingSIS和RingLWE 就结束了