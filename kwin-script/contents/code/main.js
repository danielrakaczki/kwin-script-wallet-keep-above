/*
 * Wallet Keep Above — KWin script
 *
 * Problem: at session start (especially with autologin), the KDE Wallet
 * (org.kde.ksecretd) and GNOME Keyring (gcr-prompter) unlock dialogs can open
 * buried behind other windows and without keyboard focus. On Wayland the
 * wallet daemons cannot force their dialog above other windows, so KWin has
 * to do it.
 *
 * Fix: whenever a matching dialog window appears, mark it keep-above and give
 * it focus.
 */
(function () {
    "use strict";

    // Window-class substrings to match (compared lowercased).
    var CLASSES = ["ksecretd", "gcr-prompter", "kwalletd"];

    function matches(win) {
        var cls = String(win.resourceClass || "").toLowerCase();
        if (!cls) {
            return false;
        }
        for (var i = 0; i < CLASSES.length; i++) {
            if (cls.indexOf(CLASSES[i]) !== -1) {
                return true;
            }
        }
        return false;
    }

    function pin(win) {
        try {
            win.keepAbove = true;
        } catch (e) {
            print("walletKeepAbove: could not set keepAbove on [" + win.resourceClass + "]: " + e);
            return;
        }
        try {
            workspace.activeWindow = win;
        } catch (e) {
            print("walletKeepAbove: could not focus [" + win.resourceClass + "]: " + e);
        }
        print("walletKeepAbove: pinned [" + win.resourceClass + "] (keepAbove, focused)");
    }

    function onWindowAdded(win) {
        if (matches(win)) {
            pin(win);
        }
    }

    workspace.windowAdded.connect(onWindowAdded);

    // Handle dialogs that are already open when the script (re)loads.
    var existing = workspace.windowList();
    for (var i = 0; i < existing.length; i++) {
        onWindowAdded(existing[i]);
    }

    print("walletKeepAbove: script loaded");
})();