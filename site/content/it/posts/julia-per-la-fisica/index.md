---
title: "Julia per il calcolo scientifico: Eulero e Runge-Kutta a confronto"
date: 2026-12-13T01:30:00+01:00
description: "Un'introduzione a Julia attraverso un elaborato d'esame di Fisica: integrazione numerica di un'equazione differenziale con i metodi di Eulero e RK2, ordine di convergenza, errore di arrotondamento. Con il notebook eseguibile nel browser."
discipline: [matematica, scienza, tecnologia]
tags: [julia, equazioni differenziali, metodi numerici, pluto]
math: true
aliases: [/post/ciao-julia/]
translationKey: julia-eulero-rk2
image: soluzione.png
imageAlt: "Soluzione numerica di un'equazione differenziale con i metodi di Eulero e RK2, confrontata con la soluzione esatta."
---

Dopo la laurea in Ingegneria informatica ho deciso di iscrivermi al corso di laurea in Fisica dell'Università del Salento. Al secondo anno, l'esame di *Metodi statistici e computazionali* prevede un elaborato di calcolo numerico. Per svolgerlo ho scelto un linguaggio che non avevo mai utilizzato: Julia.

Questo articolo presenta il linguaggio attraverso quell'elaborato, ne discute i punti di forza e i limiti emersi nel lavoro e rende disponibile il codice, eseguibile direttamente nel browser.

## Il linguaggio

Julia è un linguaggio open source per il calcolo scientifico, sviluppato al MIT da Jeff Bezanson, Stefan Karpinski, Viral Shah e Alan Edelman, presentato nel 2012 e giunto alla versione 1.0 nel 2018. Il suo obiettivo dichiarato è superare il cosiddetto *problema dei due linguaggi*: prototipare in un linguaggio interpretato e produttivo (Python, MATLAB, R) e riscrivere le parti critiche in un linguaggio compilato (C, Fortran).

Due scelte di progetto lo rendono possibile:

- **Compilazione just-in-time.** Ogni funzione viene compilata in codice macchina, tramite LLVM, alla prima chiamata e per i tipi concreti degli argomenti ricevuti. Un ciclo scritto in forma elementare raggiunge prestazioni confrontabili con quelle del C, senza necessità di vettorizzare.
- **Dispatch multiplo.** Il metodo da eseguire viene scelto in base ai tipi di *tutti* gli argomenti. Lo stesso codice generico produce così implementazioni specializzate per `Float32`, `Float64`, numeri complessi o tipi definiti dall'utente.

## Il problema

La traccia richiede di integrare numericamente un problema di Cauchy del terzo ordine di cui è nota la soluzione analitica, in modo da poter misurare con esattezza l'errore dei metodi:

$$
\dddot w - w = 0, \qquad w(0) = 1,\quad \dot w(0) = 0,\quad \ddot w(0) = 0,
$$

$$
w(t) = \frac{1}{3}e^{t} + \frac{2}{3}e^{-t/2}\cos\!\left(\frac{\sqrt 3}{2}\,t\right), \qquad t \in [-1, 1].
$$

Si devono impiegare il metodo di Eulero esplicito e i metodi di Runge-Kutta del secondo ordine (RK2), confrontando l'errore locale e l'errore globale al variare del passo \(h\).

### Riduzione a sistema del primo ordine

Introducendo il vettore di stato \(\mathbf y = (w, \dot w, \ddot w)\), l'equazione diventa il sistema lineare a coefficienti costanti

$$
\dot{\mathbf y} = A\,\mathbf y, \qquad
A = \begin{pmatrix} 0 & 1 & 0 \\ 0 & 0 & 1 \\ 1 & 0 & 0 \end{pmatrix}, \qquad
\mathbf y(0) = (1, 0, 0),
$$

la cui soluzione esatta è \(\mathbf y(t) = e^{tA}\,\mathbf y(0)\). Poiché la condizione iniziale è assegnata nel punto medio dell'intervallo, l'integrazione si scompone in due problemi di Cauchy che partono da \(t = 0\): uno in avanti su \([0, 1]\) con passo \(h\), uno all'indietro su \([-1, 0]\) con passo \(-h\).

Con il pacchetto `StaticArrays`, che alloca vettori e matrici di dimensione fissa sullo stack, la trascrizione in Julia è pressoché letterale. `FP` è il tipo in virgola mobile scelto per l'intero calcolo:

```julia
const A = @SMatrix [0 1 0;
                    0 0 1;
                    1 0 0]
𝐲₀ = SVector{3, FP}(1, 0, 0)
𝐅(t, 𝐲) = A * 𝐲
```

### I metodi

Il metodo di Eulero approssima la soluzione lungo la tangente:

$$
\mathbf y_{j+1} = \mathbf y_j + h\,\mathbf F(t_j, \mathbf y_j).
$$

Il metodo di Heun, uno dei metodi RK2, valuta la pendenza all'inizio e alla fine di un passo di Eulero di prova e ne fa la media:

$$
\begin{aligned}
\mathbf k_0 &= h\,\mathbf F(t_j, \mathbf y_j), \\
\mathbf k_1 &= h\,\mathbf F(t_j + h,\ \mathbf y_j + \mathbf k_0), \\
\mathbf y_{j+1} &= \mathbf y_j + \tfrac12(\mathbf k_0 + \mathbf k_1).
\end{aligned}
$$

Per un sistema lineare a coefficienti costanti tutti i metodi RK2 producono la stessa matrice di passo, \(I + hA + \tfrac{h^2}{2}A^2\): lo sviluppo di Taylor di \(e^{hA}\) troncato al secondo ordine. Il codice riproduce le formule riga per riga:

```julia
passo_eulero(t, 𝐲, h) = 𝐲 + h * 𝐅(t, 𝐲)

function passo_heun(t, 𝐲, h)
    𝐤₀ = h * 𝐅(t, 𝐲)
    𝐤₁ = h * 𝐅(t + h, 𝐲 + 𝐤₀)
    return 𝐲 + (𝐤₀ + 𝐤₁) / 2
end
```

{{< figura src="soluzione.png" larga="pagina" alt="Tre grafici affiancati: w, la sua derivata prima e la seconda tra −1 e 1. La curva esatta è nera, i punti di RK2 ci stanno sopra, quelli di Eulero se ne staccano verso gli estremi." caption="Fig. 1 — Soluzione con passo \\(h = 1/8\\) per \\(w\\) e le sue prime due derivate. I punti di RK2 (arancio) giacciono sulla curva esatta; quelli di Eulero (blu) se ne discostano in misura crescente allontanandosi da \\(t = 0\\)." >}}

## Ordine di convergenza

L'errore locale di troncamento, cioè l'errore introdotto da un singolo passo a partire dalla soluzione esatta, è \(O(h^2)\) per Eulero e \(O(h^3)\) per RK2. Per percorrere un intervallo di lunghezza fissata occorrono \(N \propto 1/h\) passi, e gli errori locali si accumulano: l'errore globale

$$
E(h) = \max_j \bigl\lVert \mathbf y_j - \mathbf y(t_j) \bigr\rVert
$$

risulta \(O(h)\) per Eulero e \(O(h^2)\) per RK2. I metodi sono quindi rispettivamente del primo e del secondo ordine: dimezzando il passo, l'errore di Eulero si dimezza e quello di RK2 si riduce di un fattore quattro. I valori seguenti, calcolati in `Float64` con il codice del notebook, confermano la previsione:

```output
h = 1/8    Eulero 9.39e-02   RK2 3.96e-03
h = 1/16   Eulero 4.90e-02   RK2 1.03e-03
h = 1/32   Eulero 2.51e-02   RK2 2.62e-04
h = 1/64   Eulero 1.27e-02   RK2 6.63e-05
```

{{< figura src="errore_globale.png" larga="colonna" alt="Grafico logaritmico dell'errore globale in funzione del passo: due rette, quella di Eulero con pendenza 1 e quella di RK2 con pendenza 2." caption="Fig. 2 — Errore globale in scala bilogaritmica. Le rette hanno pendenza 1 (Eulero) e 2 (RK2), pari all'ordine dei metodi." >}}

## Errore di arrotondamento

L'analisi precedente presuppone un'aritmetica esatta. In virgola mobile ogni operazione introduce un errore relativo dell'ordine dell'epsilon di macchina \(\varepsilon\): circa \(1{,}2 \times 10^{-7}\) in `Float32` e \(2{,}2 \times 10^{-16}\) in `Float64`. Poiché il numero di passi cresce come \(1/h\), l'errore complessivo si può modellare come

$$
E(h) \approx C\,h^{p} + \frac{c\,\varepsilon}{h},
$$

con \(p\) ordine del metodo. Il primo termine decresce con \(h\), il secondo cresce: esiste un passo ottimale \(h^\ast \propto \varepsilon^{1/(p+1)}\), al di sotto del quale ridurre il passo peggiora il risultato. Il passo ottimale è tanto più grande quanto più alto è l'ordine del metodo.

Il dispatch multiplo rende questa verifica immediata. Le funzioni dell'elaborato non dichiarano il tipo numerico su cui operano, e l'intero calcolo dipende da una sola definizione:

```julia
FP = usa_fp32 ? Float32 : Float64
```

{{< figura src="errore_arrotondamento.png" larga="colonna" alt="Errore globale in Float32 e Float64 al variare del passo: in Float64 le rette continuano a scendere, in Float32 l'errore tocca un minimo e poi risale." caption="Fig. 3 — In `Float32` (punti) l'errore raggiunge un minimo, intorno a \\(h \\approx 10^{-3}\\) per RK2 e \\(h \\approx 3 \\times 10^{-5}\\) per Eulero, poi risale per effetto dell'arrotondamento. In `Float64` (tratteggio) l'errore continua a decrescere in tutto l'intervallo considerato." >}}

## Vantaggi

- **Notazione vicina a quella matematica.** Gli identificatori Unicode (\(\mathbf y_0\), \(\mathbf k_1\), \(\omega\)), inseriti negli editor con sequenze in stile LaTeX come `\bfy` e `\_0` seguite da Tab, e la moltiplicazione implicita (`2x`) permettono di confrontare il codice con le formule riga per riga. In un elaborato che si valuta leggendo entrambi, è un vantaggio concreto.
- **Prestazioni senza riscrittura.** Il codice scritto nella forma più diretta, cicli compresi, viene compilato in codice macchina efficiente: non è stato necessario vettorizzare né delegare parti del calcolo ad altri linguaggi.
- **Codice generico.** Grazie al dispatch multiplo, lo stesso codice è stato eseguito in precisione singola e doppia senza modifiche, rendendo lo studio dell'arrotondamento una variazione di una sola riga.
- **Ecosistema scientifico.** Sono disponibili librerie mature per le equazioni differenziali (`DifferentialEquations.jl`), i grafici (`Plots.jl`), la propagazione delle incertezze (`Measurements.jl`) e le unità di misura (`Unitful.jl`).
- **Notebook reattivi e riproducibili.** In Pluto la modifica di una cella provoca il ricalcolo di tutte le celle che ne dipendono, eliminando gli stati inconsistenti tipici dei notebook tradizionali. Il file è uno script Julia valido che incorpora l'elenco dei pacchetti con le relative versioni, e garantisce così un ambiente riproducibile.
- **Parallelismo nativo.** Con `Threads.@spawn` l'elaborato esegue in parallelo le due semi-integrazioni, i diversi metodi e i diversi passi, senza librerie esterne.

## Svantaggi

- **Latenza della prima esecuzione.** La compilazione just-in-time ha un costo all'avvio di ogni sessione: la prima apertura del notebook richiede alcuni minuti, e anche la prima chiamata di ogni funzione è sensibilmente più lenta delle successive.
- **Documentazione e comunità più ridotte.** Rispetto a Python sono disponibili meno guide e meno risposte a problemi comuni, e i materiali in lingua italiana sono pochi. La documentazione ufficiale resta la fonte principale.
- **Messaggi di errore prolissi.** Gli errori di tipo producono tracce che espongono tipi parametrici complessi, di difficile lettura per chi inizia.
- **Indicizzazione a partire da 1.** È coerente con la notazione matematica, ma è una fonte ricorrente di errori per chi proviene da C o Python.
- **Inserimento dei simboli Unicode.** Al di fuori di un editor che supporta le sequenze di completamento, gli identificatori come \(\mathbf y_0\) sono scomodi da digitare.

## Il notebook eseguibile

Per il blog ho preparato una versione ridotta dell'elaborato: lo stesso problema, riscritto in Julia senza dipendenze esterne e con grafici in SVG, compilato in WebAssembly con [Snapshot.jl](https://github.com/GroupTherapyOrg/Snapshot.jl). Il notebook viene eseguito interamente nel browser, senza installare Julia: al variare del numero di passi, il grafico della soluzione e gli errori vengono ricalcolati.

{{< sfida >}}
[**Apri il notebook interattivo**](/notebook/eulero-rk2/). Determina il numero minimo di passi per cui l'errore globale di RK2 scende sotto \(10^{-3}\). Verifica poi che il metodo di Eulero non raggiunga questa soglia nell'intervallo offerto dal cursore, e stima, dall'ordine del metodo, quanti passi gli sarebbero necessari.
{{< /sfida >}}
