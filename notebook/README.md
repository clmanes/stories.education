# Notebook del blog

Ogni notebook Pluto sta in una sua cartella: `notebook/<nome>/<nome>.jl`.
`esporta.jl` lo compila con [Snapshot.jl](https://github.com/GroupTherapyOrg/Snapshot.jl)
in una pagina statica con isole WebAssembly, pubblicata su `/notebook/<nome>/`
(in `site/static/notebook/<nome>/`, insieme al sorgente `.jl` scaricabile).

```sh
cd notebook
julia --project=. esporta.jl            # tutti i notebook
julia --project=. esporta.jl eulero-rk2 # uno solo
```

Perché i controlli (`@bind`) girino nel browser, il codice che dipende da loro deve
restare nel sottoinsieme che Snapshot sa compilare: tipi stabili (niente variabili che
cambiano tipo), funzioni passate come argomento specializzate (`f::F where {F}`),
niente `Plots`, `ccall` o thread. I grafici sono SVG scritti a mano (`grafico`).
Se una cella non compila, Snapshot la mostra statica: `esporta.jl` stampa quante
celle sono interattive.
