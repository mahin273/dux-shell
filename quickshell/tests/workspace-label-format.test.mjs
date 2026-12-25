import assert from "node:assert/strict";
import test from "node:test";
import { loadScript } from "./qml-script.mjs";

const fmt = loadScript(new URL("../Common/WorkspaceLabelFormat.js", import.meta.url));

test("formats numeric indices across numeral styles", () => {
    assert.equal(fmt.formatIndex(1, "arabic"), 1);
    assert.equal(fmt.formatIndex(4, "roman"), "IV");
    assert.equal(fmt.formatIndex("14", "roman"), "XIV");
    assert.equal(fmt.formatIndex(3, "kanji"), "三");
    assert.equal(fmt.formatIndex(12, "kanji"), "十二");
    assert.equal(fmt.formatIndex(25, "kanji"), "二十五");
    assert.equal(fmt.formatIndex(10, "bengali"), "১০");
    assert.equal(fmt.formatIndex(3, "greek"), "γ");
    assert.equal(fmt.formatIndex(13, "greek"), "13");
});

test("supports comma and space separated custom symbols with fallback", () => {
    assert.deepEqual(Array.from(fmt.parseSymbols("一, 二,  三 ")), ["一", "二", "三"]);
    assert.deepEqual(Array.from(fmt.parseSymbols("α β  γ")), ["α", "β", "γ"]);
    assert.equal(fmt.formatIndex(2, "custom", "web, code, term"), "code");
    assert.equal(fmt.formatIndex(5, "custom", "web, code, term"), "5");
});

test("leaves empty and non-numeric values unchanged", () => {
    assert.equal(fmt.formatIndex("", "roman"), "");
    assert.equal(fmt.formatIndex(null, "kanji"), "");
    assert.equal(fmt.formatIndex("main", "roman"), "main");
});
