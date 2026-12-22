import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Math;

// Smooth, anti-aliased renderer focused on the DEATH DRINKS RYE emblem
// for 454x454 round AMOLED Garmin fenix 9 Pro displays.
module LogoRenderer {

    // Knobby MTB / gravel tire bezel with double inner rim and optional radial wheel spokes
    function drawTireWheel(
        dc as Dc,
        cx as Number,
        cy as Number,
        innerR as Number,
        outerR as Number,
        rimColor as Number,
        treadColor as Number,
        spokeColor as Number,
        activeSec as Number,
        accentColor as Number?,
        showSpokes as Boolean
    ) as Void {
        // Subtle radial bicycle spokes behind the dial
        if (showSpokes) {
            dc.setPenWidth(1);
            dc.setColor(spokeColor, Graphics.COLOR_TRANSPARENT);
            var spokeCount = 16;
            for (var i = 0; i < spokeCount; i++) {
                var sDeg = i * (360.0 / spokeCount) + 11.25;
                var sRad = Math.toRadians(sDeg);
                var sx1 = cx + Math.cos(sRad) * 62;
                var sy1 = cy + Math.sin(sRad) * 62;
                var sx2 = cx + Math.cos(sRad) * (innerR - 8);
                var sy2 = cy + Math.sin(sRad) * (innerR - 8);
                dc.drawLine(sx1.toNumber(), sy1.toNumber(), sx2.toNumber(), sy2.toNumber());
            }
        }

        // Outer tire rubber ring & double inner rim
        dc.setPenWidth(7);
        dc.setColor(treadColor, Graphics.COLOR_TRANSPARENT);
        dc.drawCircle(cx, cy, outerR - 8);

        dc.setPenWidth(2);
        dc.setColor(rimColor, Graphics.COLOR_TRANSPARENT);
        dc.drawCircle(cx, cy, innerR);

        dc.setPenWidth(1);
        dc.setColor(spokeColor, Graphics.COLOR_TRANSPARENT);
        dc.drawCircle(cx, cy, innerR - 7);

        // 48 smooth knobby tread lugs around the outer circumference
        var lugCount = 48;
        var activeIdx = (activeSec * lugCount) / 60;
        for (var i = 0; i < lugCount; i++) {
            var deg = i * (360.0 / lugCount) - 90.0;
            var rad = Math.toRadians(deg);
            var x1 = cx + Math.cos(rad) * (outerR - 6);
            var y1 = cy + Math.sin(rad) * (outerR - 6);
            var x2 = cx + Math.cos(rad) * outerR;
            var y2 = cy + Math.sin(rad) * outerR;

            if (accentColor != null && i == activeIdx) {
                dc.setColor(accentColor, Graphics.COLOR_TRANSPARENT);
                dc.setPenWidth(5);
            } else {
                dc.setColor(treadColor, Graphics.COLOR_TRANSPARENT);
                dc.setPenWidth(4);
            }
            dc.drawLine(x1.toNumber(), y1.toNumber(), x2.toNumber(), y2.toNumber());
        }
    }

    // Arched "DEATH DRINKS RYE" wordmark along the top inner curve
    function drawArchedWordmark(
        dc as Dc,
        cx as Number,
        cy as Number,
        radius as Number,
        text as String,
        color as Number
    ) as Void {
        var chars = text.toCharArray();
        var count = chars.size();
        var totalArcDeg = 104.0;
        var stepDeg = totalArcDeg / (count - 1);
        var startDeg = -90.0 - totalArcDeg / 2.0;

        dc.setColor(color, Graphics.COLOR_TRANSPARENT);
        for (var i = 0; i < count; i++) {
            var ch = chars[i].toString();
            if (!ch.equals(" ")) {
                var deg = startDeg + i * stepDeg;
                var rad = Math.toRadians(deg);
                var tx = (cx + Math.cos(rad) * radius).toNumber();
                var ty = (cy + Math.sin(rad) * radius).toNumber();
                dc.drawText(tx, ty, Graphics.FONT_XTINY, ch, Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
            }
        }
    }

    // Clean three-peak mountain silhouette with the signature jagged center ridge
    function drawMountains(
        dc as Dc,
        cx as Number,
        baseY as Number,
        scale as Float,
        lineColor as Number,
        ridgeColor as Number
    ) as Void {
        dc.setPenWidth(3);
        dc.setColor(lineColor, Graphics.COLOR_TRANSPARENT);

        // Left peak
        var lx0 = cx - (96 * scale).toNumber();
        var lx1 = cx - (50 * scale).toNumber();
        var ly1 = baseY - (34 * scale).toNumber();
        var lx2 = cx - (24 * scale).toNumber();
        dc.drawLine(lx0, baseY, lx1, ly1);
        dc.drawLine(lx1, ly1, lx2, baseY - (10 * scale).toNumber());

        // Center dominant peak
        var cx0 = cx - (42 * scale).toNumber();
        var cyPeak = baseY - (56 * scale).toNumber();
        var cx2 = cx + (42 * scale).toNumber();
        dc.drawLine(cx0, baseY, cx, cyPeak);
        dc.drawLine(cx, cyPeak, cx2, baseY);

        // Right peak
        var rx0 = cx + (24 * scale).toNumber();
        var rx1 = cx + (50 * scale).toNumber();
        var ry1 = baseY - (34 * scale).toNumber();
        var rx2 = cx + (96 * scale).toNumber();
        dc.drawLine(rx0, baseY - (10 * scale).toNumber(), rx1, ry1);
        dc.drawLine(rx1, ry1, rx2, baseY);

        // Jagged ridge crack down the center peak
        dc.setPenWidth(2);
        dc.setColor(ridgeColor, Graphics.COLOR_TRANSPARENT);
        dc.drawLine(cx, cyPeak + 4, cx - 5, baseY - (36 * scale).toNumber());
        dc.drawLine(cx - 5, baseY - (36 * scale).toNumber(), cx + 5, baseY - (23 * scale).toNumber());
        dc.drawLine(cx + 5, baseY - (23 * scale).toNumber(), cx - 2, baseY - (10 * scale).toNumber());
    }

    // Smooth stylized vector skull emblem matching the DEATH DRINKS RYE logo
    function drawSkull(
        dc as Dc,
        cx as Number,
        cy as Number,
        scale as Float,
        strokeColor as Number,
        fillColor as Number?
    ) as Void {
        var r = (24 * scale).toNumber();
        // Cranium
        if (fillColor != null) {
            dc.setColor(fillColor, Graphics.COLOR_TRANSPARENT);
            dc.fillCircle(cx, cy - (4 * scale).toNumber(), r);
            dc.fillRoundedRectangle(
                cx - (14 * scale).toNumber(),
                cy + (6 * scale).toNumber(),
                (28 * scale).toNumber(),
                (20 * scale).toNumber(),
                (5 * scale).toNumber()
            );
        }

        dc.setPenWidth(2);
        dc.setColor(strokeColor, Graphics.COLOR_TRANSPARENT);
        dc.drawArc(cx, cy - (4 * scale).toNumber(), r, Graphics.ARC_COUNTER_CLOCKWISE, -24, 204);
        // Jaw outline
        var jw = (13 * scale).toNumber();
        var jyTop = cy + (10 * scale).toNumber();
        var jyBot = cy + (26 * scale).toNumber();
        dc.drawLine(cx - (18 * scale).toNumber(), cy + (6 * scale).toNumber(), cx - jw, jyTop);
        dc.drawLine(cx - jw, jyTop, cx - jw, jyBot - 3);
        dc.drawLine(cx - jw + 2, jyBot, cx + jw - 2, jyBot);
        dc.drawLine(cx + jw, jyBot - 3, cx + jw, jyTop);
        dc.drawLine(cx + jw, jyTop, cx + (18 * scale).toNumber(), cy + (6 * scale).toNumber());

        // Hollow eye sockets (always cut out to black for high contrast)
        dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_TRANSPARENT);
        var ex = (10 * scale).toNumber();
        var ey = cy - (2 * scale).toNumber();
        var er = (6 * scale).toNumber();
        dc.fillCircle(cx - ex, ey, er);
        dc.fillCircle(cx + ex, ey, er);

        // Inverted-triangle nose cavity
        var nosePts = [
            [cx, cy + (4 * scale).toNumber()],
            [cx - (4 * scale).toNumber(), cy + (12 * scale).toNumber()],
            [cx + (4 * scale).toNumber(), cy + (12 * scale).toNumber()]
        ];
        dc.fillPolygon(nosePts);

        // Teeth divider ticks
        dc.setPenWidth(2);
        dc.drawLine(cx - (5 * scale).toNumber(), jyBot - (7 * scale).toNumber(), cx - (5 * scale).toNumber(), jyBot);
        dc.drawLine(cx, jyBot - (7 * scale).toNumber(), cx, jyBot);
        dc.drawLine(cx + (5 * scale).toNumber(), jyBot - (7 * scale).toNumber(), cx + (5 * scale).toNumber(), jyBot);
    }

    // Symmetrical curved rye / wheat stalks wrapping the lower-left and lower-right edges
    function drawRyeStalks(
        dc as Dc,
        cx as Number,
        cy as Number,
        radius as Number,
        grainColor as Number,
        stemColor as Number
    ) as Void {
        var sides = [-1, 1];
        for (var s = 0; s < sides.size(); s++) {
            var dir = sides[s] as Number;
            // Curved stem arc
            dc.setPenWidth(2);
            dc.setColor(stemColor, Graphics.COLOR_TRANSPARENT);
            if (dir == -1) {
                dc.drawArc(cx, cy, radius, Graphics.ARC_CLOCKWISE, 178, 128);
            } else {
                dc.drawArc(cx, cy, radius, Graphics.ARC_COUNTER_CLOCKWISE, 2, 52);
            }

            // Paired angled wheat/rye grain ovals along the arc
            for (var i = 0; i < 6; i++) {
                var deg = (dir == -1) ? (131 + i * 8) : (49 - i * 8);
                var rad = Math.toRadians(deg);
                var bx = cx + Math.cos(rad) * radius;
                var by = cy + Math.sin(rad) * radius;

                var ox = Math.cos(rad) * 7.5;
                var oy = Math.sin(rad) * 7.5;
                dc.setColor(grainColor, Graphics.COLOR_TRANSPARENT);
                dc.fillCircle((bx - ox).toNumber(), (by - oy).toNumber(), 4);
                dc.fillCircle((bx + ox).toNumber(), (by + oy).toNumber(), 4);
                dc.setColor(stemColor, Graphics.COLOR_TRANSPARENT);
                dc.drawCircle((bx - ox).toNumber(), (by - oy).toNumber(), 4);
                dc.drawCircle((bx + ox).toNumber(), (by + oy).toNumber(), 4);
            }
        }
    }

    // Crisp 4-point diamond sparkle star from the logo base
    function drawSparkle(dc as Dc, cx as Number, cy as Number, r as Number, color as Number) as Void {
        var inner = (r * 0.28).toNumber();
        if (inner < 1) {
            inner = 1;
        }
        var pts = [
            [cx, cy - r],
            [cx + inner, cy - inner],
            [cx + r, cy],
            [cx + inner, cy + inner],
            [cx, cy + r],
            [cx - inner, cy + inner],
            [cx - r, cy],
            [cx - inner, cy - inner]
        ];
        dc.setColor(color, Graphics.COLOR_TRANSPARENT);
        dc.fillPolygon(pts);
    }
}
