// Parts of the sway mode label (docs/SPEC.md section 3). Pure JS with no QML
// imports and no `.pragma`/`.import` lines, so that node can load it:
// tests/modename.test.mjs evaluates this file and reads its top-level names.
// bar/Mode.qml imports it with `import "../services/ModeName.js" as ModeName`.
//
// A mode name may hold color chips: `@base08:r` draws "r" on a base08 chip.
// The slot is a palette name, so the chip follows theme changes; the text
// runs to the next whitespace. Everything else is plain text. Example, from
// ~/.config/sway/config.d/60-bindings-titlebar-color.conf:
//   "titlebar: @base08:r @base09:o @base0B:g x reset"

var CHIP = /@(base0[0-9A-F]):(\S+)/g;

// [{ text, slot }]: slot is "" for plain text, a palette name for a chip.
// Adjacent chips keep the space between them as a plain part, so the label
// keeps the spacing of the name. Empty parts are dropped.
function parts(name) {
    var out = [];
    var last = 0;
    var m;
    CHIP.lastIndex = 0;
    while ((m = CHIP.exec(name)) !== null) {
        if (m.index > last)
            out.push({ text: name.slice(last, m.index), slot: "" });
        out.push({ text: m[2], slot: m[1] });
        last = m.index + m[0].length;
    }
    if (last < name.length)
        out.push({ text: name.slice(last), slot: "" });
    return out;
}

// True when the name holds at least one chip.
function hasChips(name) {
    CHIP.lastIndex = 0;
    return CHIP.test(name);
}
