// Pulsante "Copia" sui blocchi di codice.
if (navigator.clipboard) {
  for (const button of document.querySelectorAll(".code .copy")) {
    const label = button.textContent;
    button.hidden = false;
    button.addEventListener("click", async () => {
      const code = button.closest(".code").querySelector("pre code");
      try {
        await navigator.clipboard.writeText(code.innerText.replace(/\n$/, ""));
        button.textContent = button.dataset.copied;
      } catch {
        button.textContent = button.dataset.failed;
      }
      button.classList.add("is-done");
      setTimeout(() => {
        button.textContent = label;
        button.classList.remove("is-done");
      }, 2000);
    });
  }
}
