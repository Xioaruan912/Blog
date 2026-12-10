# SISLattice

这里开始介绍 SIS难题和Lattice格的结合

首先回顾一下SIS 难题

![image-20261209182512265](https://raw.githubusercontent.com/Xioaruan912/pic/main/20261209182512407.png) 

> $SIS(n,m,q,B)$：
>
> 给定随机矩阵 $A \in_R Z_q^{n\times m}$ 还有一个 误差区间 $B\ll q/2$
>
> 寻找到一个 向量$z \in Z_q^m$ 
>
> 使得 $Az=0(\bmod q)$
>
> 其中要求 $z \ne 0$ 和 $z \in [-B,B]^m$

困难性是寻找满足条件的 短向量 $z$



下面介绍一个概念` SIS Lattice`  ——SIS格

**这里只是对SIS格定义，还没说明他是一个格，后续会证明**

![image-20261209182635069](https://raw.githubusercontent.com/Xioaruan912/pic/main/20261209182635100.png)

> 定义SIS Lattice $L_A^\perp$ 是一个整数集合：元素是$z \in Z^m$ 并且 是满足 $Az=0(\bmod q)$ 所构建的集合向量 
>
> 数学等式为 ：  $L_A^\perp = \{z\in Z^m:Az=0(\bmod q)\}$ 

**为什么要定义SIS格？**

为了把SIS难题转移到格上，SIS是一个数学难题，SIS格是一个整数向量集合

对于SIS难题 他要求满足三个条件：
$$
\begin{cases}
Az=0\pmod q\\
z\neq0\\
z\in[-B,B]^m
\end{cases}
$$
我们定义SIS格 使得所有满足第一个条件的 整数向量 构建出一个集合
$$
L_A^\perp=\{z\in\mathbb Z^m:Az=0\pmod q\}
$$
但是我们这里**没有约束 零向量和短向量**，只是说明满足这个公式的向量集合

所以和SIS的关系，简单来说 如下图：

![image-20261210090833907](https://raw.githubusercontent.com/Xioaruan912/pic/main/20261210090833968.png)

在后面我们会说明如何真正的使用SIS格去表示SIS难题，下面我们首先要证明SIS格是一个整数格

## 整数格的另一个定义

回顾格的定义

> 由实数域内线性无关向量 构建成的格基$B$ 
>
> 基于格基的整数线性组合的集合 就是格 $L$

那么这个定义其实我们很难入手，不知道如何把上面的SIS格转化到格定义中

这里我们引入格的另一个等价表示

> 格是实数空间中的一个**离散加法子群**

我们会解释 什么是离散 和什么是加法子群

- 所谓加法子群：满足三个条件
  - 集合非空
  - 如果$x,y\in L$  那么 $x+y\in L$ 
  - 如果 $x \in L$ 那么 $-x \in L$

也就是说 对子群内元素进行加法 减法，结果依旧是在集合中的

- 所谓离散：对于格中任意一个点$x$，都可以找到一个数$\epsilon $  使得以点$x$ 为中心，以$\epsilon $ 为半径的圆 只有一个格中点

比如下图：

![image-20261209183531632](https://raw.githubusercontent.com/Xioaruan912/pic/main/20261209183531658.png)

下面我们需要说明 SIS格满足这两个条件，那么就说明他是一个整数格

## SIS格是整数格

- 非空 满足：
  - SIS格 定义是   $L_A^\perp = \{z\in Z^m:Az=0(\bmod q)\}$  
  - 我们可以发现$z=0$ 一定满足，所以一定至少有零向量
- 加法封闭 满足：
  - 如果存在 $x,y \in L_A^{\perp}$
  - 依据定义满足 $Ax=0 (\bmod q)$  ，$Ay=0 (\bmod q)$ 
  - 计算$A(x+y) = Ax+Ay =0(\bmod q)$ 满足SIS格定义
  - 所以我们说 $x+y \in L_A^\perp$

- 减法封闭 满足：
  - 如果$x\in L_A^\perp$ 
  - 我们计算 $-Ax=-0(\bmod q)=0(\bmod q)$ 满足SIS格定义
  - 所以我们说 $-x \in L_A^\perp$

到这里我们说 SIS格 最少是一个加法子群

下面证明他的离散性

- 因为 $L_A^\perp \in Z^m$ 也就是里面都是整数
- 所以我们选择 $\epsilon =0.5$ 因为整数之间间隔都是1
- 直观理解就知道满足 离散性

所以最终结论 SIS格是一个整数格——也就是一个格

##  SIS格是满秩格

对于格来说 还有满秩的概念，在格的那文中，我说明了格我们探讨的默认都是满秩格

![image-20261209184858608](https://raw.githubusercontent.com/Xioaruan912/pic/main/20261209184858639.png)

直接说明 SIS格是一个满秩格，下面进行证明

首先我们引入一个符号
$$
q\mathbb Z^m=\{qx:x\in\mathbb Z^m\}
$$
这里是一个集合 只要是 $x\in \mathbb Z^m$ 得到的$x$ 乘上 $q$ 就认定是这个集合里面，所以可以理解为，是 $q的整数倍的向量集合$



现在我们在这个集合中任取任意向量 $z=qx$ 并且 $z \in \mathbb Z^m $

把这个点代入 SIS格中，如果输出的结果是一个 SIS格，就说明 是SIS格的子格

我们代入$Az=Aqx=qAx=0(\bmod q)$  ——这里是因为 $q \bmod q=0 $ 

可以发现满足SIS格定义，所以
$$
q\mathbb Z^m\subseteq L_A^\perp
$$
因为$z$ 是任意取的，所以不失一般性

说明了 $q\mathbb Z^m$ 是 $L_A^\perp$ 的子格

下面说明如何推出满秩，我们基于他的子格进行判断

我们下面可以很简单的判断 下面向量都属于 $q\mathbb Z^m$——只要是 $q倍$
$$
\begin{aligned}
v_1&=(q,0,\ldots,0)\\
v_2&=(0,q,\ldots,0)\\
&\vdots\\
v_m&=(0,0,\ldots,q)
\end{aligned}
$$
并且他们是线性无关的，那么说明 对于子格 $q\mathbb Z^m$ 来说 是满秩的

**子格都是满秩的 那么SIS格也就是满秩的**：

子格满秩说明子格存在 $m$ 个线性无关向量，那么对于 SIS格 至少也存在 $m$ 个线性无关向量

但是SIS格空间也只有$m$ 所以是满秩



### $q-ary $ 格 

一个向量是否属于 SIS 格，只取决于它模$q$后的结果
$$
z\in L_A^\perp
\iff
(z\bmod q)\in L_A^\perp
$$
比如我们的 $q=5$ 并且具有两个向量 $(1,2)$ 和 $(6,7)$

可以发现 $(6,7) \bmod 5= (1,2)$ 

如果 $(1,2)$ 属于 SIS 格，$(6,7)$也一定属于 SIS 格，反过来也成立

那么具有这种性质的格叫做 $q-ary $ 格 （q元格）

这里只是说明这个概念 后续好像没啥用



## SIS格体积上界

这里说明的是SIS的体积相关内容，首先我们可以使用上述子格去预估SIS格的上界

首先假设  $q\mathbb Z^m$ 的基坐标：
$$
qI_m=
\begin{pmatrix}
q&0&\cdots&0\\
0&q&\cdots&0\\
\vdots&\vdots&\ddots&\vdots\\
0&0&\cdots&q
\end{pmatrix}
$$
代入格体积公式
$$
vol(L) = |det(B)|
$$
可以得到   $q\mathbb Z^m$ 的体积是$q^m$

由于   $q\mathbb Z^m$  是 SIS格的子格，那么点的密度至少一样

对于体积 我们说明过 体积越小 越密集

**由于SIS格密集程度和子格是最少一样的，也有可能更加密集**——子格存在的，SIS 格中都存在，而 SIS 格还可能包含其他格点

所以这里是体积的上界
$$
\operatorname{vol}(L_A^\perp)\leq q^m
$$

## SIS格的体积

上面是可以基于 子格预估 格体积的上界，现在说明SIS格的体积如何计算出来

![image-20261209192627174](https://raw.githubusercontent.com/Xioaruan912/pic/main/20261209192627324.png)

> 这里直接说明 对于SIS格的体积其实是 秩数$n$ 的计算等式 $q^n$ 也就是 $\operatorname{vol}(L_A^\perp)=q^n$

下面开始证明

在上面的满秩格证明中，我们说明了 $L_A^\perp\subseteq\mathbb Z^m $ 并且双方都是满秩并且都是$m$

下面我们引用一个不证明的 群论定理（只要会用就可以了）
$$
\operatorname{vol}(L_A^\perp)
=\left|\mathbb Z^m/L_A^\perp\right|
$$
其中$\left|\mathbb Z^m/L_A^\perp\right|$ 表示的是商群

可以理解为 按照某个规则，把 $\mathbb Z^m$ 划分为多个部分，每个部分叫做一个 陪集

那么现在我们可以把 **格体积问题 转化为 陪集个数问题**



下面我们说两个数如何属于一个陪集

给定整数向量 $x,y$  

他们会产生两个陪集 $L_A^\perp+x $  和 $L_A^\perp+y $  ——可以看作是格的加法子群的偏移

依据 陪集性质 如果  $ x-y\in L_A^\perp $ 那么两个陪集相等

那么我们需要说明的就从**两个向量是否属于一个陪集变为了 $x-y $ 是否属于SIS格**

现在使用SIS格定义展开
$$
Ax-Ay\equiv0\pmod q
$$
所以可以得到
$$
Ax\equiv Ay\pmod q
$$
那么我们成功把两个向量是否属于一个陪集，转化到了模运算结果判断上：

**如果模$q$ 结果相同，那么就属于一个陪集**

**如果模$q$ 结果不相同，那么就不属于一个陪集**



基于上面得到的结论，我们就可以通过模运算全域得到陪集个数了

**也就是 计算 $ Ax\bmod q$ 有多少种不同的结果 就得到陪集个数**

那么现在转化为分析矩阵 我们知道矩阵 $A \in _R Z_q^{n \times m}$ 并且秩为$n$

那么对于$Ax \bmod q$ 可以 产生 $q^n$个不同结果 

那么对于陪集的产生个数就是 $q^n$ 

所以说得到 SIS格的体积就是 $q^n$ 
$$
\operatorname{vol}(L_A^\perp)=q^n
$$
证明完毕



## SIS格的格基

之前 我们都已经说明了 SIS格是一个 整数格并且说明了他的面积如何计算 还有秩数

那么我们没解决的是 **如何构造SIS格的格基？**

下面给出构建格基的步骤，我们回顾我们对SIS格的数学定义
$$
L_A^\perp = \{z\in Z^m:Az=0(\bmod q)\}
$$

### 简化矩阵A

其中矩阵$A \in_R Z_q^{n \times m}$ 

假设 $A$ 的前$n$列线性无关，那么我们运行高斯消元 转化为 $\widetilde A=[I_n|\overline A]$ 

其中 $I_n$ 是 $n \times n $ 单位矩阵 $\overline A$ 是行简化后的 $n \times (m-n)$ 矩阵

由于我们使用高斯消元，但是不会影响任何解相关内容，所以

$Az=0\pmod q \iff \widetilde Az=0\pmod q $

也就是这两个矩阵 本质上都满足SIS格定义，也就是说本质上这两个就是一个SIS格
$$
L_A^\perp=L_{\widetilde A}^\perp
$$
所以后续我们使用简化后的来研究SIS格就可以了



### SIS格基

下面我们直接给出 SIS格基的计算公式
$$
C=
\begin{pmatrix}
qI_n&-\overline A\\
0&I_{m-n}
\end{pmatrix}
$$
可以发现 $C$ 是一个 $m \times m$ 的矩阵

我们下面需要证明这个 矩阵就是SIS的格基

我们回顾 格基的定义 给定一组向量 $B=\{v_1,v_2,\ldots,v_m\}$

如果满足下面条件，那么这组向量就是格基：

- 向量各个线性无关
- 这些向量的所有整数线性组合，恰好能够生成整个格 $L$

那么现在我们得到了一个格，需要证明 一组向量 是否是格基 就需要验证

- 每个向量都属于格：这样才可以保证整数线性组合后结果全部在格内
- 每个向量都线性无关：格基的要求
- 向量生成的格和给定的判断的格体积相同：保证两个格完全相同

那么我们依据上述三个步骤 就可以证明 矩阵 $C$ 是SIS格的格基

那么分别解决

- 每个向量都属于格

我们直接把每个向量代入 SIS格数学表达式，如果计算结果是 $0(\bmod q)$ 那么就说明向量都是在格上的

- 每个向量都线性无关

我们对矩阵$C$ 计算行列式，如果不等于0 说明他满秩，那么就都是线性无关，这里是基础线性代数

- 向量生成的格和给定的判断的格体积相同

通过上面学习的 我们可以计算SIS格的体积 是 $q^n$ 

并且我们可以确定 通过矩阵$C$ 可以生成一个格 $L(C)$ 

使用整数格的体积公式
$$
\operatorname{vol}(L(C))=|\det(C)|=q^n
$$
可以发现他们俩体积相同



基于上述三个条件，我们证明了 矩阵$C$ 就是SIS格的格基



# SIS转化到格

上面我们介绍了 SIS格 和标准整数格

那么我们没解决的问题是 如何把 SIS困难性转移到 格上

**因为格我们说明了 只是满足了 SIS的第一个条件 $ Z^m:Az=0(\bmod q)$**

那么问题解决了一大半，现在就是我们如何判断向量够短 和非零要求？

之前SIS中使用区间说明 很简单 但是格中我们如何说明？



我们可以使用无穷范数去转换SIS难题中短向量的要求

## Infinity Norm（无穷范数）

首先给出 无穷范数的定义

![image-20261209201447708](https://raw.githubusercontent.com/Xioaruan912/pic/main/20261209201447764.png)

> $\|z\|_\infty=\max_i|z_i|$ 的意思就是 取向量所有坐标绝对值中的最大值

不要给 $\infty$ 吓到了，这里就是一个整数值罢了，一个向量里面元素的最大的那个的绝对值

比如 给定向量 $z=(1,2)$ 那么对于$z$ 的无穷范数 $\|z\|_\infty=2$

**那么对于SIS难题的短向量，我们就可以转化为 无穷范数表达形式**

 $z \in [-B,B]^m,z\ne0$ 可以转化为 $0<\|z\|_\infty\leq B$：

因为$ z \in [-B,B]^m$ 本身就是要求 $z$ 的每个元素都不超过 |B|

因为 只要元素最大值不超过，那么其他元素自然不会超过



那么标准SIS完全可以转化为使用无穷范数表达，不会修改任何内容

但是 我们在研究 SIS格难题的时候 一般使用的是欧几里得范数

## Euclidean Norm（欧几里得范数）

$$
\|z\|_2=\sqrt{z_1^2+z_2^2+\cdots+z_m^2}
$$
比如 给定向量 $z=(1,2)$ 那么对于$z$ 的欧几里得范数$\|z\|_2=\sqrt{1^2+2^2}=\sqrt{5}$





## SVP和SIS难题的结合

我们在格学习上 说明过一个 SVP难题

> 给定一个格 $L$ 在格上找到一个 非零最短向量

我们希望把 SIS和 SVP关联起来，但是他们衡量向量长度的方式不同

- SIS 使用的是无穷范数
- SVP 使用的是欧几里得范数

那么我们需要转化统一衡量向量长度的方式，所以我们引入 SIS 欧几里得范数版本 $SIS_2$

更加细节来说，SIS使用的是无穷范数：
$$
0<\|z\|_\infty\leq B
$$
现在转化为$SIS_2$ 使用欧几里得范数——要求整个向量的长度不超过 $\beta$
$$
0<\|z\|_2\leq\beta
$$
区别就是从 平面体 转化到了 圆

![image-20261209202939098](https://raw.githubusercontent.com/Xioaruan912/pic/main/20261209202939139.png)

那么现在 SIS问题转化到了  $SIS_2 $  上变为了：
$$
\begin{cases}
Az\equiv0\pmod q\\
0<\|z\|_2\leq\beta
\end{cases}
$$
**SIS 格本身没有发生变化，只是将短向量的判断标准从无穷范数换成了欧几里得范数**



那么我们可以使用 SVP

使用格中学习过的 **Minkowski 定理**—— 保证 $SIS_2$ 有解
$$
\lambda_1(L)\leq
\sqrt m\operatorname{vol}(L)^{1/m}
$$
对于体积我们上面学习过了
$$
\operatorname{vol}(L_A^\perp)=q^n
$$
代入公式
$$
\lambda_1(L_A^\perp)\leq\sqrt m q^{n/m}
$$
那么这个定理告诉我们 SIS格 最短非零向量的长度不会超过这个值

那么我们设置
$$
\beta\geq\sqrt m q^{n/m}
$$
就会说明 
$$
\lambda_1(L_A^\perp)\leq\beta
$$
也就是$SIS_2$一定有解  

那么依旧我们可以使用**高斯启发式**去估计 **近似因子**
$$
\lambda_1(L_A^\perp)
\approx\sqrt{\frac{m}{2\pi e}}q^{n/m}
$$
依旧代入体积计算出来的

到这里 我们开始让 $SIS_2$ 和 近似SVP 慢慢联系起来了，下面我们需要完整联系



## $SIS_2$ 和$近似SVP$ 建立联系

那么现在需要说明的是 $SIS_2$ 为什么可以看作是$ 近似SVP$ 难题？ （近似SVP 不是 SIVP）

首先在这里我们梳理下 $SIS_2 $和$近似 SVP$

$SIS_2 $基于 SIS格 $L_A^\perp $  要求找到一个 非零向量$ z\in L_A^\perp$ 满足 $\|z\|_2\leq\beta$

$近似SVP$ 要求基于 格 $L$ 找到一个非零向量$z \in L$ 满足 $\|z\|_2\leq\gamma\lambda_1(L)$

首先 我们把近似SVP 的格 替换为 SIS格 就可以得到 要求  $\|z\|_2\leq\gamma\lambda_1(L_A^\perp)$

我们构造长度相同
$$
\gamma\lambda_1(L_A^\perp)=\beta
$$
那么就可以计算出近似因子 $ \gamma=\frac{\beta}{\lambda_1(L_A^\perp)} $

**两者寻找的向量就具有相同的长度要求**

但是我们需要	**知道真正的最短向量长度怎么办** 

也就是我们其实不知道 $\lambda_1(L_A^\perp)$ 那么就无法计算出 近似因子



把**高斯启发式的预估最短向量长度**代入
$$
\gamma\approx
\frac{\beta}{\sqrt{\frac{m}{2\pi e}}q^{n/m}}
$$
从而得到了近似因子

现在我们成功把SIS和近似SVP结合起来了

**如果能够解决对应的近似 SVP，就可以解决 SIS**





# 平均情况下 SIS 困难

上面我们成功建立了链接
$$
\mathrm{SIS}_2\longrightarrow\text{近似SVP}
$$
但是对于安全还是有问题，SIS要求 矩阵$A$ 是随机生成的，但是我们使用SIS格的时候矩阵$C$ 是基于计算构成的



但是我们具有两个问题

- 最坏情况困难，不代表平均情况困难
  - Worst-case hardness（最坏情况困难性）：不存在能够高效解决所有实例的算法
  - Average-case hardness（平均情况困难性）：**随机生成一个 SIS 实例，它也应该很难求解**
  
  目前我们 只是建立了 SIS到 近似SVP的联系，还没说对于一个随机SIS实例是困难的
  
- SIS 格具有特殊结构
  - 我们构建SIS格使用的是特殊的格基$C$
  - 即使SVP在普通格上难解，但是由于特殊构造可能会变得简单

所以到现在我们还不可以说明SIS是困难的

但是在1996年 *Ajtai* 提出了一个归约

我们可以使用下面图来理解归约过程

![image-20261209210116800](https://raw.githubusercontent.com/Xioaruan912/pic/main/20261209210116856.png)

假设攻击者拥有一个能够高效求解随机 SIS 实例的算法

1. 任意选择一个格，尝试解决它的 SIVP 问题
2. 将这个问题转换为随机的 SIS 实例
3. 利用攻击者的算法求解 SIS
4. 利用得到的 SIS 解，解决原来的 SIVP 问题

如果随机 SIS 很容易求解，那么最坏情况下的近似 SIVP 也可以被高效求解

但是 这就与我们对 SIVP 困难性的假设产生了矛盾

所以 我们成功 $ \text{SIVP 最坏情况困难} \Rightarrow \text{SIS 平均情况困难} $

但是上述安全是渐进的

这个定理不能直接用于选择具有实际安全保证的 SIS 参数

那么具体归约过程 请去看 1996的原文

# SIS总结

**为什么 SIS 被称为基于格的困难问题？**

首先我们可以通过 SIS格 转化到 格困难问题 SIVP上，从而让SIS和格难题关联上
$$
\text{SIS}
\rightarrow
\text{构造 SIS 格}
\rightarrow
\text{SIS}_2
\rightarrow
\text{Approx-SVP}
$$
虽然 SIS格具有特殊架构，但是目前没有已知算法 能够解决一般格上的近似SVP

