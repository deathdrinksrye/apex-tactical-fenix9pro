import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Math;

// Crisp, zero-anti-alias 8-bit pixel-art renderer for 454x454 AMOLED displays.
// Uses pure fillRectangle cells so edges stay razor-sharp without bitmap assets.
module PixelRenderer {

    // 5x7 font bitmaps encoded as 7 rows of 5-bit strings (1 = pixel on)
    const GLYPHS_5X7 as Dictionary<String, Array<String>> = {
        "0" => ["01110", "10001", "10011", "10101", "11001", "10001", "01110"],
        "1" => ["00100", "01100", "00100", "00100", "00100", "00100", "01110"],
        "2" => ["01110", "10001", "00001", "00110", "01000", "10000", "11111"],
        "3" => ["11110", "00001", "00001", "01110", "00001", "00001", "11110"],
        "4" => ["00010", "00110", "01010", "10010", "11111", "00010", "00010"],
        "5" => ["11111", "10000", "10000", "11110", "00001", "00001", "11110"],
        "6" => ["01110", "10000", "10000", "11110", "10001", "10001", "01110"],
        "7" => ["11111", "00001", "00010", "00100", "01000", "01000", "01000"],
        "8" => ["01110", "10001", "10001", "01110", "10001", "10001", "01110"],
        "9" => ["01110", "10001", "10001", "01111", "00001", "00001", "01110"],
        ":" => ["00000", "00100", "00100", "00000", "00100", "00100", "00000"],
        "-" => ["00000", "00000", "00000", "11111", "00000", "00000", "00000"],
        " " => ["00000", "00000", "00000", "00000", "00000", "00000", "00000"]
    };

    // 7x6 pixel heart icon
    const HEART_ICON as Array<String> = [
        "0110110",
        "1111111",
        "1111111",
        "0111110",
        "0011100",
        "0001000"
    ];

    // 5x7 pixel lightning bolt icon (Body Battery)
    const BOLT_ICON as Array<String> = [
        "00110",
        "01100",
        "11111",
        "00110",
        "01100",
        "11000",
        "10000"
    ];

    // 7x7 pixel star icon (Training Readiness / XP)
    const STAR_ICON as Array<String> = [
        "0001000",
        "0011100",
        "1111111",
        "0111110",
        "0110110",
        "1100011",
        "1000001"
    ];

    function drawPixelText(
        dc as Dc,
        text as String,
        cx as Number,
        cy as Number,
        cell as Number,
        gap as Number,
        color as Number,
        shadowColor as Number?
    ) as Void {
        var len = text.length();
        var charW = 5 * cell;
        var totalW = len * charW + (len - 1) * gap;
        var startX = cx - totalW / 2;
        var startY = cy - (7 * cell) / 2;

        // Optional crisp 1-cell drop shadow
        if (shadowColor != null) {
            dc.setColor(shadowColor, Graphics.COLOR_TRANSPARENT);
            drawGlyphString(dc, text, startX + cell, startY + cell, cell, gap, true);
        }

        dc.setColor(color, Graphics.COLOR_TRANSPARENT);
        drawGlyphString(dc, text, startX, startY, cell, gap, true);
    }

    // Hollow/sparse pixel text for burn-in-safe AOD (<10% pixel duty cycle)
    function drawHollowPixelText(
        dc as Dc,
        text as String,
        cx as Number,
        cy as Number,
        cell as Number,
        gap as Number,
        color as Number
    ) as Void {
        var len = text.length();
        var charW = 5 * cell;
        var totalW = len * charW + (len - 1) * gap;
        var startX = cx - totalW / 2;
        var startY = cy - (7 * cell) / 2;

        dc.setColor(color, Graphics.COLOR_TRANSPARENT);
        drawGlyphString(dc, text, startX, startY, cell, gap, false);
    }

    private function drawGlyphString(
        dc as Dc,
        text as String,
        startX as Number,
        startY as Number,
        cell as Number,
        gap as Number,
        solid as Boolean
    ) as Void {
        var chars = text.toCharArray();
        var x = startX;
        var drawSize = solid ? (cell > 1 ? cell - 1 : cell) : cell;
        for (var i = 0; i < chars.size(); i++) {
            var key = chars[i].toString();
            var rows = GLYPHS_5X7[key];
            if (rows != null) {
                for (var r = 0; r < rows.size(); r++) {
                    var rowChars = (rows[r] as String).toCharArray();
                    for (var c = 0; c < rowChars.size(); c++) {
                        if (rowChars[c] == '1') {
                            var px = x + c * cell;
                            var py = startY + r * cell;
                            if (solid) {
                                dc.fillRectangle(px, py, drawSize, drawSize);
                            } else {
                                dc.setPenWidth(1);
                                dc.drawRectangle(px + 1, py + 1, drawSize - 2, drawSize - 2);
                            }
                        }
                    }
                }
            }
            x += 5 * cell + gap;
        }
    }

    function drawSprite(
        dc as Dc,
        sprite as Array<String>,
        x as Number,
        y as Number,
        cell as Number,
        color as Number
    ) as Void {
        dc.setColor(color, Graphics.COLOR_TRANSPARENT);
        for (var r = 0; r < sprite.size(); r++) {
            var rowChars = (sprite[r] as String).toCharArray();
            for (var c = 0; c < rowChars.size(); c++) {
                if (rowChars[c] == '1') {
                    dc.fillRectangle(x + c * cell, y + r * cell, cell, cell);
                }
            }
        }
    }

    // Classic stepped-corner RPG/arcade dialog box border
    function drawPixelBox(
        dc as Dc,
        x as Number,
        y as Number,
        w as Number,
        h as Number,
        borderColor as Number,
        fillColor as Number?,
        step as Number
    ) as Void {
        if (fillColor != null) {
            dc.setColor(fillColor, Graphics.COLOR_TRANSPARENT);
            dc.fillRectangle(x + step, y, w - step * 2, h);
            dc.fillRectangle(x, y + step, w, h - step * 2);
        }
        dc.setColor(borderColor, Graphics.COLOR_TRANSPARENT);
        // Top & bottom horizontal bars
        dc.fillRectangle(x + step, y, w - step * 2, step);
        dc.fillRectangle(x + step, y + h - step, w - step * 2, step);
        // Left & right vertical bars
        dc.fillRectangle(x, y + step, step, h - step * 2);
        dc.fillRectangle(x + w - step, y + step, step, h - step * 2);
    }

    // Segmented pixel bar (HP / XP / Battery gauge)
    function drawSegmentedBar(
        dc as Dc,
        x as Number,
        y as Number,
        segments as Number,
        segW as Number,
        segH as Number,
        segGap as Number,
        frac as Float,
        fgColor as Number,
        bgColor as Number,
        borderColor as Number
    ) as Void {
        var totalW = segments * segW + (segments - 1) * segGap;
        // Outer pixel frame
        drawPixelBox(dc, x - 4, y - 4, totalW + 8, segH + 8, borderColor, null, 2);

        var filled = (segments * frac + 0.49).toNumber();
        if (filled < 0) {
            filled = 0;
        }
        if (filled > segments) {
            filled = segments;
        }
        for (var i = 0; i < segments; i++) {
            var sx = x + i * (segW + segGap);
            dc.setColor(i < filled ? fgColor : bgColor, Graphics.COLOR_TRANSPARENT);
            dc.fillRectangle(sx, y, segW, segH);
        }
    }

    // 9x8 pixel skull icon (DEATH DRINKS RYE emblem)
    const SKULL_ICON as Array<String> = [
        "001111100",
        "011111110",
        "111111111",
        "110010011",
        "110010011",
        "011101110",
        "001111100",
        "001010100"
    ];

    // 5x5 four-point sparkle star from the logo bottom
    const SPARKLE_ICON as Array<String> = [
        "00100",
        "00100",
        "11111",
        "00100",
        "00100"
    ];

    // Knobby MTB / gravel tire tread bezel around the round AMOLED perimeter
    function drawTireBezel(
        dc as Dc,
        cx as Number,
        cy as Number,
        innerR as Number,
        outerR as Number,
        treadColor as Number,
        rimColor as Number,
        activeSec as Number,
        activeColor as Number?
    ) as Void {
        dc.setPenWidth(2);
        dc.setColor(rimColor, Graphics.COLOR_TRANSPARENT);
        dc.drawCircle(cx, cy, innerR);

        var lugCount = 48;
        var activeIdx = (activeSec * lugCount) / 60;
        for (var i = 0; i < lugCount; i++) {
            var deg = i * (360.0 / lugCount) - 90.0;
            var rad = Math.toRadians(deg);
            var x1 = cx + Math.cos(rad) * (innerR + 2);
            var y1 = cy + Math.sin(rad) * (innerR + 2);
            var x2 = cx + Math.cos(rad) * outerR;
            var y2 = cy + Math.sin(rad) * outerR;

            if (activeColor != null && i == activeIdx) {
                dc.setColor(activeColor, Graphics.COLOR_TRANSPARENT);
                dc.setPenWidth(6);
            } else {
                dc.setColor(treadColor, Graphics.COLOR_TRANSPARENT);
                dc.setPenWidth(4);
            }
            dc.drawLine(x1.toNumber(), y1.toNumber(), x2.toNumber(), y2.toNumber());
        }
    }

    // Three-peak mountain range silhouette with jagged center ridge
    function drawMountains(dc as Dc, cx as Number, baseY as Number, scale as Float, color as Number, ridgeColor as Number) as Void {
        dc.setPenWidth(3);
        dc.setColor(color, Graphics.COLOR_TRANSPARENT);

        var lx0 = cx - (108 * scale).toNumber();
        var lx1 = cx - (54 * scale).toNumber();
        var ly1 = baseY - (34 * scale).toNumber();
        var lx2 = cx - (26 * scale).toNumber();
        dc.drawLine(lx0, baseY, lx1, ly1);
        dc.drawLine(lx1, ly1, lx2, baseY - (10 * scale).toNumber());

        var cx0 = cx - (46 * scale).toNumber();
        var cyPeak = baseY - (56 * scale).toNumber();
        var cx2 = cx + (46 * scale).toNumber();
        dc.drawLine(cx0, baseY, cx, cyPeak);
        dc.drawLine(cx, cyPeak, cx2, baseY);

        var rx0 = cx + (26 * scale).toNumber();
        var rx1 = cx + (54 * scale).toNumber();
        var ry1 = baseY - (34 * scale).toNumber();
        var rx2 = cx + (108 * scale).toNumber();
        dc.drawLine(rx0, baseY - (10 * scale).toNumber(), rx1, ry1);
        dc.drawLine(rx1, ry1, rx2, baseY);

        dc.setPenWidth(2);
        dc.setColor(ridgeColor, Graphics.COLOR_TRANSPARENT);
        dc.drawLine(cx, cyPeak + 4, cx - 5, baseY - (36 * scale).toNumber());
        dc.drawLine(cx - 5, baseY - (36 * scale).toNumber(), cx + 4, baseY - (24 * scale).toNumber());
        dc.drawLine(cx + 4, baseY - (24 * scale).toNumber(), cx - 2, baseY - (12 * scale).toNumber());
    }

    // Symmetrical pixel-art rye / wheat stalks curving along the lower perimeter
    function drawRyeStalks(dc as Dc, cx as Number, cy as Number, radius as Number, grainColor as Number, stemColor as Number) as Void {
        var sides = [-1, 1];
        for (var s = 0; s < sides.size(); s++) {
            var dir = sides[s] as Number;
            for (var i = 0; i < 5; i++) {
                var deg = (dir == -1) ? (126 + i * 9) : (54 - i * 9);
                var rad = Math.toRadians(deg);
                var gx = (cx + Math.cos(rad) * radius).toNumber();
                var gy = (cy + Math.sin(rad) * radius).toNumber();

                dc.setColor(stemColor, Graphics.COLOR_TRANSPARENT);
                dc.fillRectangle(gx - 1, gy - 1, 3, 3);

                dc.setColor(grainColor, Graphics.COLOR_TRANSPARENT);
                var ox = (Math.cos(rad) * 7).toNumber();
                var oy = (Math.sin(rad) * 7).toNumber();
                dc.fillRectangle(gx - ox - 3, gy - oy - 2, 6, 4);
                dc.fillRectangle(gx + ox - 3, gy + oy - 2, 6, 4);
            }
        }
    }
}
