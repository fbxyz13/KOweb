# KOweb for KOReader

**Prototype 0.1.0 — not yet tested on an actual Kindle.**

This KOReader plugin attempts to open a web address using the Chromium binary already included in some Kindle firmware:

```text
/usr/bin/chromium/bin/kindle_browser
```

The browser and rendering remain on the Kindle: there is no remote server, streamed screen from another computer, or browser engine added to the package. The plugin passes the address to the local browser, temporarily releases the input devices already opened by KOReader, and attempts to reclaim them when the process exits.

## Trial installation

1. Verify that KOReader is installed and that `/usr/bin/chromium/bin/kindle_browser` exists on the Kindle.
2. Extract `kindlechromium.koplugin` from the ZIP and copy the entire folder to `koreader/plugins/`.
3. Restart KOReader. In the main menu, look for **KOweb → Open a website…**.
4. Enter an `http://` or `https://` URL; if you omit the protocol, the plugin adds `https://`.

To remove it, delete `kindlechromium.koplugin` and restart KOReader.

## Compatibility: verify on your Kindle

The indicated firmware, 5.20.3, does not by itself identify the model: Amazon lists that firmware for both the Paperwhite 2024 (12th generation) and the Paperwhite 2026. Community sources report local Chromium on Kindle firmware 5.16.4 and later, but the path and operation have not been verified here on the specific device. The current jailbreak table does not list the 2026 PW7/PW7SE model as supported by Véra; therefore, it is important to check the model/serial line under **Settings → Device Info** before trying a package.

The public launcher used as a reference was tested by its author on a 10th-generation Kindle running firmware 5.18.1. To use the full screen, that launcher stops the Kindle interface and restores it on exit. This prototype **does not stop or restart the Kindle interface**, because the behavior during KOReader and the return to KOReader are not documented for 5.20.3. The window might not occupy the screen correctly, exiting might not return control to KOReader, or startup might fail. Try it only if you know how to restart the device and recover KOReader.

## Browser limitations

This is the Chromium supplied by Amazon, not the latest version of Chrome/Chromium and not a standalone browser included in the plugin. It can open arbitrary URLs over HTTP/HTTPS, but it is not possible to promise that every site or every feature will work: modern sites may require newer APIs, codecs, certificates, or resources, and CAPTCHAs, DRM, video, pop-up windows, or complex authentication may be incompatible.

The launcher uses options compatible with public Kindle examples, including `--no-sandbox` and `--single-process`; `--no-sandbox` reduces the browser's security isolation. Avoid untrusted sites and do not enter sensitive data until the behavior has been verified.

## Technical sources

- [Public Kindle Shortcut Browser launcher](https://github.com/mitchellurgero/kindle-shortcut-browser), with startup of the local `kindle_browser` binary and a stated test on a 10th-generation Kindle / firmware 5.18.1.
- [KWebBrew](https://github.com/KindleModding/KWebBrew), which describes switching to the Chromium browser from firmware 5.16.4.
- [KindleModding model table](https://kindlemodding.org/kindle-hacking/models-table.html) and [Véra page](https://kindlemodding.org/jailbreaking/Vera/), for model/jailbreak compatibility.
- [Amazon's official Kindle firmware list](https://www.amazon.com/gp/help/customer/display.html?nodeId=GKMQC26VQQMM8XSW).

## Checks performed here

Local tests verify shell syntax, that the launcher passes URLs containing spaces/quotation marks as a single argument, and that it rejects non-HTTP(S) input. They do not run Chromium, install the plugin, or verify exiting/returning on a Kindle. Therefore, this package is a prototype to try on the device, not a verified release.
