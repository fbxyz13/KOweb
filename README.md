# KOweb for KOReader
KOweb launches a local Chromium browser from KOReader on Kindle.
The current repository files launch the Chromium included in the Kindle firmware at `/usr/bin/chromium/bin/kindle_browser`. The launcher uses `--no-sandbox`, which disables Chromium’s security sandbox.
A separate Chromium 156 ARMHF browser has been run and rendered in QEMU. Testing on a physical Kindle has not yet been performed.
## Installation
Copy `kindlechromium.koplugin` to `koreader/plugins/`, restart KOReader and select **KOweb → Open a website…**.
