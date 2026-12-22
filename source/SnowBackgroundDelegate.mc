import Toybox.Background;
import Toybox.Communications;
import Toybox.Lang;
import Toybox.System;

// Background temporal service that fetches compact multi-resort snowfall data
// from Open-Meteo for Steamboat Springs, Winter Park, and Eldora.
(:background)
class SnowBackgroundDelegate extends System.ServiceDelegate {

    // Open-Meteo multi-location query:
    //   0: Steamboat Springs (40.4572, -106.8045)
    //   1: Winter Park       (39.8868, -105.7625)
    //   2: Eldora            (39.9375, -105.5828)
    const SNOW_URL = "https://api.open-meteo.com/v1/forecast";

    function initialize() {
        ServiceDelegate.initialize();
    }

    function onTemporalEvent() as Void {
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

        Communications.makeWebRequest(SNOW_URL, params, options, method(:onReceive));
    }

    function onReceive(responseCode as Number, data as Dictionary or String or Null) as Void {
        if (responseCode != 200 || data == null) {
            Background.exit(null);
            return;
        }

        // Open-Meteo returns an Array of Dictionaries when multiple coordinates are passed
        var codes = ["STB", "WP", "ELD"];
        var summary = [] as Array<Dictionary<String, Object>>;

        if (data instanceof Array) {
            var arr = data as Array;
            var count = arr.size() < codes.size() ? arr.size() : codes.size();
            for (var i = 0; i < count; i++) {
                var item = arr[i];
                if (item instanceof Dictionary) {
                    var parsed = parseResort(codes[i], item as Dictionary);
                    if (parsed != null) {
                        summary.add(parsed as Dictionary<String, Object>);
                    }
                }
            }
        }

        if (summary.size() > 0) {
            Background.exit({ "resorts" => summary });
        } else {
            Background.exit(null);
        }
    }

    private function parseResort(code as String, item as Dictionary) as Dictionary<String, Object>? {
        var tempF = 0.0;
        var current = item["current"];
        if (current instanceof Dictionary && (current as Dictionary)["temperature_2m"] != null) {
            tempF = ((current as Dictionary)["temperature_2m"]).toFloat();
        }

        var daily = item["daily"];
        var snow24 = 0.0;
        var snow48 = 0.0;
        var snowFcst = 0.0;
        if (daily instanceof Dictionary) {
            var snowArr = (daily as Dictionary)["snowfall_sum"];
            if (snowArr instanceof Array) {
                var sa = snowArr as Array;
                // past_days=1 means index 0 = yesterday, index 1 = today (24h), indices 2..5 = forecast
                var yest = (sa.size() > 0 && sa[0] != null) ? sa[0].toFloat() : 0.0;
                var today = (sa.size() > 1 && sa[1] != null) ? sa[1].toFloat() : 0.0;
                snow24 = today;
                snow48 = yest + today;
                for (var j = 2; j < sa.size(); j++) {
                    if (sa[j] != null) {
                        snowFcst += sa[j].toFloat();
                    }
                }
            }
        }

        return {
            "c" => code,
            "s24" => snow24,
            "s48" => snow48,
            "sf" => snowFcst,
            "t" => tempF
        };
    }
}
