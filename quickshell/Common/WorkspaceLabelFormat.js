.pragma library

var STYLES = ["arabic", "roman", "kanji", "bengali", "greek", "custom"];

var KANJI = ["〇", "一", "二", "三", "四", "五", "六", "七", "八", "九", "十"];
var BENGALI_DIGITS = ["০", "১", "২", "৩", "৪", "৫", "৬", "৭", "৮", "৯"];
var GREEK = ["α", "β", "γ", "δ", "ε", "ζ", "η", "θ", "ι", "κ", "λ", "μ"];
var ROMAN_PAIRS = [
    [1000, "M"],
    [900, "CM"],
    [500, "D"],
    [400, "CD"],
    [100, "C"],
    [90, "XC"],
    [50, "L"],
    [40, "XL"],
    [10, "X"],
    [9, "IX"],
    [5, "V"],
    [4, "IV"],
    [1, "I"]
];

function toRoman(n) {
    if (!Number.isInteger(n) || n <= 0 || n > 3999)
        return String(n);
    var out = "";
    var rem = n;
    for (var i = 0; i < ROMAN_PAIRS.length; i++) {
        while (rem >= ROMAN_PAIRS[i][0]) {
            out += ROMAN_PAIRS[i][1];
            rem -= ROMAN_PAIRS[i][0];
        }
    }
    return out;
}

function toKanji(n) {
    if (!Number.isInteger(n) || n < 0)
        return String(n);
    if (n <= 10)
        return KANJI[n];
    if (n < 20)
        return "十" + KANJI[n - 10];
    if (n < 100) {
        var tens = Math.floor(n / 10);
        var ones = n % 10;
        return KANJI[tens] + "十" + (ones > 0 ? KANJI[ones] : "");
    }
    return String(n);
}

function toBengali(n) {
    return String(n).replace(/[0-9]/g, function (d) {
        return BENGALI_DIGITS[Number(d)];
    });
}

function parseSymbols(raw) {
    if (typeof raw !== "string")
        return [];
    var trimmed = raw.trim();
    if (!trimmed)
        return [];
    var parts = trimmed.indexOf(",") >= 0 ? trimmed.split(",") : trimmed.split(/\s+/);
    var out = [];
    for (var i = 0; i < parts.length; i++) {
        var s = parts[i].trim();
        if (s)
            out.push(s);
    }
    return out;
}

function formatIndex(value, style, customSymbols) {
    if (value === null || value === undefined || value === "")
        return "";
    if (!style || style === "arabic")
        return value;

    var num = typeof value === "number" ? value : (/^-?\d+$/.test(String(value).trim()) ? Number(value) : NaN);
    if (!Number.isInteger(num))
        return value;

    switch (style) {
    case "roman":
        return toRoman(num);
    case "kanji":
        return toKanji(num);
    case "bengali":
        return toBengali(num);
    case "greek":
        return num >= 1 && num <= GREEK.length ? GREEK[num - 1] : String(num);
    case "custom":
        var list = Array.isArray(customSymbols) ? customSymbols : parseSymbols(customSymbols);
        if (num >= 1 && num <= list.length)
            return list[num - 1];
        return String(num);
    default:
        return value;
    }
}
