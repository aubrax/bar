// Unit tests for services/ModeName.js (make test), the parts of the mode label.
// ModeName.js is a plain script shared with QML, not a module: it is evaluated
// here and its top-level names are read from the context.
import assert from "node:assert/strict";
import { readFileSync } from "node:fs";
import { describe, test } from "node:test";
import vm from "node:vm";

const source = readFileSync(new URL("../services/ModeName.js", import.meta.url), "utf8");
const M = vm.createContext({});
vm.runInContext(source, M, { filename: "services/ModeName.js" });

// The context's arrays and objects come from another realm: compare as JSON.
const parts = (name) => JSON.parse(JSON.stringify(M.parts(name)));

test("ModeName.js is pure JS: no QML pragma or import lines", () => {
    assert.doesNotMatch(source, /^\s*\.(pragma|import)\b/m);
});

describe("parts(): chips of SPEC section 3", () => {
    test("a plain name is one plain part", () => {
        assert.deepEqual(parts("resize"), [{ text: "resize", slot: "" }]);
        assert.equal(M.hasChips("resize"), false);
    });

    test("the present: cheat sheet stays plain", () => {
        const name = "present: (p)roject (m)irror (x)stop";
        assert.deepEqual(parts(name), [{ text: name, slot: "" }]);
    });

    test("chips between plain text keep the spaces", () => {
        assert.deepEqual(parts("titlebar: @base08:r @base0B:g x reset"), [
            { text: "titlebar: ", slot: "" },
            { text: "r", slot: "base08" },
            { text: " ", slot: "" },
            { text: "g", slot: "base0B" },
            { text: " x reset", slot: "" },
        ]);
        assert.equal(M.hasChips("titlebar: @base08:r"), true);
    });

    test("a chip at either end, chip text up to whitespace", () => {
        assert.deepEqual(parts("@base0D:blue"), [{ text: "blue", slot: "base0D" }]);
        assert.deepEqual(parts("x @base0E:m(agenta)"), [
            { text: "x ", slot: "" },
            { text: "m(agenta)", slot: "base0E" },
        ]);
    });

    test("only base00..base0F slots make chips", () => {
        for (const name of ["@base10:r", "@base0a:r", "@red:r", "@base08:", "mail@base08 r"])
            assert.deepEqual(parts(name), [{ text: name, slot: "" }], name);
    });

    test("repeated calls do not keep regex state", () => {
        assert.equal(M.hasChips("@base08:r"), true);
        assert.equal(M.hasChips("@base08:r"), true);
        assert.equal(parts("@base08:r @base09:o").length, 3);
    });
});
