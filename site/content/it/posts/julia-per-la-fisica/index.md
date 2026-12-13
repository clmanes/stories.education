---
title: "Ciao, Julia"
date: 2026-12-13T01:30:00+01:00
description: "Mi sono iscritto a Fisica e per l'esame di Metodi statistici e computazionali ho scelto un linguaggio nuovo. Cosa mi ha dato Julia, cosa mi è costato, e l'elaborato da eseguire nel browser."
discipline: [matematica, scienza, tecnologia]
tags: [julia, equazioni differenziali, metodi numerici, pluto]
math: true
aliases: [/post/ciao-julia/]
image: soluzione.png
imageAlt: "Soluzione numerica di un'equazione differenziale con i metodi di Eulero e RK2, confrontata con la soluzione esatta."
---

Mi sono appena iscritto alla facoltà di Fisica, all'Università del Salento. Il primo esame con un computer di mezzo è stato *Metodi statistici e computazionali*, e per svolgere l'elaborato ho deciso di usare un linguaggio che non avevo mai usato: Julia.

Questo è il primo post del blog, e parte da lì: che cos'è Julia, che cosa ci ho fatto, dove mi ha aiutato e dove no. In fondo c'è l'elaborato, che puoi eseguire nel browser senza installare niente.

## Che cos'è Julia

Julia è un linguaggio open source pensato per il calcolo scientifico, nato al MIT e arrivato alla versione 1.0 nel 2018. Si scrive come un linguaggio di scripting, con la sintassi corta di Python o MATLAB, ma il codice viene compilato in codice macchina la prima volta che lo esegui. Il risultato è che un ciclo `for` scritto in modo ovvio va veloce quasi quanto in C, senza doverlo riscrivere in un altro linguaggio.

## L'esercizio

La traccia chiedeva di risolvere al computer un'equazione differenziale di cui si conosce già la soluzione esatta, così da poter misurare quanto sbagliano i metodi numerici:

$$
w''' - w = 0, \qquad w(0) = 1,\ w'(0) = 0,\ w''(0) = 0,
$$

$$
w(t) = \frac{1}{3}e^{t} + \frac{2}{3}e^{-t/2}\cos\!\left(\frac{\sqrt 3}{2}\,t\right).
$$

Va risolta sull'intervallo \([-1, 1]\) con due metodi, Eulero e Runge-Kutta del secondo ordine (RK2), confrontando l'errore che commettono a ogni passo e quello accumulato in funzione del passo \(h\).

Il primo trucco è trasformare un'equazione del terzo ordine in tre equazioni del primo: lo stato è il vettore \(\mathbf y = (w, w', w'')\) e l'equazione diventa \(\mathbf y' = A\,\mathbf y\), con una matrice \(A\) che sposta le componenti di un posto. In Julia, con il pacchetto `StaticArrays`, è quasi la stessa scrittura:

```julia
const A = @SMatrix [0 1 0;
                    0 0 1;
                    1 0 0]
𝐲₀ = SVector{3, FP}(1, 0, 0)
𝐅(t, 𝐲) = A * 𝐲
```

I due metodi sono una riga e quattro righe. Eulero segue la tangente; Heun, uno dei metodi RK2, fa un passo di prova e usa la media delle due pendenze:

```julia
passo_eulero(t, 𝐲, h) = 𝐲 + h * 𝐅(t, 𝐲)

function passo_heun(t, 𝐲, h)
    𝐤₀ = h * 𝐅(t, 𝐲)
    𝐤₁ = h * 𝐅(t + h, 𝐲 + 𝐤₀)
    return 𝐲 + (𝐤₀ + 𝐤₁) / 2
end
```

{{< figura src="soluzione.png" larga="pagina" alt="Tre grafici affiancati: w, la sua derivata prima e la seconda tra −1 e 1. La curva esatta è nera, i punti di RK2 ci stanno sopra, quelli di Eulero se ne staccano verso gli estremi." caption="Fig. 1 — Con passo \\(h = 1/8\\) i punti di RK2 (arancio) stanno sulla curva esatta; quelli di Eulero (blu) se ne allontanano man mano che ci si allontana da \\(t = 0\\)." >}}

## Quanto sbagliano

L'errore di un singolo passo è proporzionale a \(h^2\) per Eulero e a \(h^3\) per RK2. Per attraversare l'intervallo servono circa \(1/h\) passi, e gli errori si sommano: l'errore finale è proporzionale a \(h\) per Eulero e a \(h^2\) per RK2. Dimezzando il passo, Eulero sbaglia la metà, RK2 un quarto. Ecco i numeri, calcolati con il codice del notebook:

```output
h = 1/8    Eulero 9.39e-02   RK2 3.96e-03
h = 1/16   Eulero 4.90e-02   RK2 1.03e-03
h = 1/32   Eulero 2.51e-02   RK2 2.62e-04
h = 1/64   Eulero 1.27e-02   RK2 6.63e-05
```

{{< figura src="errore_globale.png" larga="colonna" alt="Grafico logaritmico dell'errore globale in funzione del passo: due rette, quella di Eulero con pendenza 1 e quella di RK2 con pendenza 2." caption="Fig. 2 — In scala logaritmica l'errore globale è una retta: pendenza 1 per Eulero, pendenza 2 per RK2." >}}

C'è però un limite che la teoria dei metodi non vede. Il computer rappresenta i numeri con un numero finito di cifre, e a ogni passo arrotonda. Con passi piccolissimi i passi diventano milioni e gli arrotondamenti si accumulano: sotto una certa soglia l'errore **risale**. In Julia per vederlo basta cambiare un tipo: lo stesso codice gira in `Float64` (circa 16 cifre) o in `Float32` (circa 7), perché nell'elaborato tutto dipende da una sola variabile:

```julia
FP = usa_fp32 ? Float32 : Float64
```

{{< figura src="errore_arrotondamento.png" larga="colonna" alt="Errore globale in Float32 e Float64 al variare del passo: in Float64 le rette continuano a scendere, in Float32 l'errore tocca un minimo e poi risale." caption="Fig. 3 — In `Float32` (punti) l'errore scende finché l'arrotondamento non prende il sopravvento, poi risale. In `Float64` (tratteggio), nello stesso intervallo, continua a scendere." >}}

## Vantaggi

- **Il codice somiglia alla matematica.** Posso chiamare le variabili \(\mathbf y_0\), \(\mathbf k_1\), \(\omega\) come sul quaderno (nell'editor si scrivono `\bfy`, `\_0` più Tab), e scrivere `2x` al posto di `2 * x`. Per un esame in cui il codice va letto insieme alle formule, è un vantaggio reale.
- **È veloce senza fatica.** I cicli scritti nel modo più semplice girano a velocità da linguaggio compilato. Non ho dovuto vettorizzare niente né passare a C per le parti lente.
- **Lo stesso codice per tipi diversi.** Le funzioni non dicono se lavorano con `Float32`, `Float64` o altro: Julia le compila per il tipo che arriva. È quello che ha reso lo studio dell'arrotondamento una riga sola.
- **Un ecosistema scientifico serio.** Per le equazioni differenziali c'è `DifferentialEquations.jl`, per i grafici `Plots`, per le grandezze con incertezza `Measurements`, per le unità di misura `Unitful`.
- **Pluto.** I notebook di Pluto sono reattivi: cambi un valore e si ricalcola tutto ciò che ne dipende. Il file è un normale script Julia, e tiene dentro di sé l'elenco dei pacchetti con le versioni, quindi chi lo apre ottiene lo stesso ambiente.
- **Il parallelismo è nel linguaggio.** Con `Threads.@spawn` ho fatto girare in parallelo le due metà dell'intervallo e i diversi passi, senza librerie esterne.

## Svantaggi

- **La prima volta è lenta.** Ogni sessione nuova compila il codice e i pacchetti prima di eseguirli. La prima apertura del notebook richiede qualche minuto, e anche il primo grafico si fa aspettare. Dopo, è veloce.
- **Meno materiale in giro.** Rispetto a Python ci sono meno tutorial, meno risposte già scritte e pochissimo in italiano. Quando qualcosa non va, tocca leggere la documentazione.
- **Gli errori sono lunghi.** Un errore di tipo produce messaggi pieni di tipi parametrici, difficili da leggere all'inizio.
- **Gli indici partono da 1.** Comodo per chi viene dalla matematica, una trappola continua per chi viene da C o Python.
- **I simboli Unicode vanno digitati.** Fuori da un editor che conosce le scorciatoie, \(\mathbf y_0\) è scomodo da scrivere.

## Prova tu

Ho riscritto l'elaborato in una versione per il blog: stesso esercizio, codice in Julia puro e grafici disegnati in SVG, compilati in WebAssembly con [Snapshot.jl](https://github.com/GroupTherapyOrg/Snapshot.jl). Gira nel browser, senza installare Julia: sposti il cursore del passo e il grafico e gli errori si aggiornano.

{{< sfida >}}
[**Apri il notebook interattivo**](/notebook/eulero-rk2/). Quanti passi servono a RK2 per sbagliare meno di un millesimo? E Eulero, con i passi che offre il cursore, ci arriva mai? Prova a stimare quanti gliene servirebbero, sapendo che il suo errore si dimezza a ogni raddoppio.
{{< /sfida >}}

Se vuoi eseguirlo sul tuo computer, servono Julia e Pluto. Ci sono la [versione per il blog](/notebook/eulero-rk2/eulero-rk2.jl), l'[elaborato originale](esame.jl) e il [PDF dell'elaborato](elaborato-esame.pdf), con tutta la teoria.
