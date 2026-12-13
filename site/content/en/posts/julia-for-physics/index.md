---
title: "Julia for Scientific Computing: Euler and Runge-Kutta Compared"
date: 2026-12-13T01:30:00+01:00
description: "An introduction to Julia through a physics exam project: numerical integration of a differential equation with the Euler and RK2 methods, order of convergence and round-off error. With a notebook that runs in the browser."
discipline: [mathematics, science, technology]
tags: [julia, differential equations, numerical methods, pluto]
math: true
translationKey: julia-eulero-rk2
image: soluzione.png
imageAlt: "Numerical solution of a differential equation with the Euler and RK2 methods, compared with the exact solution."
---

After graduating in Computer Engineering, I decided to enrol in the Physics degree programme at the University of Salento. In the second year, the *Statistical and Computational Methods* exam requires a numerical computing project. To carry it out I chose a language I had never used before: Julia.

This article introduces the language through that project, discusses the strengths and limitations that emerged during the work, and makes the code available to run directly in the browser.

## The language

Julia is an open-source language for scientific computing, developed at MIT by Jeff Bezanson, Stefan Karpinski, Viral Shah and Alan Edelman, first presented in 2012 and released as version 1.0 in 2018. Its stated goal is to solve the so-called *two-language problem*: prototyping in a productive interpreted language (Python, MATLAB, R) and then rewriting the critical parts in a compiled one (C, Fortran).

Two design choices make this possible:

- **Just-in-time compilation.** Every function is compiled to machine code, through LLVM, on its first call and for the concrete types of the arguments it receives. A loop written in its most elementary form reaches performance comparable to C, with no need to vectorise.
- **Multiple dispatch.** The method to run is selected according to the types of *all* the arguments. The same generic code thus yields specialised implementations for `Float32`, `Float64`, complex numbers or user-defined types.

## The problem

The assignment asks for the numerical integration of a third-order initial value problem whose analytical solution is known, so that the error of each method can be measured exactly:

$$
\dddot w - w = 0, \qquad w(0) = 1,\quad \dot w(0) = 0,\quad \ddot w(0) = 0,
$$

$$
w(t) = \frac{1}{3}e^{t} + \frac{2}{3}e^{-t/2}\cos\!\left(\frac{\sqrt 3}{2}\,t\right), \qquad t \in [-1, 1].
$$

The explicit Euler method and the second-order Runge-Kutta methods (RK2) are to be used, comparing the local and global errors as the step size \(h\) varies.

### Reduction to a first-order system

With the state vector \(\mathbf y = (w, \dot w, \ddot w)\), the equation becomes the linear system with constant coefficients

$$
\dot{\mathbf y} = A\,\mathbf y, \qquad
A = \begin{pmatrix} 0 & 1 & 0 \\ 0 & 0 & 1 \\ 1 & 0 & 0 \end{pmatrix}, \qquad
\mathbf y(0) = (1, 0, 0),
$$

whose exact solution is \(\mathbf y(t) = e^{tA}\,\mathbf y(0)\). Since the initial condition is given at the midpoint of the interval, the integration splits into two initial value problems starting from \(t = 0\): one forward on \([0, 1]\) with step \(h\), one backward on \([-1, 0]\) with step \(-h\).

With the `StaticArrays` package, which allocates fixed-size vectors and matrices on the stack, the translation into Julia is almost literal. `FP` is the floating-point type chosen for the whole computation:

```julia
const A = @SMatrix [0 1 0;
                    0 0 1;
                    1 0 0]
𝐲₀ = SVector{3, FP}(1, 0, 0)
𝐅(t, 𝐲) = A * 𝐲
```

### The methods

Euler's method approximates the solution along the tangent:

$$
\mathbf y_{j+1} = \mathbf y_j + h\,\mathbf F(t_j, \mathbf y_j).
$$

Heun's method, one of the RK2 methods, evaluates the slope at the beginning and at the end of a trial Euler step and takes their average:

$$
\begin{aligned}
\mathbf k_0 &= h\,\mathbf F(t_j, \mathbf y_j), \\
\mathbf k_1 &= h\,\mathbf F(t_j + h,\ \mathbf y_j + \mathbf k_0), \\
\mathbf y_{j+1} &= \mathbf y_j + \tfrac12(\mathbf k_0 + \mathbf k_1).
\end{aligned}
$$

For a linear system with constant coefficients, all RK2 methods yield the same step matrix, \(I + hA + \tfrac{h^2}{2}A^2\): the Taylor expansion of \(e^{hA}\) truncated at second order. The code mirrors the formulas line by line (identifiers are in Italian: *passo* means step):

```julia
passo_eulero(t, 𝐲, h) = 𝐲 + h * 𝐅(t, 𝐲)

function passo_heun(t, 𝐲, h)
    𝐤₀ = h * 𝐅(t, 𝐲)
    𝐤₁ = h * 𝐅(t + h, 𝐲 + 𝐤₀)
    return 𝐲 + (𝐤₀ + 𝐤₁) / 2
end
```

{{< figura src="soluzione.png" larga="pagina" alt="Three side-by-side plots of w and its first and second derivatives between −1 and 1. The exact curve is black; the RK2 points lie on it, while the Euler points drift away towards the ends." caption="Fig. 1 — Solution with step \\(h = 1/8\\) for \\(w\\) and its first two derivatives. The RK2 points (orange) lie on the exact curve; the Euler points (blue) drift increasingly away from it as \\(t\\) moves away from 0." >}}

## Order of convergence

The local truncation error, that is, the error introduced by a single step starting from the exact solution, is \(O(h^2)\) for Euler and \(O(h^3)\) for RK2. Covering an interval of fixed length takes \(N \propto 1/h\) steps, and the local errors accumulate: the global error

$$
E(h) = \max_j \bigl\lVert \mathbf y_j - \mathbf y(t_j) \bigr\rVert
$$

is \(O(h)\) for Euler and \(O(h^2)\) for RK2. The methods are therefore of first and second order respectively: halving the step halves Euler's error and reduces RK2's by a factor of four. The following values, computed in `Float64` with the notebook code, confirm the prediction:

```output
h = 1/8    Euler 9.39e-02   RK2 3.96e-03
h = 1/16   Euler 4.90e-02   RK2 1.03e-03
h = 1/32   Euler 2.51e-02   RK2 2.62e-04
h = 1/64   Euler 1.27e-02   RK2 6.63e-05
```

{{< figura src="errore_globale.png" larga="colonna" alt="Log-log plot of the global error against the step size: two straight lines, Euler's with slope 1 and RK2's with slope 2." caption="Fig. 2 — Global error on a log-log scale. The lines have slope 1 (Euler) and 2 (RK2), equal to the order of the methods. Axis labels are in Italian: *passo* is the step size, *errore globale* the global error." >}}

## Round-off error

The analysis above assumes exact arithmetic. In floating point every operation introduces a relative error of the order of the machine epsilon \(\varepsilon\): about \(1.2 \times 10^{-7}\) in `Float32` and \(2.2 \times 10^{-16}\) in `Float64`. Since the number of steps grows as \(1/h\), the total error can be modelled as

$$
E(h) \approx C\,h^{p} + \frac{c\,\varepsilon}{h},
$$

where \(p\) is the order of the method. The first term decreases with \(h\), the second increases: there is an optimal step \(h^\ast \propto \varepsilon^{1/(p+1)}\), below which reducing the step makes the result worse. The higher the order of the method, the larger the optimal step.

Multiple dispatch makes this check immediate. The functions in the project do not declare the numeric type they operate on, and the whole computation depends on a single definition:

```julia
FP = usa_fp32 ? Float32 : Float64
```

{{< figura src="errore_arrotondamento.png" larga="colonna" alt="Global error in Float32 and Float64 as the step varies: in Float64 the lines keep decreasing, in Float32 the error reaches a minimum and then rises again." caption="Fig. 3 — In `Float32` (markers) the error reaches a minimum, around \\(h \\approx 10^{-3}\\) for RK2 and \\(h \\approx 3 \\times 10^{-5}\\) for Euler, then rises again because of round-off. In `Float64` (dashed) the error keeps decreasing over the whole range considered." >}}

## Strengths

- **Notation close to mathematics.** Unicode identifiers (\(\mathbf y_0\), \(\mathbf k_1\), \(\omega\)), typed in editors with LaTeX-style sequences such as `\bfy` and `\_0` followed by Tab, and implicit multiplication (`2x`) make it possible to compare code and formulas line by line. In a project assessed by reading both, this is a concrete advantage.
- **Performance without rewriting.** Code written in the most direct form, loops included, compiles to efficient machine code: there was no need to vectorise or to delegate parts of the computation to other languages.
- **Generic code.** Thanks to multiple dispatch, the same code ran in single and double precision without changes, turning the round-off study into a one-line variation.
- **Scientific ecosystem.** Mature libraries are available for differential equations (`DifferentialEquations.jl`), plotting (`Plots.jl`), uncertainty propagation (`Measurements.jl`) and physical units (`Unitful.jl`).
- **Reactive, reproducible notebooks.** In Pluto, editing a cell re-runs every cell that depends on it, eliminating the inconsistent states typical of traditional notebooks. The file is a valid Julia script that embeds the list of packages with their versions, ensuring a reproducible environment.
- **Native parallelism.** With `Threads.@spawn` the project runs the two half-integrations, the different methods and the different step sizes in parallel, without external libraries.

## Limitations

- **First-run latency.** Just-in-time compilation has a cost at the start of every session: opening the notebook for the first time takes a few minutes, and the first call of each function is noticeably slower than the following ones.
- **Smaller documentation and community.** Compared with Python there are fewer guides and fewer answers to common problems. The official documentation remains the main source.
- **Verbose error messages.** Type errors produce stack traces full of complex parametric types, hard to read for beginners.
- **One-based indexing.** It matches mathematical notation, but it is a recurring source of mistakes for those coming from C or Python.
- **Typing Unicode symbols.** Outside an editor that supports completion sequences, identifiers such as \(\mathbf y_0\) are awkward to type.

## The executable notebook

For the blog I prepared a reduced version of the project: the same problem, rewritten in Julia without external dependencies and with SVG plots, compiled to WebAssembly with [Snapshot.jl](https://github.com/GroupTherapyOrg/Snapshot.jl). The notebook runs entirely in the browser, with no Julia installation: as the number of steps changes, the solution plot and the errors are recomputed. The notebook text is in Italian.

{{< sfida >}}
[**Open the interactive notebook**](/notebook/eulero-rk2/). Find the smallest number of steps for which the global error of RK2 drops below \(10^{-3}\). Then check that Euler's method does not reach this threshold within the range offered by the slider, and estimate, from the order of the method, how many steps it would need.
{{< /sfida >}}
