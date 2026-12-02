"""Patch the Ryoku SDDM theme in place after every activation.

Ryoku copies its qylock theme into /var/lib/ryoku/sddm-theme at runtime, so
the fixes cannot be applied to a store path:

- an empty password submission arms SDDM's PAM stack directly, which lets the
  fingerprint reader log in without typing anything;
- the full-screen cursor MouseArea gets hover enabled and stops eating clicks,
  which keeps the Wayland cursor visible over the greeter.
"""

import os
import sys

OLD_LOGIN = """        if (passInput.text.length === 0) {
            errText.text = ""
            passInput.forceActiveFocus()
            return
        }"""
NEW_LOGIN = """        // Touch / Fingerprint path: directly arm SDDM PAM on empty submission
        if (passInput.text.length === 0) {
            doLogin()
            return
        }"""

OLD_CURSOR = """    // Wayland Cursor Fix
    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.ArrowCursor
        z: -1
    }"""
NEW_CURSOR = """    // Wayland Cursor Fix (enabled hover & non-blocking)
    MouseArea {
        anchors.fill: parent
        hoverEnabled: true
        acceptedButtons: Qt.NoButton
        cursorShape: Qt.ArrowCursor
    }"""


def patch(path):
    if not os.path.exists(path):
        return
    mode = os.stat(path).st_mode
    os.chmod(path, 0o644)
    try:
        with open(path) as f:
            text = f.read()
        patched = text.replace(OLD_LOGIN, NEW_LOGIN).replace(OLD_CURSOR, NEW_CURSOR)
        if patched != text:
            with open(path, "w") as f:
                f.write(patched)
    finally:
        os.chmod(path, mode)


for qml in sys.argv[1:]:
    try:
        patch(qml)
    except Exception:  # never fail system activation over a theme patch
        pass
