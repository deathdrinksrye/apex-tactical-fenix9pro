import Toybox.Application.Properties;
import Toybox.Graphics;
import Toybox.Lang;

module Settings {

    // Theme palette struct returned as Dictionary (Tactical Modern mode)
    function getThemeColors() as Dictionary<Symbol, Number> {
        var themeId = getNumber("AccentTheme", 0);
        if (themeId == 1) {
            return { :accent => 0x22D3EE, :accentDim => 0x0E7490, :secondary => 0x38BDF8 };
        } else if (themeId == 2) {
            return { :accent => 0xA3E635, :accentDim => 0x4D7C0F, :secondary => 0x22D3EE };
        } else if (themeId == 3) {
            return { :accent => 0xEF4444, :accentDim => 0x7F1D1D, :secondary => 0xF97316 };
        } else if (themeId == 4) {
            return { :accent => 0xE2E8F0, :accentDim => 0x475569, :secondary => 0x94A3B8 };
        }
        return { :accent => 0xFF8C1A, :accentDim => 0x7C3F08, :secondary => 0x22D3EE };
    }

    // Classic 8-bit video game palettes (Arcade, Game Boy, NES Dungeon, CRT Amber)
    function getRetroPalette() as Dictionary<Symbol, Number> {
        var id = getNumber("RetroPalette", 0);
        if (id == 1) {
            // Game Boy Green
            return {
                :primary => 0x9BBC0F,
                :shadow => 0x306230,
                :accent => 0x8BAC0F,
                :heart => 0x9BBC0F,
                :energy => 0x8BAC0F,
                :star => 0xCADC9F,
                :border => 0x306230,
                :track => 0x0F380F,
                :muted => 0x8BAC0F,
                :hp => 0x9BBC0F
            };
        } else if (id == 2) {
            // NES Dungeon
            return {
                :primary => 0xFCFCFC,
                :shadow => 0x3C44AA,
                :accent => 0xF8B800,
                :heart => 0xE40058,
                :energy => 0x00E8D8,
                :star => 0xF8B800,
                :border => 0x5C94FC,
                :track => 0x1D2B53,
                :muted => 0xA4A4D4,
                :hp => 0x00A800
            };
        } else if (id == 3) {
            // CRT Amber
            return {
                :primary => 0xFFB000,
                :shadow => 0x5C3800,
                :accent => 0xFFD966,
                :heart => 0xFF6B00,
                :energy => 0xFFB000,
                :star => 0xFFE599,
                :border => 0x996600,
                :track => 0x2B1A00,
                :muted => 0xB37B00,
                :hp => 0xFFB000
            };
        }
        // Default: Arcade Neon
        return {
            :primary => 0xF8FAFC,
            :shadow => 0x7C3AED,
            :accent => 0xFACC15,
            :heart => 0xF43F5E,
            :energy => 0x22D3EE,
            :star => 0xFACC15,
            :border => 0x38BDF8,
            :track => 0x1E293B,
            :muted => 0x94A3B8,
            :hp => 0x4ADE80
        };
    }

    function getNumber(key as String, fallback as Number) as Number {
        try {
            var val = Properties.getValue(key);
            if (val instanceof Number) {
                return val;
            }
        } catch (ex) {
        }
        return fallback;
    }

    function getBoolean(key as String, fallback as Boolean) as Boolean {
        try {
            var val = Properties.getValue(key);
            if (val instanceof Boolean) {
                return val;
            }
        } catch (ex) {
        }
        return fallback;
    }
}
