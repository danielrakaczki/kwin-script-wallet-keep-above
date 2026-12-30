#!/usr/bin/env bash
#
# Remove the "Wallet Keep Above" KWin script.
set -euo pipefail

SCRIPT_ID="com.github.danielrakaczki.walletKeepAbove"

if command -v kpackagetool6 >/dev/null 2>&1; then
    KPT="kpackagetool6"
    KWRITE="kwriteconfig6"
    QDBUS="qdbus6"
elif command -v kpackagetool5 >/dev/null 2>&1; then
    KPT="kpackagetool5"
    KWRITE="kwriteconfig5"
    QDBUS="qdbus"
else
    echo "error: kpackagetool6/kpackagetool5 not found." >&2
    exit 1
fi

# --- disable it ------------------------------------------------------------
# NOTE: kwriteconfig6 --delete is broken on some KF6 versions (silent no-op),
# so we write "false" instead — KWin unloads the script on reconfigure.
$KWRITE --file kwinrc --group Plugins --key "${SCRIPT_ID}Enabled" false

# --- remove the package ------------------------------------------------------
if $KPT --type=KWin/Script --list 2>/dev/null | grep -q "$SCRIPT_ID"; then
    $KPT --type=KWin/Script --remove "$SCRIPT_ID"
else
    echo "$SCRIPT_ID was not installed; nothing to remove."
fi

$QDBUS org.kde.KWin /KWin org.kde.KWin.reconfigure >/dev/null 2>&1 || true
# KWin does not always unload an already-running script instance when its
# package is removed; unload it explicitly so the fix stops immediately.
$QDBUS org.kde.KWin /Scripting org.kde.kwin.Scripting.unloadScript "$SCRIPT_ID" >/dev/null 2>&1 || true

echo "Uninstalled $SCRIPT_ID."
echo "Wallet unlock dialogs will again behave like any other window."
