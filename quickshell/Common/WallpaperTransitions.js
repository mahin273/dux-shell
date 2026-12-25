.pragma library

var NAMES = ["none", "fade", "wipe", "disc", "stripes", "iris bloom", "pixelate", "portal", "tiles", "ripple"];
var WIPE_DIRECTIONS = ["random", "left", "right", "up", "down"];
var ORIGINS = ["random", "center", "topLeft", "topRight", "bottomLeft", "bottomRight"];
var EASINGS = ["inOutCubic", "linear", "outCubic", "outExpo", "inOutSine", "outBack"];

function pick(transition, included) {
    if (transition !== "random")
        return transition;
    if (!Array.isArray(included) || included.length === 0)
        return "none";
    return included[Math.floor(Math.random() * included.length)];
}

function wipeDirectionValue(name) {
    switch (name) {
    case "left":
        return 0;
    case "right":
        return 1;
    case "up":
        return 2;
    case "down":
        return 3;
    default:
        return Math.random() * 4;
    }
}

function originPoint(name) {
    switch (name) {
    case "center":
        return {
            centerX: 0.5,
            centerY: 0.5
        };
    case "topLeft":
        return {
            centerX: 0.0,
            centerY: 0.0
        };
    case "topRight":
        return {
            centerX: 1.0,
            centerY: 0.0
        };
    case "bottomLeft":
        return {
            centerX: 0.0,
            centerY: 1.0
        };
    case "bottomRight":
        return {
            centerX: 1.0,
            centerY: 1.0
        };
    default:
        return {
            centerX: Math.random(),
            centerY: Math.random()
        };
    }
}

function easingKey(name) {
    switch (name) {
    case "linear":
        return "Linear";
    case "outCubic":
        return "OutCubic";
    case "outExpo":
        return "OutExpo";
    case "inOutSine":
        return "InOutSine";
    case "outBack":
        return "OutBack";
    default:
        return "InOutCubic";
    }
}

function params(type, opts) {
    var options = opts || {};
    switch (type) {
    case "wipe":
        return {
            direction: wipeDirectionValue(options.wipeDirection)
        };
    case "disc":
    case "pixelate":
    case "portal":
        return originPoint(options.origin);
    case "stripes":
        return {
            stripeCount: Math.round(Math.random() * 20 + 4),
            angle: Math.random() * 360
        };
    case "tiles":
        return {
            seed: Math.random()
        };
    }
    return {};
}
