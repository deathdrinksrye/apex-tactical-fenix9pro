import Toybox.Application.Properties;
import Toybox.Graphics;
import Toybox.Lang;

module Settings {

    // Theme palette struct returned as Dictionary
    function getThemeColors() as Dictionary<Symbol, Number> {
        var themeId = getNumber("AccentTheme", 0);
        if (themeId == 1) {
            // Signal Cyan
            return {
                :accent => 0x22D3EE,
                :accentDim => 0x0E7490,
                :secondary => 0x38BDF8
            };
        } else if (themeId == 2) {
            // Stealth Lime
            return {
                :accent => 0xA3E635,
                :accentDim => 0x4D7C0F,
                :secondary => 0x22D3EE
            };
        } else if (themeId == 3) {
            // Night Ops Red
            return {
                :accent => 0xEF4444,
                :accentDim => 0x7F1D1D,
                :secondary => 0xF97316
            };
        } else if (themeId == 4) {
            // Titanium Ice
            return {
                :accent => 0xE2E8F0,
                :accentDim => 0x475569,
                :secondary => 0x94A3B8
            };
        }
        // Default: Tactical Amber
        return {
            :accent => 0xFF8C1A,
            :accentDim => 0x7C3F08,
            :secondary => 0x22D3EE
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
