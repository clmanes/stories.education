# Esporta ogni notebook Pluto di questa cartella in una pagina statica con
# isole WebAssembly (Snapshot.jl), dentro il sito: site/static/notebook/<nome>/.
#
#   cd notebook && julia --project=. esporta.jl            # tutti
#   cd notebook && julia --project=. esporta.jl eulero-rk2 # uno solo

using Snapshot

const QUI = @__DIR__
const SITO = joinpath(QUI, "..", "site", "static", "notebook")

nomi = isempty(ARGS) ? filter(d -> isfile(joinpath(QUI, d, d * ".jl")), readdir(QUI)) : ARGS

for nome in nomi
    sorgente = joinpath(QUI, nome, nome * ".jl")
    uscita = joinpath(SITO, nome)
    rm(uscita; force = true, recursive = true)
    mkpath(uscita)
    @info "Esporto $nome"
    export_notebook(sorgente; output_dir = uscita, theme_picker = false)
    # La pagina diventa /notebook/<nome>/; il sorgente resta scaricabile accanto
    mv(joinpath(uscita, nome * ".html"), joinpath(uscita, "index.html"))
    cp(sorgente, joinpath(uscita, nome * ".jl"))
    copertura = joinpath(uscita, nome * ".islands", "coverage.json")
    isfile(copertura) && println(nome, ": ", read(copertura, String))
    for f in ("report.json", "coverage.json")   # diagnostica, non serve online
        rm(joinpath(uscita, nome * ".islands", f); force = true)
    end
end
