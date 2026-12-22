import Toybox.Graphics;
import Toybox.Lang;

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
}
