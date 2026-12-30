#!/usr/bin/env bash
#
# Install (or upgrade) the "Wallet Keep Above" KWin script.
# Idempotent: safe to run repeatedly.
set -euo pipefail

SCRIPT_ID="com.github.danielrakaczki.walletKeepAbove"
REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PKG_DIR="$REPO_DIR/kwin-script"

# --- find the right tool chain -------------------------------------------
if command -v kpackagetool6 >/dev/null 2>&1; then
    KPT="kpackagetool6"
    KWRITE="kwriteconfig6"
    QDBUS="qdbus6"
elif command -v kpackagetool5 >/dev/null 2>&1; then
    echo "error: Plasma 5 detected (kpackagetool5)." >&2
    echo "This script requires the KWin 6 scripting API." >&2
    echo "See the \"Plasma 5 / no-script alternative\" section of README.md for a" >&2
    echo "window-rule based fix that also works on Plasma 5." >&2
    exit 1
else
    echo "error: kpackagetool6 not found. Is KDE Plasma installed?" >&2
    exit 1
fi

if [ ! -d "$PKG_DIR" ]; then
    echo "error: package directory not found: $PKG_DIR" >&2
    exit 1
fi

# --- install or upgrade ---------------------------------------------------
if $KPT --type=KWin/Script --list 2>/dev/null | grep -q "$SCRIPT_ID"; then
    echo "Upgrading $SCRIPT_ID ..."
    $KPT --type=KWin/Script --upgrade "$PKG_DIR"
else
    echo "Installing $SCRIPT_ID ..."
    $KPT --type=KWin/Script --install "$PKG_DIR"
fi

# --- enable it -------------------------------------------------------------
$KWRITE --file kwinrc --group Plugins --key "${SCRIPT_ID}Enabled" true
$QDBUS org.kde.KWin /KWin org.kde.KWin.reconfigure >/dev/null 2>&1 || true

echo
echo "Done. Wallet unlock dialogs (KDE Wallet + GNOME Keyring) will now be"
echo "kept above all windows and focused."
echo
echo "If it does not take effect right away, log out and back in, or enable it"
echo "manually under System Settings -> Window Management -> KWin Scripts."
