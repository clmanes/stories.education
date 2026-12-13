# Figure degli articoli

`genera_figure.jl` produce le figure dell'articolo inglese
`site/content/en/posts/julia-for-physics/`. È una copia dello script dell'elaborato
d'esame con le etichette dei grafici tradotte; i calcoli sono gli stessi.

```sh
cd notebook/figure
julia --project=. -e 'using Pkg; Pkg.instantiate()'   # solo la prima volta
julia --project=. genera_figure.jl
```

Le immagini vengono scritte in `output/` (esclusa da git). Quelle usate nell'articolo:

| output/                     | articolo inglese     |
|-----------------------------|----------------------|
| `soluzione.png`             | `solution.png`       |
| `errore_globale.png`        | `global-error.png`   |
| `errore_arrotondamento.png` | `roundoff-error.png` |
