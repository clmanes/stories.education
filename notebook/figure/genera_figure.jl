# Figure dell'articolo inglese «Julia for Scientific Computing», con etichette in inglese.
# Copia di genera_figure.jl dell'elaborato d'esame (stessi calcoli, testi dei grafici tradotti).
#   cd notebook/figure && julia --project=. genera_figure.jl
# Le immagini finiscono in notebook/figure/output/ (non versionata).
ENV["GKSwstype"] = "100"
using LinearAlgebra, Plots, Printf

const A = [0 1 0; 0 0 1; 1 0 0]
const α = [1.0, 0.0, 0.0]
f(t, y) = A * y
esatta(t) = exp(A * t) * α

passo_eulero(t, y, h) = y + h * f(t, y)
function passo_punto_medio(t, y, h)
    k0 = h * f(t, y); k1 = h * f(t + h / 2, y + k0 / 2); y + k1
end
function passo_heun(t, y, h)
    k0 = h * f(t, y); k1 = h * f(t + h, y + k0); y + (k0 + k1) / 2
end

griglia(h, b) = collect(range(0, b; length = round(Int, abs(b) / h) + 1))
function risolvi(passo, t)
    Y = zeros(length(t), 3); Y[1, :] = α
    for j in 1:length(t)-1
        Y[j+1, :] = passo(t[j], Y[j, :], t[j+1] - t[j])
    end
    Y
end
function risolvi_intervallo(passo, h)
    tp, tm = griglia(h, 1.0), griglia(h, -1.0)
    Yp, Ym = risolvi(passo, tp), risolvi(passo, tm)
    [reverse(tm); tp[2:end]], [reverse(Ym; dims = 1); Yp[2:end, :]]
end
errore_locale(passo, tj, h) = norm(esatta(tj + h) - passo(tj, esatta(tj), h))
function errore_globale(passo, h)
    T, Y = risolvi_intervallo(passo, h)
    maximum(norm(Y[j, :] - esatta(T[j])) for j in eachindex(T))
end

passi = [0.25 / 2^k for k in 0:6]
h0 = 0.125
blu, arancio, nero, grigio = "#257de0", "#f47230", "#191919", "#8a8a8a"
default(fontfamily = "Helvetica", titlefontsize = 14, guidefontsize = 13, tickfontsize = 11,
        legendfontsize = 12, framestyle = :box, grid = true, gridalpha = 0.15,
        foreground_color_legend = nothing, background_color_legend = RGBA(1, 1, 1, 0.8), dpi = 200)
dir = mkpath(joinpath(@__DIR__, "output"))

# 1. soluzione numerica ed esatta
T, Ye = risolvi_intervallo(passo_eulero, h0)
_, Yr = risolvi_intervallo(passo_punto_medio, h0)
ts = range(-1, 1; length = 400); Yex = stack(esatta.(ts); dims = 1)
nomi = ["w(t)", "dw/dt", "d²w/dt²"]
p = plot(layout = (1, 3), size = (1250, 400), bottom_margin = 6Plots.mm, left_margin = 4Plots.mm)
for i in 1:3
    plot!(p[i], ts, Yex[:, i]; color = nero, lw = 2, label = "exact", xlabel = "t", title = nomi[i], legend = i == 1 ? :top : false)
    scatter!(p[i], T, Ye[:, i]; color = blu, marker = :circle, ms = 4, msw = 0, label = "Euler")
    scatter!(p[i], T, Yr[:, i]; color = arancio, marker = :diamond, ms = 4, msw = 0, label = "RK2")
end
savefig(p, joinpath(dir, "soluzione.png"))

# 2. errore locale in t = 0
lE = [errore_locale(passo_eulero, 0.0, h) for h in passi]
lR = [errore_locale(passo_punto_medio, 0.0, h) for h in passi]
p = plot(xscale = :log10, yscale = :log10, size = (760, 480), legend = :bottomright,
         xlabel = "step size h", ylabel = "local error at t = 0", left_margin = 3Plots.mm)
plot!(p, passi, passi .^ 2 ./ 2; color = "#c2c2c2", lw = 7, label = "predicted: h²/2")
plot!(p, passi, passi .^ 3 ./ 6; color = "#8a8a8a", lw = 7, label = "predicted: h³/6")
plot!(p, passi, lE; color = blu, lw = 2, marker = :circle, ms = 6, msw = 0, label = "Euler")
plot!(p, passi, lR; color = arancio, lw = 2, marker = :diamond, ms = 6, msw = 0, label = "RK2")
savefig(p, joinpath(dir, "errore_locale.png"))

# 3. errore globale in funzione del passo
gE = [errore_globale(passo_eulero, h) for h in passi]
gR = [errore_globale(passo_punto_medio, h) for h in passi]
p = plot(xscale = :log10, yscale = :log10, size = (760, 480), legend = :bottomright,
         xlabel = "step size h", ylabel = "global error E(h) on [−1, 1]", left_margin = 3Plots.mm)
plot!(p, passi, gE[end] / passi[end] .* passi; color = grigio, ls = :dash, lw = 1.5, label = "∝ h")
plot!(p, passi, gR[end] / passi[end]^2 .* passi .^ 2; color = grigio, ls = :dot, lw = 2, label = "∝ h²")
plot!(p, passi, gE; color = blu, lw = 2, marker = :circle, ms = 6, msw = 0, label = "Euler")
plot!(p, passi, gR; color = arancio, lw = 2, marker = :diamond, ms = 6, msw = 0, label = "RK2")
savefig(p, joinpath(dir, "errore_globale.png"))

# 4. errore lungo t, con il termine principale previsto
eE = [norm(Ye[j, :] - esatta(T[j])) for j in eachindex(T)]
eR = [norm(Yr[j, :] - esatta(T[j])) for j in eachindex(T)]
nz = T .!= 0
tt = [t for t in ts if abs(t) > 0.04]
prE = [h0 * abs(t) / 2 * norm(A^2 * esatta(t)) for t in tt]
prR = [h0^2 * abs(t) / 6 * norm(esatta(t)) for t in tt]
spezza(v) = [abs(tt[i]) < 0.06 && tt[i] < 0 && tt[i+1] > 0 ? NaN : v[i] for i in 1:length(tt)-1]
p = plot(yscale = :log10, size = (760, 480), legend = :top, ylims = (8e-5, 1.5), xlabel = "t",
         ylabel = "norm of accumulated error,  h = $h0", left_margin = 3Plots.mm, bottom_margin = 3Plots.mm)
plot!(p, tt[1:end-1], spezza(prE); color = grigio, ls = :dash, lw = 1.5, label = "predicted, Euler")
plot!(p, tt[1:end-1], spezza(prR); color = grigio, ls = :dot, lw = 2, label = "predicted, RK2")
plot!(p, T[T .< 0], eE[T .< 0]; color = blu, lw = 2, marker = :circle, ms = 5, msw = 0, label = "Euler")
plot!(p, T[T .> 0], eE[T .> 0]; color = blu, lw = 2, marker = :circle, ms = 5, msw = 0, label = "")
plot!(p, T[T .< 0], eR[T .< 0]; color = arancio, lw = 2, marker = :diamond, ms = 5, msw = 0, label = "RK2")
plot!(p, T[T .> 0], eR[T .> 0]; color = arancio, lw = 2, marker = :diamond, ms = 5, msw = 0, label = "")
savefig(p, joinpath(dir, "errore_lungo_t.png"))

# 5. errore di arrotondamento: errore globale in Float32 e Float64 fino a h = 2^-20
# Il calcolo numerico è fatto nel tipo FP, il riferimento esatto sempre in Float64.
function errore_globale_fp(passo, FP, k)
    n = 2^k; E = 0.0
    for s in (1, -1)
        h = FP(s) / n; y = FP[1, 0, 0]
        for j in 1:n
            y = passo(zero(FP), y, h)
            E = max(E, norm(Float64.(y) - esatta(s * j / n)))
        end
    end
    E
end
ks = 2:20
hs = [2.0^-k for k in ks]
r = Dict((nome, FP) => [errore_globale_fp(passo, FP, k) for k in ks]
         for (nome, passo) in (("Eulero", passo_eulero), ("RK2", passo_punto_medio)), FP in (Float32, Float64))
p = plot(xscale = :log10, yscale = :log10, size = (760, 520), legend = :bottomright,
         xlabel = "step size h", ylabel = "global error E(h) on [−1, 1]", left_margin = 3Plots.mm,
         xticks = 10.0 .^ (-6:0), yticks = 10.0 .^ (-13:2:-1), ylims = (5e-14, 1))
hline!(p, [Float64(eps(Float32))]; color = grigio, ls = :dashdot, lw = 1.5, label = "machine ε, Float32")
plot!(p, hs, r[("Eulero", Float64)]; color = blu, ls = :dash, lw = 1.5, label = "Euler, Float64")
plot!(p, hs, r[("RK2", Float64)]; color = arancio, ls = :dash, lw = 1.5, label = "RK2, Float64")
plot!(p, hs, r[("Eulero", Float32)]; color = blu, lw = 2, marker = :circle, ms = 5, msw = 0, label = "Euler, Float32")
plot!(p, hs, r[("RK2", Float32)]; color = arancio, lw = 2, marker = :diamond, ms = 5, msw = 0, label = "RK2, Float32")
savefig(p, joinpath(dir, "errore_arrotondamento.png"))

println("arrotondamento: k | E Eulero F32 | E RK2 F32 | E Eulero F64 | E RK2 F64")
for (i, k) in enumerate(ks)
    @printf("| 2^-%d | %.3g | %.3g | %.3g | %.3g |\n", k, r[("Eulero", Float32)][i], r[("RK2", Float32)][i], r[("Eulero", Float64)][i], r[("RK2", Float64)][i])
end
for FP in (Float32, Float64), (nome, ord) in (("Eulero", 1), ("RK2", 2))
    E = r[(nome, FP)]; i = argmin(E)
    @printf("%s %s: minimo %.3g in h = 2^-%d ; h* modello = %.2g\n", nome, FP, E[i], ks[i], Float64(eps(FP))^(1 / (ord + 1)))
end

# numeri per le slide
ordine(E) = [NaN; [log2(E[i-1] / E[i]) for i in 2:length(E)]]
oE, oR = ordine(gE), ordine(gR)
println("| h | E Eulero | ordine | E RK2 | ordine |")
for i in eachindex(passi)
    @printf("| %g | %.3g | %.3f | %.3g | %.3f |\n", passi[i], gE[i], oE[i], gR[i], oR[i])
end
@printf("rapporto locale/riferimento: Eulero %.4f..%.4f  RK2 %.4f..%.4f\n", extrema(lE ./ (passi .^ 2 ./ 2))..., extrema(lR ./ (passi .^ 3 ./ 6))...)
dmax = maximum(maximum(abs.(risolvi_intervallo(passo_heun, h)[2] - risolvi_intervallo(passo_punto_medio, h)[2])) for h in passi)
@printf("max |Heun - punto medio| su tutti i passi: %.2e\n", dmax)
@printf("h = %g: errore in t=+1  Eulero %.3g  RK2 %.3g ;  in t=-1  Eulero %.3g  RK2 %.3g\n", h0, eE[end], eR[end], eE[1], eR[1])
@printf("norme: ‖y(1)‖ %.3f ‖y(-1)‖ %.3f ‖ÿ(1)‖ %.3f ‖ÿ(-1)‖ %.3f\n", norm(esatta(1)), norm(esatta(-1)), norm(A^2*esatta(1)), norm(A^2*esatta(-1)))
