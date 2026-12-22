import Toybox.Graphics;
import Toybox.Lang;
import Toybox.WatchUi;

// Compact Glance card shown inside the fenix 9 Pro glance carousel
(:glance)
class SnowGlanceView extends WatchUi.GlanceView {

    function initialize() {
        GlanceView.initialize();
    }

    function onUpdate(dc as Dc) as Void {
        var h = dc.getHeight();
        dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_BLACK);
        dc.clear();

        // Title line
        dc.setColor(0xF1F5F9, Graphics.COLOR_TRANSPARENT);
        dc.drawText(0, h / 4, Graphics.FONT_XTINY, "CO SNOW REPORT", Graphics.TEXT_JUSTIFY_LEFT | Graphics.TEXT_JUSTIFY_VCENTER);

        // Compact 3-resort summary from cache
        var resorts = SnowFetcher.loadCache();
        var line = "STB -- · WP -- · ELD --";
        if (resorts.size() > 0) {
            line = "";
            for (var i = 0; i < resorts.size(); i++) {
                if (i > 0) {
                    line += " · ";
                }
                line += resorts[i].code + " " + resorts[i].snow24.format("%.1f") + "\"";
            }
        }

        dc.setColor(0x38BDF8, Graphics.COLOR_TRANSPARENT);
        dc.drawText(0, (h * 3) / 4, Graphics.FONT_TINY, line, Graphics.TEXT_JUSTIFY_LEFT | Graphics.TEXT_JUSTIFY_VCENTER);
    }
}
