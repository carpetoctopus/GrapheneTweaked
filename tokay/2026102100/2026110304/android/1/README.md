# Dev notes
There are two implementations of the on-screen navigation bar:
    - The taskbar, part of Launcher3
    - The navbar, part of SystemUI

Depending on the value returned by com.android.wm.shell.Flags.enableTaskbarOnPhones(), one or the other will be used.

The callback for home button long press is thus in both Launcher3 and SystemUI code, to handle both cases.
