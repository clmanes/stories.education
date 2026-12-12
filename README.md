# stories.education

Blog STEAM (scienza, tecnologia, ingegneria, arte, matematica) con esempi in Julia.
Sito statico Hugo in `site/`, pubblicato su GitHub Pages all'indirizzo https://stories.education/.

```sh
cd site
hugo server -D          # anteprima locale con le bozze
hugo new posts/titolo.md  # nuovo post (in bozza)
```

Ogni push su `main` pubblica il sito (`.github/workflows/hugo.yml`).
