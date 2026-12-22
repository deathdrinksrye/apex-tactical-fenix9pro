import Toybox.Application.Storage;
import Toybox.Lang;

module SnowStore {
    const STORAGE_KEY = "snow_data";

    function save(payload as Dictionary) as Void {
        try {
            Storage.setValue(STORAGE_KEY, payload);
        } catch (ex) {
        }
    }

    // Returns compact one-line string like: STB 0.1" · WP 0.2" · ELD 1.2"
    function getCompactStrip() as String {
        try {
            var raw = Storage.getValue(STORAGE_KEY);
            if (raw instanceof Dictionary) {
                var resorts = (raw as Dictionary)["resorts"];
                if (resorts instanceof Array) {
                    var arr = resorts as Array;
                    var out = "";
                    for (var i = 0; i < arr.size(); i++) {
                        var r = arr[i];
                        if (r instanceof Dictionary) {
                            var rd = r as Dictionary;
                            var code = rd["c"] as String;
                            var s24 = rd["s24"] != null ? rd["s24"].toFloat() : 0.0;
                            if (i > 0) {
                                out += " · ";
                            }
                            out += code + " " + s24.format("%.1f") + "\"";
                        }
                    }
                    if (!out.equals("")) {
                        return out;
                    }
                }
            }
        } catch (ex) {
        }
        return "STB -- · WP -- · ELD --";
    }
}
