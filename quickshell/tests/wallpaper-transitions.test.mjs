import assert from "node:assert/strict";
import test from "node:test";
import { loadScript } from "./qml-script.mjs";

const transitions = loadScript(new URL("../Common/WallpaperTransitions.js", import.meta.url));

test("maps wipe directions and origins deterministically", () => {
    assert.equal(transitions.params("wipe", { wipeDirection: "left" }).direction, 0);
    assert.equal(transitions.params("wipe", { wipeDirection: "right" }).direction, 1);
    assert.equal(transitions.params("wipe", { wipeDirection: "up" }).direction, 2);
    assert.equal(transitions.params("wipe", { wipeDirection: "down" }).direction, 3);

    const center = transitions.params("disc", { origin: "center" });
    assert.equal(center.centerX, 0.5);
    assert.equal(center.centerY, 0.5);

    const topRight = transitions.params("portal", { origin: "topRight" });
    assert.equal(topRight.centerX, 1);
    assert.equal(topRight.centerY, 0);

    const bottomLeft = transitions.params("pixelate", { origin: "bottomLeft" });
    assert.equal(bottomLeft.centerX, 0);
    assert.equal(bottomLeft.centerY, 1);
});

test("falls back cleanly for random/unknown directions, origins, and easings", () => {
    const wipe = transitions.params("wipe");
    assert.ok(wipe.direction >= 0 && wipe.direction < 4);

    assert.equal(transitions.easingKey("outExpo"), "OutExpo");
    assert.equal(transitions.easingKey("outBack"), "OutBack");
    assert.equal(transitions.easingKey("unknown"), "InOutCubic");
    assert.equal(transitions.pick("random", []), "none");
    assert.equal(transitions.pick("fade", ["wipe"]), "fade");
});
