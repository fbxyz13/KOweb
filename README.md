# Kindle Chromium locale per KOReader

**Prototipo 0.1.0 — non ancora provato su un Kindle reale.**

Questo plugin di KOReader prova ad aprire un indirizzo web usando il binario Chromium già incluso in alcuni firmware Kindle:

```text
/usr/bin/chromium/bin/kindle_browser
```

Il browser e il rendering restano sul Kindle: non c'è un server remoto, una schermata trasmessa da un altro computer o un motore browser aggiunto al pacchetto. Il plugin passa l'indirizzo al browser locale, rilascia temporaneamente i dispositivi di input già aperti da KOReader e tenta di riprenderli quando il processo termina.

## Installazione di prova

1. Verifica che KOReader sia installato e che sul Kindle esista `/usr/bin/chromium/bin/kindle_browser`.
2. Estrai `kindlechromium.koplugin` dallo ZIP e copia l'intera cartella in `koreader/plugins/`.
3. Riavvia KOReader. Nel menu principale cerca **Kindle Chromium locale → Apri un sito…**.
4. Inserisci un URL `http://` o `https://`; se ometti il protocollo, il plugin aggiunge `https://`.

Per rimuoverlo, elimina `kindlechromium.koplugin` e riavvia KOReader.

## Compatibilità: da verificare sul tuo Kindle

Il firmware indicato, 5.20.3, non identifica da solo il modello: Amazon elenca quel firmware sia per Paperwhite 2024 (12ª generazione) sia per Paperwhite 2026. Le fonti della comunità riportano Chromium locale su firmware Kindle 5.16.4 e successivi, ma il percorso e il funzionamento non sono stati verificati qui sul dispositivo specifico. La tabella di jailbreak corrente non elenca il modello 2026 PW7/PW7SE come supportato da Véra; è quindi importante controllare la riga modello/seriale in **Impostazioni → Informazioni dispositivo** prima di provare un pacchetto.

Il launcher pubblico usato come riferimento è stato testato dal suo autore su Kindle 10ª generazione con firmware 5.18.1. Per usare lo schermo intero quel launcher arresta l'interfaccia Kindle e la ripristina all'uscita. Questo prototipo **non arresta né riavvia l'interfaccia Kindle**, perché il comportamento durante KOReader e il rientro a KOReader non sono documentati per 5.20.3. La finestra potrebbe non occupare correttamente lo schermo, l'uscita potrebbe non restituire il controllo a KOReader o l'avvio potrebbe non riuscire. Provalo solo se sai riavviare il dispositivo e recuperare KOReader.

## Limiti del browser

Questo è il Chromium fornito da Amazon, non l'ultima versione di Chrome/Chromium né un browser autonomo incluso nel plugin. Può aprire URL arbitrari via HTTP/HTTPS, ma non è possibile promettere che tutti i siti o tutte le funzioni funzionino: siti moderni possono richiedere API, codec, certificati o risorse più recenti, e CAPTCHA, DRM, video, finestre popup o autenticazioni complesse possono essere incompatibili.

Il launcher usa opzioni compatibili con gli esempi pubblici per Kindle, incluse `--no-sandbox` e `--single-process`; `--no-sandbox` riduce l'isolamento di sicurezza del browser. Evita siti non attendibili e non inserire dati sensibili finché il comportamento non è stato verificato.

## Fonti tecniche

- [Launcher pubblico Kindle Shortcut Browser](https://github.com/mitchellurgero/kindle-shortcut-browser), con avvio del binario locale `kindle_browser` e test dichiarato su Kindle 10ª generazione / firmware 5.18.1.
- [KWebBrew](https://github.com/KindleModding/KWebBrew), che descrive il passaggio al browser Chromium da firmware 5.16.4.
- [Tabella modelli KindleModding](https://kindlemodding.org/kindle-hacking/models-table.html) e [pagina Véra](https://kindlemodding.org/jailbreaking/Vera/), per la compatibilità modello/jailbreak.
- [Lista ufficiale firmware Kindle di Amazon](https://www.amazon.com/gp/help/customer/display.html?nodeId=GKMQC26VQQMM8XSW).

## Verifiche fatte qui

I test locali verificano la sintassi shell, che il launcher passi URL con spazi/virgolette come un singolo argomento e che rifiuti input non HTTP(S). Non eseguono Chromium, non installano il plugin e non verificano l'uscita/rientro su Kindle. Perciò il pacchetto è un prototipo da provare sul dispositivo, non una release verificata.
