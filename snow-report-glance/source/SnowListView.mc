import Toybox.Graphics;
import Toybox.Lang;
import Toybox.WatchUi;

// Full-screen 454x454 AMOLED scrollable resort snowfall detail view
class SnowListView extends WatchUi.View {

    private var _resorts as Array<ResortSnow> = [];
    private var _index as Number = 0;
    private var _status as String = "UP/DN resort · START refresh";
    private var _loading as Boolean = false;
    private var _fetcher as SnowFetcher?;

    function initialize() {
        View.initialize();
        _resorts = SnowFetcher.loadCache();
        _fetcher = new SnowFetcher(method(:onFetchDone));
    }

    function onShow() as Void {
        if (_resorts.size() == 0) {
            refresh();
        }
    }

    function refresh() as Void {
        if (_loading) {
            return;
        }
        _loading = true;
        _status = "Refreshing Open-Meteo...";
        WatchUi.requestUpdate();
        if (_fetcher != null) {
            (_fetcher as SnowFetcher).fetch();
        }
    }

    function onFetchDone(resorts as Array<ResortSnow> or Null, err as String or Null) as Void {
        _loading = false;
        if (resorts != null && resorts.size() > 0) {
            _resorts = resorts;
            if (_index >= _resorts.size()) {
                _index = 0;
            }
            _status = "Live · Open-Meteo";
        } else {
            _status = err != null ? "Offline (" + err + ")" : "No data";
        }
        WatchUi.requestUpdate();
    }

    function nextResort() as Void {
        if (_resorts.size() > 0) {
            _index = (_index + 1) % _resorts.size();
            WatchUi.requestUpdate();
        }
    }

    function prevResort() as Void {
        if (_resorts.size() > 0) {
            _index = (_index - 1 + _resorts.size()) % _resorts.size();
            WatchUi.requestUpdate();
        }
    }

    function onUpdate(dc as Dc) as Void {
        var w = dc.getWidth();
        var h = dc.getHeight();
        var cx = w / 2;

        dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_BLACK);
        dc.clear();
        if (dc has :setAntiAlias) {
            dc.setAntiAlias(true);
        }

        // Subtle outer ring
        dc.setPenWidth(2);
        dc.setColor(0x1E293B, Graphics.COLOR_TRANSPARENT);
        dc.drawCircle(cx, h / 2, 212);

        if (_resorts.size() == 0) {
            dc.setColor(0xF1F5F9, Graphics.COLOR_TRANSPARENT);
            dc.drawText(cx, h / 2 - 14, Graphics.FONT_SMALL, "CO Snow Report", Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
            dc.setColor(0x38BDF8, Graphics.COLOR_TRANSPARENT);
            dc.drawText(cx, h / 2 + 22, Graphics.FONT_XTINY, _status, Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
            return;
        }

        var r = _resorts[_index];

        // Pagination dots at top
        var dotGap = 18;
        var startX = cx - ((_resorts.size() - 1) * dotGap) / 2;
        for (var i = 0; i < _resorts.size(); i++) {
            dc.setColor(i == _index ? 0x38BDF8 : 0x334155, Graphics.COLOR_TRANSPARENT);
            dc.fillCircle(startX + i * dotGap, 50, i == _index ? 5 : 3);
        }

        // Resort title & temp
        dc.setColor(0xF8FAFC, Graphics.COLOR_TRANSPARENT);
        dc.drawText(cx, 88, Graphics.FONT_SMALL, r.name, Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
        dc.setColor(0x94A3B8, Graphics.COLOR_TRANSPARENT);
        dc.drawText(cx, 118, Graphics.FONT_XTINY, r.elevFt.toString() + " ft  ·  " + r.tempF.format("%.0f") + "°F", Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);

        // Hero 24h snowfall reading
        dc.setColor(0x38BDF8, Graphics.COLOR_TRANSPARENT);
        dc.drawText(cx, 178, Graphics.FONT_NUMBER_THAI_HOT, r.snow24.format("%.1f") + "\"", Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
        dc.setColor(0x64748B, Graphics.COLOR_TRANSPARENT);
        dc.drawText(cx, 224, Graphics.FONT_XTINY, "LAST 24H SNOWFALL", Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);

        // 48h and 5-day forecast columns
        dc.setColor(0x94A3B8, Graphics.COLOR_TRANSPARENT);
        dc.drawText(cx - 72, 260, Graphics.FONT_XTINY, "48H", Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
        dc.drawText(cx + 72, 260, Graphics.FONT_XTINY, "5-DAY FCST", Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
        dc.setColor(0xF1F5F9, Graphics.COLOR_TRANSPARENT);
        dc.drawText(cx - 72, 286, Graphics.FONT_SMALL, r.snow48.format("%.1f") + "\"", Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
        dc.drawText(cx + 72, 286, Graphics.FONT_SMALL, r.snowFcst.format("%.1f") + "\"", Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);

        // Daily bar sparkline (Yest, Today, D+1..D+4)
        var bars = r.dailyBars;
        if (bars.size() > 0) {
            var maxV = 0.5;
            for (var m = 0; m < bars.size(); m++) {
                if (bars[m] > maxV) {
                    maxV = bars[m];
                }
            }
            var barW = 24;
            var barGap = 12;
            var baseY = 368;
            var maxH = 50;
            var bx0 = cx - (bars.size() * barW + (bars.size() - 1) * barGap) / 2;
            var labels = ["Y", "T", "+1", "+2", "+3", "+4"];

            for (var b = 0; b < bars.size(); b++) {
                var bh = ((bars[b] / maxV) * maxH).toNumber();
                if (bh < 3) {
                    bh = 3;
                }
                var bx = bx0 + b * (barW + barGap);
                dc.setColor(b == 1 ? 0x38BDF8 : 0x475569, Graphics.COLOR_TRANSPARENT);
                dc.fillRoundedRectangle(bx, baseY - bh, barW, bh, 3);
                if (b < labels.size()) {
                    dc.setColor(0x64748B, Graphics.COLOR_TRANSPARENT);
                    dc.drawText(bx + barW / 2, baseY + 14, Graphics.FONT_XTINY, labels[b], Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
                }
            }
        }

        // Status hint at bottom
        dc.setColor(0x475569, Graphics.COLOR_TRANSPARENT);
        dc.drawText(cx, 404, Graphics.FONT_XTINY, _status, Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
    }
}
