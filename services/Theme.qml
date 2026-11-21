pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

// Palettes, fonts, the color set and the theme mode. Views take every
// color from here. A mode or color set change only swaps the bound colors:
// it never reloads the shell, which would unmap the bar (docs/SPEC.md
// section 10).
Singleton {
    id: root

    // "dark" or "light". Startup: `darkman get`, else the mode stored in
    // state.json, else dark.
    property string mode: StateFile.get("themeMode", "dark")

    readonly property string fontFamily: "IosevkaTerm Nerd Font"
    readonly property int fontSize: 15
    // waybar (Pango) rounds the font's 7.5 px advance to 8 px, Qt keeps
    // 7.5. Every text adds this spacing to match the reference widths.
    readonly property real letterSpacing: 0.5
    readonly property int barHeight: 24
    // The rich card above the note span (SPEC section 4, decision D1).
    readonly property int cardHeight: 72
    // A critical's app name and body: Theme.onCritical at these opacities
    // over base08, under the summary at full opacity (Q15, M7): 6.5, 6.8
    // and 7.0:1 dark, 6.6, 7.3 and 8.0:1 light.
    readonly property real criticalAppOpacity: 0.9
    readonly property real criticalBodyOpacity: 0.95

    // The color set: the palettes in themes/<set>-dark.css and
    // themes/<set>-light.css. Startup: the set named in
    // $XDG_STATE_HOME/theme-set (written by the desktop's theme switcher),
    // else modus. setColorSet() switches, and applies only a set whose two
    // files parse completely.
    property string colorSet: "modus"
    // Starts as a binding on the modus files. setColorSet() assigns the
    // parsed palettes of the new set, which ends the binding: a set never
    // passes through half-loaded files.
    property var palettes: ({
            dark: parse(darkFile.text()),
            light: parse(lightFile.text())
        })
    readonly property var palette: palettes[mode] ?? palettes.dark
    // A mode change crossfades every color (Motion.themeFade, Q26). Not at
    // startup: the answer of `darkman get` after the stored mode swaps at
    // once, so a login never shows a fade.
    property bool started: false

    property color base00: palette.base00
    Behavior on base00 { enabled: root.started; ColorAnimation { duration: Motion.themeFade; easing.type: Motion.themeFadeEasing } }
    property color base01: palette.base01
    Behavior on base01 { enabled: root.started; ColorAnimation { duration: Motion.themeFade; easing.type: Motion.themeFadeEasing } }
    property color base02: palette.base02
    Behavior on base02 { enabled: root.started; ColorAnimation { duration: Motion.themeFade; easing.type: Motion.themeFadeEasing } }
    property color base03: palette.base03
    Behavior on base03 { enabled: root.started; ColorAnimation { duration: Motion.themeFade; easing.type: Motion.themeFadeEasing } }
    property color base04: palette.base04
    Behavior on base04 { enabled: root.started; ColorAnimation { duration: Motion.themeFade; easing.type: Motion.themeFadeEasing } }
    property color base05: palette.base05
    Behavior on base05 { enabled: root.started; ColorAnimation { duration: Motion.themeFade; easing.type: Motion.themeFadeEasing } }
    property color base06: palette.base06
    Behavior on base06 { enabled: root.started; ColorAnimation { duration: Motion.themeFade; easing.type: Motion.themeFadeEasing } }
    property color base07: palette.base07
    Behavior on base07 { enabled: root.started; ColorAnimation { duration: Motion.themeFade; easing.type: Motion.themeFadeEasing } }
    property color base08: palette.base08
    Behavior on base08 { enabled: root.started; ColorAnimation { duration: Motion.themeFade; easing.type: Motion.themeFadeEasing } }
    property color base09: palette.base09
    Behavior on base09 { enabled: root.started; ColorAnimation { duration: Motion.themeFade; easing.type: Motion.themeFadeEasing } }
    property color base0A: palette.base0A
    Behavior on base0A { enabled: root.started; ColorAnimation { duration: Motion.themeFade; easing.type: Motion.themeFadeEasing } }
    property color base0B: palette.base0B
    Behavior on base0B { enabled: root.started; ColorAnimation { duration: Motion.themeFade; easing.type: Motion.themeFadeEasing } }
    property color base0C: palette.base0C
    Behavior on base0C { enabled: root.started; ColorAnimation { duration: Motion.themeFade; easing.type: Motion.themeFadeEasing } }
    property color base0D: palette.base0D
    Behavior on base0D { enabled: root.started; ColorAnimation { duration: Motion.themeFade; easing.type: Motion.themeFadeEasing } }
    property color base0E: palette.base0E
    Behavior on base0E { enabled: root.started; ColorAnimation { duration: Motion.themeFade; easing.type: Motion.themeFadeEasing } }
    property color base0F: palette.base0F
    Behavior on base0F { enabled: root.started; ColorAnimation { duration: Motion.themeFade; easing.type: Motion.themeFadeEasing } }

    // Text over an OSD fill (Q10), from the palette file's `onFill` line:
    // base00 in both Modus modes, whose accents are built as text on
    // bg-main; base00 dark and base07 light under base16, where base00 has
    // 1.4:1 on the light brightness fill. Contrast figures in themes/. Its
    // own property, so that it fades with the others instead of jumping when
    // the mode or the color set changes.
    property color onFill: palette.onFill
    Behavior on onFill { enabled: root.started; ColorAnimation { duration: Motion.themeFade; easing.type: Motion.themeFadeEasing } }

    // Text and lines on a critical's base08 and on an urgent workspace (M7),
    // from the palette file's `onCritical` line: base00 in both Modus modes
    // (base07 gives 3.0:1 on the dark-mode red), base07 dark and base00
    // light under base16 (#f8f8f8 in both).
    property color onCritical: palette.onCritical
    Behavior on onCritical { enabled: root.started; ColorAnimation { duration: Motion.themeFade; easing.type: Motion.themeFadeEasing } }

    // Reads a palette file: the 16 `@define-color baseXX #rrggbb;` lines,
    // then `@define-color onFill @baseXX;` and `onCritical`, which name one
    // of those slots.
    function parse(css: string): var {
        const out = {};
        const hex = /@define-color\s+(base0[0-9A-F])\s+(#[0-9a-fA-F]{6})\s*;/g;
        const ref = /@define-color\s+(onFill|onCritical)\s+@(base0[0-9A-F])\s*;/g;
        let m;
        while ((m = hex.exec(css)) !== null)
            out[m[1]] = m[2];
        while ((m = ref.exec(css)) !== null)
            out[m[1]] = out[m[2]];
        return out;
    }

    function complete(p: var): bool {
        for (const k of "0123456789ABCDEF")
            if (!p["base0" + k])
                return false;
        return !!p.onFill && !!p.onCritical;
    }

    // A file's text through a fresh `reader` (see below), "" when missing.
    function readFile(path: string): string {
        const view = reader.createObject(root, {
            path: path
        });
        const text = view.text();
        view.destroy();
        return text;
    }

    // Both palettes of a color set, or null when a file is missing or
    // incomplete. Read apart from darkFile and lightFile, so a rejected set
    // never touches what the views draw.
    function readSet(name: string): var {
        if (!/^[a-z0-9][a-z0-9_-]*$/.test(name)) {
            console.warn("theme: invalid color set name", JSON.stringify(name));
            return null;
        }
        const next = {
            dark: parse(readFile(Quickshell.shellPath("themes/" + name + "-dark.css"))),
            light: parse(readFile(Quickshell.shellPath("themes/" + name + "-light.css")))
        };
        for (const m of ["dark", "light"]) {
            if (!complete(next[m])) {
                console.warn("theme: color set", name, "skipped: themes/" + name + "-" + m + ".css is missing or incomplete");
                return null;
            }
        }
        return next;
    }

    // Switches to a color set and returns true, or keeps the current one and
    // returns false. Applying the current set again re-reads its files.
    function setColorSet(name: string): bool {
        const next = readSet(name);
        if (next === null)
            return false;
        palettes = next;
        if (colorSet !== name)
            colorSet = name;
        return true;
    }

    function setMode(next: string): bool {
        if (next !== "dark" && next !== "light") {
            console.warn("theme: unknown mode", next);
            return false;
        }
        if (mode !== next)
            mode = next;
        if (StateFile.get("themeMode", "") !== next)
            StateFile.set("themeMode", next);
        return true;
    }

    FileView {
        id: darkFile
        path: Quickshell.shellPath("themes/modus-dark.css")
        blockLoading: true
    }

    FileView {
        id: lightFile
        path: Quickshell.shellPath("themes/modus-light.css")
        blockLoading: true
    }

    // A fresh FileView per read: after a path change, a FileView that has
    // already loaded returns the previous file's text from text(), so a
    // reused probe accepted a missing set (seen in nested, color-sets).
    Component {
        id: reader
        FileView {
            blockLoading: true
            printErrors: false
        }
    }

    // The desktop's color set: one word, written by the theme switcher
    // (~/Documents/scripts/theme-set.sh). Read once, at startup; changes
    // arrive through `theme setColorSet`. Under the test harness,
    // XDG_STATE_HOME is .test/state.
    FileView {
        id: setFile
        path: (Quickshell.env("XDG_STATE_HOME") || Quickshell.env("HOME") + "/.local/state") + "/theme-set"
        preload: false
        blockLoading: true
        printErrors: false
    }

    // Before `started`: a set from the file swaps at once, like the answer
    // of `darkman get`.
    Component.onCompleted: {
        const name = setFile.text().trim();
        if (name !== "" && name !== colorSet && !setColorSet(name))
            console.info("theme: keeping color set", colorSet);
    }

    Process {
        running: true
        command: ["darkman", "get"]
        stdout: StdioCollector {
            id: darkman
        }
        onExited: code => {
            const answer = darkman.text.trim();
            if (code === 0 && (answer === "dark" || answer === "light"))
                root.setMode(answer);
            else
                console.info("theme: darkman get failed (exit " + code + "), keeping", root.mode);
            root.started = true;
        }
    }

    IpcHandler {
        target: "theme"

        function set(mode: string): void {
            root.setMode(mode);
        }

        function mode(): string {
            return root.mode;
        }

        // A set name, for themes/<name>-dark.css and themes/<name>-light.css.
        // false, and nothing changes, when a file is missing or incomplete.
        function setColorSet(name: string): bool {
            return root.setColorSet(name);
        }

        function colorSet(): string {
            return root.colorSet;
        }
    }
}
