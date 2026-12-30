# Wallet Keep Above

A KWin script that keeps **KDE Wallet** and **GNOME Keyring** unlock dialogs
above all other windows and gives them keyboard focus — so they are never
buried at login.

![The KDE Wallet unlock dialog on top of other windows](docs/screenshot.png)

## Why this exists

If your wallet is locked when you log in (very common with autologin enabled),
the unlock prompt pops up — but on Wayland it can open **behind** your other
windows and **without focus**. You click the wrong window, type your password
into it, nothing happens, and the prompt times out.

The cause: on Wayland the wallet daemons (`org.kde.ksecretd` for KWallet,
`gcr-prompter` for GNOME Keyring) cannot force their dialog above other
windows — only the compositor (KWin) can do that. KWin's focus-stealing
prevention then happily buries the new dialog. This is a long-standing
upstream issue (KDE bug 141267, 528518); until it is fixed there, KWin has to
step in, which is exactly what this script does.

The script watches for new windows whose class matches a known list
(`ksecretd`, `gcr-prompter`, `kwalletd`) and sets them
*keep above* + focused the moment they appear.

## Install

Requires **KDE Plasma 6 / KWin 6** (Wayland or X11).

### One-liner

```bash
curl -fsSL https://raw.githubusercontent.com/danielrakaczki/kwin-script-wallet-keep-above/main/install.sh | bash
```

### From a clone

```bash
git clone https://github.com/danielrakaczki/kwin-script-wallet-keep-above
cd kwin-script-wallet-keep-above
./install.sh
```

### Arch / CachyOS

```bash
yay -S kwin-script-wallet-keep-above
```

Then enable the script once (the AUR package does not enable it for you):
System Settings → *Window Management* → *KWin Scripts* → enable
**Wallet Keep Above**, or from a terminal:

```bash
kwriteconfig6 --file kwinrc --group Plugins \
    --key com.github.danielrakaczki.walletKeepAboveEnabled true
qdbus6 org.kde.KWin /KWin org.kde.KWin.reconfigure
```

`install.sh` does all of this for you (install via `kpackagetool6`, enable,
reload KWin). It is idempotent — running it again upgrades the script.

## Which dialogs are covered

The script pins windows whose class contains `ksecretd` (KDE Wallet),
`gcr-prompter` (GNOME Keyring) or `kwalletd` (older KWallet). The list is
hard-coded at the top of `contents/code/main.js` (`var CLASSES = [...]`);
edit that line and re-run `./install.sh` if you want to cover more prompts
(e.g. add `pinentry` for GnuPG).

## Uninstall

```bash
./uninstall.sh
```

(Or: *KWin Scripts* → disable + remove, or `kpackagetool6 --type=KWin/Script --remove com.github.danielrakaczki.walletKeepAbove`.)

## Troubleshooting

- **Nothing happens after install?** The script must be *enabled* in
  System Settings → Window Management → KWin Scripts (or via `kwriteconfig6`,
  see above). If it still does not load, log out and back in.
- **Check it is loaded:**

  ```bash
  qdbus6 org.kde.KWin /Scripting org.kde.kwin.Scripting.isScriptLoaded com.github.danielrakaczki.walletKeepAbove
  journalctl --user --since "-5min" | grep walletKeepAbove
  ```

  Every pinned dialog prints a `walletKeepAbove: pinned [...]` line.

## Plasma 5 / no-script alternative

The script needs the KWin 6 scripting API. On Plasma 5 (or if you prefer no
script at all), the same fix works with plain **window rules**:

System Settings → *Window Management* → *Window Rules* → *Add New…* →
*Detect Window Properties*, click your unlock dialog, then set:

- **Keep above** → *Force* (Yes)
- **Accept focus** → *Force* (Yes)

Repeat once per dialog (KDE Wallet: window class contains `ksecretd`;
GNOME Keyring: `gcr-prompter`).

Equivalent `kwinrulesrc` snippet (Plasma 5: `kwriteconfig5`, Plasma 6:
`kwriteconfig6`; then `qdbus6 org.kde.KWin /KWin org.kde.KWin.reconfigure`):

```ini
[ksecretd-popup]
Description=KWallet unlock popup (ksecretd): always on top and keep focus
wmclass=ksecretd
wmclassMatch=substring
aboverule=2
acceptfocusrule=2

[gcr-prompter-popup]
Description=GNOME Keyring unlock prompt (gcr-prompter): always on top and keep focus
wmclass=gcr-prompter
wmclassMatch=substring
aboverule=2
acceptfocusrule=2
```

(Add both UUIDs to the `Order=` key under `[General]`, or let the KCM manage
the order.)

## How it works

The script is a standard KWin script package (`KPackageStructure:
KWin/Script`). On `workspace.windowAdded` it checks the window class against
the known list; on a match it sets `keepAbove = true` and activates the
window. It also pins dialogs that are already open when the script loads
(session start). No window rules, no daemons patched, wallet stays encrypted.

## License

MIT — see [LICENSE](LICENSE).
