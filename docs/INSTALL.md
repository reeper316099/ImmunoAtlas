# Installing ImmunoAtlas

The installers are not signed by Apple or Microsoft (that needs paid developer certificates), so your computer
will warn you. Only continue if you downloaded the file from this project's Releases page.

Optional check: compare the file's SHA-256 with its line in `SHA256SUMS` on the same release.
macOS: `shasum -a 256 <file>`. Linux: `sha256sum <file>`. Windows PowerShell: `Get-FileHash <file>`.

## macOS (12 or later)
1. Open the `.dmg` and drag ImmunoAtlas to Applications.
2. Open it once. macOS blocks it.
3. System Settings → Privacy & Security → scroll down → **Open Anyway**, then **Open**.
   Source: [Apple support, "Safely open apps on your Mac"](https://support.apple.com/en-us/102445).

Do not turn off Gatekeeper. A managed (school or work) Mac may not allow this at all.

## Windows (64-bit)
**Untested locally, verified only by CI.**
1. Run `ImmunoAtlas-<version>-windows-setup.exe`.
2. If SmartScreen says it protected your PC, choose **More info**, then **Run anyway**.
   (These button names have not been checked by us on a real PC.)

It installs for your user only. Remove it from Settings → Apps.

## Linux (x86-64, Ubuntu 24.04 or newer)
**Untested locally, verified only by CI.**
```
sudo apt install ./immunoatlas_<version>_amd64.deb
```
Remove with `sudo apt remove immunoatlas`. Other distributions and older releases are not supported.

## Your data
Progress is one local file. Uninstalling may leave it behind.
