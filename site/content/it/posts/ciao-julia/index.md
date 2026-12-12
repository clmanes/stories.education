---
title: "Ciao, Julia"
date: 2026-12-13T00:30:00+01:00
draft: true
description: "Quanti punti a caso servono per indovinare π? Un esperimento da fare in un minuto, con poche righe di codice."
discipline: [matematica, tecnologia]
tags: [julia, probabilità]
math: true
---

Disegna un quarto di cerchio dentro un quadrato di lato uno. Se lanci punti a caso nel quadrato, la frazione che cade dentro il cerchio si avvicina all'area del quarto di cerchio, cioè π/4. Più punti lanci, più la stima migliora.

{{< figura src="quarto-di-cerchio.svg" alt="Un quadrato con un quarto di cerchio: i punti rossi cadono dentro il cerchio, quelli neri fuori." caption="Fig. 1 — I punti rossi cadono dentro il quarto di cerchio: sono circa π/4 di tutti i punti." width="420" height="420" >}}

Un punto \((x, y)\) cade nel cerchio quando \(x^2 + y^2 \le 1\). Basta contare:

```julia
# Approssimare π con il metodo Monte Carlo
function stima_pi(n)
    dentro = count(_ -> rand()^2 + rand()^2 ≤ 1, 1:n)
    return 4 * dentro / n
end

stima_pi(1_000_000)
```

Ogni volta che la esegui ottieni un numero un po' diverso, sempre vicino a π:

```output
3.141632
```

## Perché funziona

La probabilità che un punto cada nel cerchio è il rapporto tra le aree:

$$
\pi \approx 4 \cdot \frac{\text{punti nel cerchio}}{\text{punti totali}}
$$

L'errore si riduce come \(1/\sqrt{n}\): per guadagnare una cifra decimale servono cento volte più punti.

{{< sfida >}}
Esegui `stima_pi(100)` e poi `stima_pi(10^8)`. Di quante cifre corrette migliora la stima? Quanto tempo in più ci vuole?
{{< /sfida >}}
