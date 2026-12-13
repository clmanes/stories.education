### A Pluto.jl notebook ###
# v1.1.0

using Markdown
using InteractiveUtils

# This Pluto notebook uses @bind for interactivity. When running this notebook outside of Pluto, the following 'mock version' of @bind gives bound variables a default value (instead of an error).
macro bind(def, element)
    #! format: off
    return quote
        local iv = try Base.loaded_modules[Base.PkgId(Base.UUID("6e696c72-6542-2067-7265-42206c756150"), "AbstractPlutoDingetjes")].Bonds.initial_value catch; b -> missing; end
        local el = $(esc(element))
        global $(esc(def)) = Core.applicable(Base.get, el) ? Base.get(el) : iv(el)
        el
    end
    #! format: on
end

# ╔═╡ df455839-4258-4f28-9c59-846d4d746fd3
using PlutoUI

# ╔═╡ 78466f54-d5fd-407b-93d6-d5bea95b65f9
md"""
# Eulero e Runge-Kutta a confronto

*Notebook dell'articolo [«Julia per il calcolo scientifico: Eulero e Runge-Kutta a confronto»](https://stories.education/post/julia-per-la-fisica/), su stories.education. Cosimo Luigi Manes.*

Si considera il problema di Cauchy

```math
\overset{\cdots}{w} - w = 0, \qquad w(0) = 1,\quad \dot w(0) = 0,\quad \ddot w(0) = 0,
```

la cui soluzione esatta è

```math
w(t) = \frac{1}{3}e^{t} + \frac{2}{3}e^{-t/2}\cos\!\left(\frac{\sqrt 3}{2}\,t\right).
```

Il problema viene integrato numericamente su ``[-1, 1]`` con il metodo di Eulero esplicito e con il metodo di Heun (Runge-Kutta del secondo ordine), e l'errore commesso viene confrontato con la soluzione esatta. Il notebook è compilato in WebAssembly: il numero di passi si sceglie con il cursore nella sezione *Esperimento* e i risultati vengono ricalcolati nel browser.
"""

# ╔═╡ dd2ffd11-3bf8-4076-aa6b-a7f74485a3c0
md"""
## 1. Riduzione a sistema del primo ordine

Con il vettore di stato ``\mathbf y = (w, \dot w, \ddot w)`` l'equazione diventa ``\dot{\mathbf y} = \mathbf F(\mathbf y)``, con

```math
\mathbf F(y_1, y_2, y_3) = (y_2,\ y_3,\ y_1), \qquad \mathbf y(0) = (1, 0, 0).
```

Lo stato è rappresentato da una tupla di tre `Float64`: un tipo immutabile e di dimensione fissa, che non richiede allocazioni.
"""

# ╔═╡ e0733be5-ea2d-4f9e-9352-b675bb7618a5
F(y) = (y[2], y[3], y[1]);

# ╔═╡ 508c8555-540e-4806-90a6-e2378757795d
md"""
La soluzione esatta del sistema, ``\mathbf y(t) = (w, \dot w, \ddot w)``, si ottiene derivando ``w(t)`` in forma chiusa, con ``\omega = \sqrt 3 / 2``:
"""

# ╔═╡ e6a90cc2-520d-4f4c-a906-b53b5722153a
function esatta(t)
	ω = sqrt(3) / 2
	e, s = exp(t) / 3, 2exp(-t / 2) / 3
	c, sn = cos(ω * t), sin(ω * t)
	return (e + s * c,
	        e + s * (-c / 2 - ω * sn),
	        e + s * (-c / 2 + ω * sn))
end;

# ╔═╡ 258371a8-1bfa-43e0-a199-4ac3bc1a958b
md"""
## 2. I metodi

Per combinare le tuple si usa una funzione ausiliaria che calcola ``\mathbf a + k\,\mathbf b``:
"""

# ╔═╡ b123bfa7-7077-43d3-b755-a4dd67931e94
somma(a, b, k) = (a[1] + k * b[1], a[2] + k * b[2], a[3] + k * b[3]);

# ╔═╡ 10c3f092-5a2c-48d2-81d2-b5471cf77142
md"""
**Eulero esplicito**: ``\mathbf y_{j+1} = \mathbf y_j + h\,\mathbf F(\mathbf y_j)``. Errore locale ``O(h^2)``, errore globale ``O(h)``.
"""

# ╔═╡ fd015252-f94e-435f-b02f-b84f94007b76
passo_eulero(y, h) = somma(y, F(y), h);

# ╔═╡ a3c9ae6b-6828-4969-8045-24f60dcc82ca
md"""
**Heun (RK2)**: ``\mathbf k_0 = \mathbf F(\mathbf y_j)``, ``\mathbf k_1 = \mathbf F(\mathbf y_j + h\,\mathbf k_0)``, ``\mathbf y_{j+1} = \mathbf y_j + \tfrac h2(\mathbf k_0 + \mathbf k_1)``. Errore locale ``O(h^3)``, errore globale ``O(h^2)``.
"""

# ╔═╡ 280e80b4-faf0-4b56-ad28-596654d6a522
function passo_heun(y, h)
	k₀ = F(y)
	k₁ = F(somma(y, k₀, h))
	return somma(y, somma(k₀, k₁, 1.0), h / 2)
end;

# ╔═╡ 7afe855e-d496-43cd-8c26-c276f5e13de7
md"""
## 3. Integrazione ed errore

La condizione iniziale è assegnata in ``t = 0``, punto medio dell'intervallo: si integra in avanti fino a ``t = 1`` e all'indietro fino a ``t = -1``, con ``n`` passi in ciascun verso (``h = 1/n``). Il metodo viene passato come argomento; il parametro di tipo `P` fa sì che Julia compili una versione specializzata per ciascun metodo.
"""

# ╔═╡ 913658df-4774-4a3c-8379-980f9a934756
function risolvi(passo::P, lato, n) where {P}
	h = lato / n
	ts = [h * j for j in 0:n]
	ys = Vector{NTuple{3, Float64}}(undef, n + 1)
	ys[1] = (1.0, 0.0, 0.0)
	for j in 1:n
		ys[j+1] = passo(ys[j], h)
	end
	return ts, ys
end;

# ╔═╡ a120fe99-a521-4bc5-a051-449d9b4cd8d3
md"""
L'errore globale è la massima distanza euclidea fra soluzione numerica ed esatta sui nodi di ``[-1, 1]``:

```math
E(h) = \max_j \bigl\lVert \mathbf y_j - \mathbf y(t_j) \bigr\rVert .
```
"""

# ╔═╡ d3fa8f7d-3c96-414d-b862-25315964d087
function errore_globale(passo::P, n) where {P}
	distanza(a, b) = sqrt((a[1] - b[1])^2 +
	                      (a[2] - b[2])^2 +
	                      (a[3] - b[3])^2)
	E = 0.0
	for lato in (1.0, -1.0)
		ts, ys = risolvi(passo, lato, n)
		for j in eachindex(ts)
			E = max(E, distanza(ys[j], esatta(ts[j])))
		end
	end
	return E
end;

# ╔═╡ 687b3c3d-a866-4f4f-a482-98dc8152587f
# Le due semi-integrazioni riunite in ordine da t = -1 a t = 1: nodi e valori di w
function curva(passo::P, n) where {P}
	t₋, y₋ = risolvi(passo, -1.0, n)
	t₊, y₊ = risolvi(passo, 1.0, n)
	t, w = zeros(2n + 1), zeros(2n + 1)
	for j in 0:n
		t[n+1-j], w[n+1-j] = t₋[j+1], y₋[j+1][1]
		t[n+1+j], w[n+1+j] = t₊[j+1], y₊[j+1][1]
	end
	return t, w
end;

# ╔═╡ 266a4b65-c1b3-41d9-820b-58d2df297c44
begin
	const inchiostro, rosso, blu, grigio = "#1a1a1a", "#c8102e", "#1d4a7a", "#8a8478"

	fmt(x) = string(round(x; sigdigits = 3))
	esp10(k) = k == 0 ? "1" : "10<tspan dy=\"-6\" font-size=\"10\">$(k)</tspan>"

	# Tacche "tonde" (passo 1, 2 o 5 per una potenza di 10) dentro [a, b]
	function tacche(a, b)
		grezzo = (b - a) / 4
		p = 10.0^floor(log10(grezzo))
		passo = grezzo / p < 1.5 ? p : grezzo / p < 3.5 ? 2p : grezzo / p < 7.5 ? 5p : 10p
		return [k * passo for k in ceil(Int, a / passo):floor(Int, b / passo)]
	end

	# Un grafico SVG al tratto, nello stile del blog. serie: (xs, ys, colore, punti, etichetta)
	function grafico(serie; titolo = "", xlab = "", ylab = "", logx = false, logy = false,
	                 larghezza = 640, altezza = 360)
		sx(x) = logx ? log10(x) : x
		sy(y) = logy ? log10(y) : y
		xs = [sx(x) for s in serie for x in s[1]]
		ys = [sy(y) for s in serie for y in s[2] if !(logy && y <= 0)]
		x0, x1 = minimum(xs), maximum(xs)
		y0, y1 = minimum(ys), maximum(ys)
		dy = y1 - y0 == 0 ? 1.0 : y1 - y0
		ya, yb = y0 - 0.06dy, y1 + 0.06dy
		ml, mr, mt, mb = 64, 16, 34, 46
		W, H = larghezza - ml - mr, altezza - mt - mb
		px(x) = ml + (sx(x) - x0) / (x1 - x0) * W
		py(y) = mt + H - (sy(y) - ya) / (yb - ya) * H
		io = IOBuffer()
		print(io, "<svg xmlns=\"http://www.w3.org/2000/svg\" viewBox=\"0 0 $larghezza $altezza\" ",
		      "style=\"max-width:100%;height:auto;font-family:'Source Serif 4',Georgia,serif\" role=\"img\">")
		print(io, "<text x=\"$ml\" y=\"20\" font-size=\"15\" font-weight=\"700\" fill=\"$inchiostro\">$titolo</text>")
		print(io, "<rect x=\"$ml\" y=\"$mt\" width=\"$W\" height=\"$H\" fill=\"none\" stroke=\"$inchiostro\" stroke-width=\"1.2\"/>")
		# tacche
		tx = logx ? (ceil(Int, x0):floor(Int, x1)) : tacche(x0, x1)
		for t in tx
			X = ml + (t - x0) / (x1 - x0) * W
			lab = logx ? esp10(t) : fmt(t)
			print(io, "<line x1=\"$X\" x2=\"$X\" y1=\"$(mt + H)\" y2=\"$(mt + H + 5)\" stroke=\"$inchiostro\"/>",
			      "<text x=\"$X\" y=\"$(mt + H + 20)\" font-size=\"12\" text-anchor=\"middle\" fill=\"$inchiostro\">$lab</text>")
		end
		ty = logy ? (ceil(Int, ya):floor(Int, yb)) : tacche(ya, yb)
		for t in ty
			Y = mt + H - (t - ya) / (yb - ya) * H
			lab = logy ? esp10(t) : fmt(t)
			print(io, "<line x1=\"$(ml - 5)\" x2=\"$ml\" y1=\"$Y\" y2=\"$Y\" stroke=\"$inchiostro\"/>",
			      "<text x=\"$(ml - 8)\" y=\"$(Y + 4)\" font-size=\"12\" text-anchor=\"end\" fill=\"$inchiostro\">$lab</text>")
		end
		print(io, "<text x=\"$(ml + W / 2)\" y=\"$(altezza - 6)\" font-size=\"13\" font-style=\"italic\" text-anchor=\"middle\" fill=\"$inchiostro\">$xlab</text>")
		print(io, "<text transform=\"translate(14 $(mt + H / 2)) rotate(-90)\" font-size=\"13\" font-style=\"italic\" text-anchor=\"middle\" fill=\"$inchiostro\">$ylab</text>")
		# serie
		for (k, s) in enumerate(serie)
			xv, yv, col, punti, nome = s
			if punti
				for i in eachindex(xv)
					(logy && yv[i] <= 0) && continue
					print(io, "<circle cx=\"$(px(xv[i]))\" cy=\"$(py(yv[i]))\" r=\"3.2\" fill=\"$col\"/>")
				end
			else
				print(io, "<polyline fill=\"none\" stroke=\"$col\" stroke-width=\"1.8\" points=\"")
				for i in eachindex(xv)
					(logy && yv[i] <= 0) && continue
					print(io, px(xv[i]), ",", py(yv[i]), " ")
				end
				print(io, "\"/>")
			end
			Ly = mt + 16 + 18 * (k - 1)
			if punti
				print(io, "<circle cx=\"$(ml + 23)\" cy=\"$(Ly - 4)\" r=\"3.2\" fill=\"$col\"/>")
			else
				print(io, "<line x1=\"$(ml + 12)\" x2=\"$(ml + 34)\" y1=\"$(Ly - 4)\" y2=\"$(Ly - 4)\" stroke=\"$col\" stroke-width=\"2.4\"/>")
			end
			print(io, "<text x=\"$(ml + 40)\" y=\"$Ly\" font-size=\"12\" fill=\"$inchiostro\">$nome</text>")
		end
		print(io, "</svg>")
		return HTML(String(take!(io)))
	end
end;

# ╔═╡ aa1c47cb-1f42-4bf7-bd44-dabc6f0b865c
md"""
## 4. Esperimento

Numero di passi ``n`` in ciascun verso (passo ``h = 1/n``):
"""

# ╔═╡ 65746d96-7f70-48a0-a388-7ad2a2516774
@bind n Slider([2, 4, 8, 16, 32, 64, 128]; default = 8, show_value = true)

# ╔═╡ 28f315aa-cddc-4422-933b-019e06e97132
begin
	t, w_eulero = curva(passo_eulero, n)
	_, w_rk2 = curva(passo_heun, n)
end;

# ╔═╡ 9c40b6a3-2d19-4a2f-8959-73f3d01efa94
let
	fine = [-1 + 2k / 200 for k in 0:200]
	grafico([
			(fine, [esatta(t)[1] for t in fine], inchiostro, false, "esatta"),
			(t, w_eulero, blu, true, "Eulero"),
			(t, w_rk2, rosso, true, "Heun (RK2)"),
		];
		titolo = "w(t) con h = 1/$n", xlab = "t", ylab = "w")
end

# ╔═╡ 6a101e2d-1053-43ba-9853-8ace6ad5f017
let
	eE, eR = errore_globale(passo_eulero, n), errore_globale(passo_heun, n)
	HTML("<p style=\"font-family:'Source Serif 4',Georgia,serif;font-size:1.05rem;line-height:1.5\">" *
	     "Errore globale con h = 1/$n: " *
	     "<strong style=\"color:$blu\">Eulero $(fmt(eE))</strong>, " *
	     "<strong style=\"color:$rosso\">Heun $(fmt(eR))</strong>. " *
	     "Rapporto Eulero/Heun: $(round(Int, eE / eR)).</p>")
end

# ╔═╡ df94d10f-9a78-4fab-baca-333f7b6466bf
md"""
## 5. Ordine di convergenza

Raddoppiando ``n``, l'errore di Eulero si dimezza e quello di Heun si riduce di un fattore quattro. In scala bilogaritmica ``E(h)`` è una retta di pendenza pari all'ordine del metodo: 1 per Eulero, 2 per Heun. Il grafico seguente copre ``h`` da ``1/2`` a ``1/16384``.
"""

# ╔═╡ 5b3a5d82-f34d-46a6-b8cc-4237ef01cc65
let
	ks = 1:14
	hs = [2.0^-k for k in ks]
	grafico([
			(hs, [errore_globale(passo_eulero, 2^k) for k in ks], blu, false, "Eulero"),
			(hs, [errore_globale(passo_heun, 2^k) for k in ks], rosso, false, "Heun (RK2)"),
		];
		titolo = "Errore globale in funzione del passo", xlab = "passo h",
		ylab = "errore globale", logx = true, logy = true, altezza = 400)
end

# ╔═╡ 242a28ab-2789-4221-86d8-a97b17d112fa
md"""
## Nota

Versione ridotta dell'elaborato d'esame di *Metodi statistici e computazionali* (corso di laurea in Fisica, Università del Salento). L'elaborato originale impiega `StaticArrays`, `Plots` e il calcolo multithread, e analizza anche l'errore di arrotondamento in precisione singola e doppia. Questa versione usa solo Julia di base e grafici SVG, così da poter essere compilata in WebAssembly con [Snapshot.jl](https://github.com/GroupTherapyOrg/Snapshot.jl). È disponibile anche una [versione in inglese](https://stories.education/notebook/euler-rk2/).
"""

# ╔═╡ 00000000-0000-0000-0000-000000000001
PLUTO_PROJECT_TOML_CONTENTS = """
[deps]
PlutoUI = "7f904dfe-b85e-4ff6-b463-dae2292396a8"

[compat]
PlutoUI = "~0.7.81"
"""

# ╔═╡ 00000000-0000-0000-0000-000000000002
PLUTO_MANIFEST_TOML_CONTENTS = """
# This file is machine-generated - editing it directly is not advised

julia_version = "1.13.4"
manifest_format = "2.1"
project_hash = "285db381c560f3d2c2275e4ad2cd8fb29348f9b9"

[[deps.AbstractPlutoDingetjes]]
git-tree-sha1 = "e71ee7b4aa06b045259a7d6101e1cb45ad140bce"
registries = "General"
uuid = "6e696c72-6542-2067-7265-42206c756150"
version = "1.4.1"

[[deps.ArgTools]]
uuid = "0dad84c5-d112-42e6-8d28-ef12dabb789f"
version = "1.1.2"

[[deps.Artifacts]]
uuid = "56f22d72-fd6d-98f1-02f0-08ddc0907c33"
version = "1.11.0"

[[deps.Base64]]
uuid = "2a0f44e3-6c83-55bd-87e4-b1978d98bd5f"
version = "1.11.0"

[[deps.ColorTypes]]
deps = ["FixedPointNumbers", "Random"]
git-tree-sha1 = "af523e59de94de05b9b367a2ca4d63233aacd222"
registries = "General"
uuid = "3da002f7-5984-5a60-b8a6-cbb66c0b333f"
version = "0.12.5"
weakdeps = ["StyledStrings"]

    [deps.ColorTypes.extensions]
    StyledStringsExt = "StyledStrings"

[[deps.CompilerSupportLibraries_jll]]
deps = ["Artifacts", "Libdl"]
uuid = "e66e0078-7015-5450-92f7-15fbd957f2ae"
version = "1.5.5+2"

[[deps.Dates]]
deps = ["Printf"]
uuid = "ade2ca70-3891-5945-98fb-dc099432e06a"
version = "1.11.0"

[[deps.Downloads]]
deps = ["ArgTools", "FileWatching", "LibCURL", "NetworkOptions"]
uuid = "f43a241f-c20a-4ad4-852c-f6b1247861c6"
version = "1.7.0"

[[deps.FileWatching]]
uuid = "7b1f6079-737a-58dc-b8bc-7a2ca5c1b5ee"
version = "1.11.0"

[[deps.FixedPointNumbers]]
deps = ["Random", "Statistics"]
git-tree-sha1 = "59af96b98217c6ef4ae0dfe065ac7c20831d1a84"
registries = "General"
uuid = "53c48c17-4a7d-5ca2-90c5-79b7896eea93"
version = "0.8.6"

[[deps.Hyperscript]]
deps = ["Test"]
git-tree-sha1 = "179267cfa5e712760cd43dcae385d7ea90cc25a4"
registries = "General"
uuid = "47d2ed2b-36de-50cf-bf87-49c2cf4b8b91"
version = "0.0.5"

[[deps.HypertextLiteral]]
deps = ["Tricks"]
git-tree-sha1 = "d1a86724f81bcd184a38fd284ce183ec067d71a0"
registries = "General"
uuid = "ac1192a8-f4b3-4bfe-ba22-af5b92cd3ab2"
version = "1.0.0"

[[deps.IOCapture]]
deps = ["Logging", "Random"]
git-tree-sha1 = "0ee181ec08df7d7c911901ea38baf16f755114dc"
registries = "General"
uuid = "b5f81e59-6552-4d32-b1f0-c071b021bf89"
version = "1.0.0"

[[deps.InteractiveUtils]]
deps = ["Markdown"]
uuid = "b77e0a4c-d291-57a0-90e8-8db25a27a240"
version = "1.11.0"

[[deps.JuliaSyntaxHighlighting]]
deps = ["StyledStrings"]
uuid = "ac6e5ff7-fb65-4e79-a425-ec3bc9c03011"
version = "1.12.0"

[[deps.LibCURL]]
deps = ["LibCURL_jll", "MozillaCACerts_jll"]
uuid = "b27032c2-a3e7-50c8-80cd-2d36dbcbfd21"
version = "1.0.0"

[[deps.LibCURL_jll]]
deps = ["Artifacts", "CompilerSupportLibraries_jll", "LibSSH2_jll", "Libdl", "OpenSSL_jll", "Zlib_jll", "Zstd_jll", "nghttp2_jll"]
uuid = "deac9b47-8bc7-5906-a0fe-35ac56dc84c0"
version = "8.22.0+0"

[[deps.LibSSH2_jll]]
deps = ["Artifacts", "CompilerSupportLibraries_jll", "Libdl", "OpenSSL_jll", "Zlib_jll"]
uuid = "29816b5a-b9ab-546f-933c-edad1886dfa8"
version = "1.11.104+0"

[[deps.Libdl]]
uuid = "8f399da3-3557-5675-b5ff-fb832c97cbdb"
version = "1.11.0"

[[deps.LinearAlgebra]]
deps = ["Libdl", "OpenBLAS_jll", "libblastrampoline_jll"]
uuid = "37e2e46d-f89d-539d-b4ee-838fcccc9c8e"
version = "1.13.0"

[[deps.Logging]]
uuid = "56ddb016-857b-54e1-b83d-db4d58db5568"
version = "1.11.0"

[[deps.MIMEs]]
git-tree-sha1 = "c64d943587f7187e751162b3b84445bbbd79f691"
registries = "General"
uuid = "6c6e2e6c-3030-632d-7369-2d6c69616d65"
version = "1.1.0"

[[deps.Markdown]]
deps = ["Base64", "JuliaSyntaxHighlighting", "StyledStrings"]
uuid = "d6f4376e-aef5-505a-96c1-9c027394607a"
version = "1.11.0"

[[deps.MozillaCACerts_jll]]
uuid = "14a3606d-f60d-562e-9121-12d972cd8159"
version = "2026.11.5"

[[deps.NetworkOptions]]
uuid = "ca575930-c2e3-43a9-ace4-1e988b2c1908"
version = "1.3.0"

[[deps.OpenBLAS_jll]]
deps = ["Artifacts", "CompilerSupportLibraries_jll", "Libdl"]
uuid = "4536629a-c528-5b80-bd46-f80d51c5b363"
version = "0.3.30+1"

[[deps.OpenSSL_jll]]
deps = ["Artifacts", "Libdl"]
uuid = "458c3c95-2e84-50aa-8efc-19380b2a3a95"
version = "3.5.8+0"

[[deps.PlutoUI]]
deps = ["AbstractPlutoDingetjes", "Base64", "ColorTypes", "Dates", "Downloads", "FixedPointNumbers", "Hyperscript", "HypertextLiteral", "IOCapture", "InteractiveUtils", "Logging", "MIMEs", "Markdown", "Random", "Reexport", "URIs", "UUIDs"]
git-tree-sha1 = "79436d2d6f29a5d5b4e4749043a3f190d55631a3"
registries = "General"
uuid = "7f904dfe-b85e-4ff6-b463-dae2292396a8"
version = "0.7.81"

[[deps.Printf]]
deps = ["Unicode"]
uuid = "de0858da-6303-5e67-8744-51eddeeeb8d7"
version = "1.11.0"

[[deps.Random]]
deps = ["SHA"]
uuid = "9a3f8284-a2c9-5f02-9a11-845980a1fd5c"
version = "1.11.0"

[[deps.Reexport]]
git-tree-sha1 = "45e428421666073eab6f2da5c9d310d99bb12f9b"
registries = "General"
uuid = "189a3867-3050-52da-a836-e630ba90ab69"
version = "1.2.2"

[[deps.SHA]]
uuid = "ea8e919c-243c-51af-8825-aaa63cd721ce"
version = "1.0.0"

[[deps.Serialization]]
uuid = "9e88b42a-f829-5b0c-bbe9-9e923198166b"
version = "1.11.0"

[[deps.Statistics]]
deps = ["LinearAlgebra"]
git-tree-sha1 = "e2b53ce13a53367e96601081e33d34746b571bad"
registries = "General"
uuid = "10745b16-79ce-11e8-11f9-7d13ad32a3b2"
version = "1.11.5"

    [deps.Statistics.extensions]
    SparseArraysExt = ["SparseArrays"]

    [deps.Statistics.weakdeps]
    SparseArrays = "2f01184e-e22b-5df5-ae63-d93ebab69eaf"

[[deps.StyledStrings]]
uuid = "f489334b-da3d-4c2e-b8f0-e476e12c162b"
version = "1.11.0"

[[deps.Test]]
deps = ["InteractiveUtils", "Logging", "Random", "Serialization"]
uuid = "8dfed614-e22c-5e08-85e1-65c5234f0b40"
version = "1.11.0"

[[deps.Tricks]]
git-tree-sha1 = "311349fd1c93a31f783f977a71e8b062a57d4101"
registries = "General"
uuid = "410a4b4d-49e4-4fbc-ab6d-cb71b17b3775"
version = "0.1.13"

[[deps.URIs]]
deps = ["Serialization"]
git-tree-sha1 = "eb3b85ca904a1d1647b15acc091b113b8874b648"
registries = "General"
uuid = "5c2747f8-b7ea-4ff2-ba2e-563bfd36b1d4"
version = "1.7.3"

[[deps.UUIDs]]
deps = ["Random", "SHA"]
uuid = "cf7118a7-6976-5b1a-9a39-7adc72f591a4"
version = "1.11.0"

[[deps.Unicode]]
uuid = "4ec0a83e-493e-50e2-b9ac-8f72acf5a8f5"
version = "1.11.0"

[[deps.Zlib_jll]]
deps = ["Libdl"]
uuid = "83775a58-1f1d-513f-b197-d71354ab007a"
version = "1.3.2+0"

[[deps.Zstd_jll]]
deps = ["CompilerSupportLibraries_jll", "Libdl"]
uuid = "3161d3a3-bdf6-5164-811a-617609db77b4"
version = "1.5.7+1"

[[deps.libblastrampoline_jll]]
deps = ["Artifacts", "Libdl"]
uuid = "8e850b90-86db-534c-a0d3-1478176c7d93"
version = "5.15.0+0"

[[deps.nghttp2_jll]]
deps = ["Artifacts", "CompilerSupportLibraries_jll", "Libdl"]
uuid = "8e850ede-7688-5339-a07c-302acd2aaf8d"
version = "1.70.0+0"

[registries.General]
url = "https://github.com/JuliaRegistries/General.git"
uuid = "23338594-aafe-5451-b93e-139f81909106"
"""

# ╔═╡ Cell order:
# ╟─78466f54-d5fd-407b-93d6-d5bea95b65f9
# ╟─dd2ffd11-3bf8-4076-aa6b-a7f74485a3c0
# ╠═e0733be5-ea2d-4f9e-9352-b675bb7618a5
# ╟─508c8555-540e-4806-90a6-e2378757795d
# ╠═e6a90cc2-520d-4f4c-a906-b53b5722153a
# ╟─258371a8-1bfa-43e0-a199-4ac3bc1a958b
# ╠═b123bfa7-7077-43d3-b755-a4dd67931e94
# ╟─10c3f092-5a2c-48d2-81d2-b5471cf77142
# ╠═fd015252-f94e-435f-b02f-b84f94007b76
# ╟─a3c9ae6b-6828-4969-8045-24f60dcc82ca
# ╠═280e80b4-faf0-4b56-ad28-596654d6a522
# ╟─7afe855e-d496-43cd-8c26-c276f5e13de7
# ╠═913658df-4774-4a3c-8379-980f9a934756
# ╟─a120fe99-a521-4bc5-a051-449d9b4cd8d3
# ╠═d3fa8f7d-3c96-414d-b862-25315964d087
# ╟─687b3c3d-a866-4f4f-a482-98dc8152587f
# ╟─266a4b65-c1b3-41d9-820b-58d2df297c44
# ╟─aa1c47cb-1f42-4bf7-bd44-dabc6f0b865c
# ╟─65746d96-7f70-48a0-a388-7ad2a2516774
# ╟─28f315aa-cddc-4422-933b-019e06e97132
# ╟─9c40b6a3-2d19-4a2f-8959-73f3d01efa94
# ╟─6a101e2d-1053-43ba-9853-8ace6ad5f017
# ╟─df94d10f-9a78-4fab-baca-333f7b6466bf
# ╟─5b3a5d82-f34d-46a6-b8cc-4237ef01cc65
# ╟─242a28ab-2789-4221-86d8-a97b17d112fa
# ╟─df455839-4258-4f28-9c59-846d4d746fd3
# ╟─00000000-0000-0000-0000-000000000001
# ╟─00000000-0000-0000-0000-000000000002
