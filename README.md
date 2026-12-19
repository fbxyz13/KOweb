# KOweb for KOReader

KOweb launches an independent Chromium 156 ARMHF browser locally from KOReader on a jailbroken Kindle. The release ZIP contains the browser runtime and the KOReader plugin. Chromium provides an address bar, tabs, bookmarks and browsing history.

![Chromium 156 window running in QEMU, not on a Kindle](https://github.com/fbxyz13/KOweb/releases/download/v0.1.0/KOweb-QEMU.png)

*Chromium and a local test page running in ARM emulation with QEMU. A physical Kindle test has not yet been performed.*

## Install

1. Download `KOweb.koplugin-0.1.1.zip` from [Releases](https://github.com/fbxyz13/KOweb/releases).
2. Extract the ZIP. Copy the entire `KOweb.koplugin` folder, including its `runtime`, `bin`, and `licenses` folders, into the KOReader `plugins` folder on the Kindle.
3. Restart KOReader and select **Tools → Web Browser → Open a website…**. Enter an address and select **Open**.

The browser keeps its profile in `KOweb.koplugin/profile`. To remove KOweb, remove the `KOweb.koplugin` folder.

## Security

The launcher uses `--no-sandbox` and `--single-process`; this disables Chromium's normal security sandbox and reduces browser isolation. Use trusted sites and avoid entering sensitive information. Chromium and its included libraries need updating to receive security fixes.

## Tests and source

Chromium 156.0.8078.149 ARMHF rendered a local HTTP test page with its normal browser window in QEMU. The launch script's URL validation and argument handling were checked separately. Testing on a physical Kindle remains to be done.

The browser runtime includes Debian Bookworm ARMHF packages. Copyright notices and a package manifest are included under `KOweb.koplugin/licenses`. Debian source packages are available through [Debian Sources](https://sources.debian.org/) and [the Debian security archive](https://security.debian.org/debian-security/). Chromium source: [Debian Chromium source](https://sources.debian.org/src/chromium/).
