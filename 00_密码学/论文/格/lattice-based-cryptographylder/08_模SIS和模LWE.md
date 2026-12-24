这里我们开始介绍 Modules SIS和LWE

引入这两个的原因是 **降低对特殊代数结构的依赖，以及更加灵活地调整安全级别**

在 SIS LWE 引入 Ring版本后，由于反循环矩阵的特殊性

带来的便利，但是也带来的问题：矩阵具有较强的代数结构

所以我们引入 Modules版本

因为 Module-SIS 和 Module-LWE 相比对应的 Ring 版本，具有更少的结构约束

那么 模版本 就是介于SIS/LWE和RingSIS/LWE之间
$$
\text{SIS / LWE}
\quad\longleftrightarrow\quad
\text{Module-SIS / Module-LWE}
\quad\longleftrightarrow\quad
\text{Ring-SIS / Ring-LWE}
$$
那么主要思想就是把 Ring-SIS和LWE中的多项式
$$
a_1(x),a_2(x),\ldots,a_\ell(x)\in R_q
$$
转化到多项式向量 上
$$
\mathbf a_i=
\begin{pmatrix}
a_{1,i}(x)\\
a_{2,i}(x)\\
\vdots\\
a_{k,i}(x)
\end{pmatrix}
\in R_q^k
$$
那么这里就变化为了（$a$ 的表达不同了）
$$
\mathbf a_1z_1+\mathbf a_2z_2+\cdots+
\mathbf a_\ell z_\ell=\mathbf 0
$$
可以理解为 是RingSIS/LWE的进一步优化

下面进入具体内容

# Module（模）

那么模的核心思想就是把LWE和SIS中的多项式替换为**多项式向量**

之前我们的RingSIS 随机选择
$$
a_1(x),a_2(x),\ldots,a_\ell(x)\in R_q
$$
每一个$a_i$ 都是一个独立的多项式
$$
a_i(x)=a_{i,0}+a_{i,1}x+\cdots+a_{i,n-1}x^{n-1}
$$
下面我们把这一个独立的多项式 替换为包含多个多项式的向量
$$
\mathbf a_i=
\begin{pmatrix}
a_{1,i}(x)\\
a_{2,i}(x)\\
\vdots\\
a_{k,i}(x)
\end{pmatrix}
\in R_q^k
$$
每一个$a_i$ 都替换 这样我们就得到了 $k\ell$ 个多项式



这样做的原因是 Module-SIS 和 Module-LWE 对应的格，相比 Ring-SIS 和 Ring-LWE，具有更少的结构约束

之前Ring中一个多项式可以构建出一个反循环矩阵

现在我们可以使用多个多项式组成向量，每个多项式又可以分别构造反循环矩阵

虽然每个反循环矩阵内部仍然具有特殊结构，但是整个矩阵的组织方式具有更大的灵活性