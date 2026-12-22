import Toybox.Application;
import Toybox.Application.Storage;
import Toybox.Communications;
import Toybox.Lang;
import Toybox.WatchUi;

class ResortSnow {
    public var code as String = "";
    public var name as String = "";
    public var elevFt as Number = 0;
    public var tempF as Float = 0.0;
    public var snow24 as Float = 0.0;
    public var snow48 as Float = 0.0;
    public var snowFcst as Float = 0.0;
    public var dailyBars as Array<Float> = [];
}

class SnowFetcher {
    const URL = "https://api.open-meteo.com/v1/forecast";
    const CODES = ["STB", "WP", "ELD"];
    const NAMES = ["Steamboat Springs", "Winter Park", "Eldora"];
    const ELEVS = [6900, 9000, 9200];

    private var _callback as Method(resorts as Array<ResortSnow> or Null, err as String or Null) as Void;

    function initialize(cb as Method(resorts as Array<ResortSnow> or Null, err as String or Null) as Void) {
        _callback = cb;
    }

    function fetch() as Void {
        var params = {
            "latitude" => "40.4572,39.8868,39.9375",
            "longitude" => "-106.8045,-105.7625,-105.5828",
            "daily" => "snowfall_sum",
            "current" => "temperature_2m",
            "past_days" => 1,
            "forecast_days" => 5,
            "temperature_unit" => "fahrenheit",
            "precipitation_unit" => "inch",
            "timezone" => "America/Denver"
        };
        var options = {
            :method => Communications.HTTP_REQUEST_METHOD_GET,
            :responseType => Communications.HTTP_RESPONSE_CONTENT_TYPE_JSON
        };
        Communications.makeWebRequest(URL, params, options, method(:onReceive));
    }

    function onReceive(responseCode as Number, data as Dictionary or String or Null) as Void {
        if (responseCode != 200 || data == null || !(data instanceof Array)) {
            _callback.invoke(null, "HTTP " + responseCode.toString());
            return;
        }

        var arr = data as Array;
        var out = [] as Array<ResortSnow>;
        var cacheList = [] as Array<Dictionary<String, Object>>;
        var count = arr.size() < CODES.size() ? arr.size() : CODES.size();

        for (var i = 0; i < count; i++) {
            var item = arr[i];
            if (item instanceof Dictionary) {
                var d = item as Dictionary;
                var r = new ResortSnow();
                r.code = CODES[i];
                r.name = NAMES[i];
                r.elevFt = ELEVS[i];

                var cur = d["current"];
                if (cur instanceof Dictionary && (cur as Dictionary)["temperature_2m"] != null) {
                    r.tempF = ((cur as Dictionary)["temperature_2m"]).toFloat();
                }

                var daily = d["daily"];
                var bars = [] as Array<Float>;
                if (daily instanceof Dictionary) {
                    var saObj = (daily as Dictionary)["snowfall_sum"];
                    if (saObj instanceof Array) {
                        var sa = saObj as Array;
                        for (var j = 0; j < sa.size(); j++) {
                            var v = sa[j] != null ? sa[j].toFloat() : 0.0;
                            bars.add(v);
                        }
                        var yest = bars.size() > 0 ? bars[0] : 0.0;
                        var today = bars.size() > 1 ? bars[1] : 0.0;
                        r.snow24 = today;
                        r.snow48 = yest + today;
                        var fcst = 0.0;
                        for (var k = 2; k < bars.size(); k++) {
                            fcst += bars[k];
                        }
                        r.snowFcst = fcst;
                    }
                }
                r.dailyBars = bars;
                out.add(r);
                cacheList.add({
                    "c" => r.code,
                    "n" => r.name,
                    "e" => r.elevFt,
                    "t" => r.tempF,
                    "s24" => r.snow24,
                    "s48" => r.snow48,
                    "sf" => r.snowFcst,
                    "b" => r.dailyBars
                });
            }
        }

        try {
            Storage.setValue("snow_cache", cacheList);
        } catch (ex) {
        }

        _callback.invoke(out, null);
    }

    static function loadCache() as Array<ResortSnow> {
        var out = [] as Array<ResortSnow>;
        try {
            var raw = Storage.getValue("snow_cache");
            if (raw instanceof Array) {
                var arr = raw as Array;
                for (var i = 0; i < arr.size(); i++) {
                    var item = arr[i];
                    if (item instanceof Dictionary) {
                        var d = item as Dictionary;
                        var r = new ResortSnow();
                        r.code = d["c"] as String;
                        r.name = d["n"] as String;
                        r.elevFt = d["e"] as Number;
                        r.tempF = d["t"] != null ? d["t"].toFloat() : 0.0;
                        r.snow24 = d["s24"] != null ? d["s24"].toFloat() : 0.0;
                        r.snow48 = d["s48"] != null ? d["s48"].toFloat() : 0.0;
                        r.snowFcst = d["sf"] != null ? d["sf"].toFloat() : 0.0;
                        if (d["b"] instanceof Array) {
                            r.dailyBars = d["b"] as Array<Float>;
                        }
                        out.add(r);
                    }
                }
            }
        } catch (ex) {
        }
        return out;
    }
}
