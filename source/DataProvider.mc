import Toybox.Activity;
import Toybox.ActivityMonitor;
import Toybox.Complications;
import Toybox.Lang;
import Toybox.SensorHistory;
import Toybox.System;
import Toybox.Time;
import Toybox.Time.Gregorian;
import Toybox.Weather;

class WatchData {
    public var batteryPct as Number = 0;
    public var batteryDays as Float? = null;
    public var phoneConnected as Boolean = false;
    public var notificationCount as Number = 0;
    public var alarmCount as Number = 0;
    public var dndActive as Boolean = false;

    public var heartRate as Number? = null;
    public var bodyBattery as Number? = null;
    public var hrvStatus as String = "--";
    public var sleepScore as Number? = null;
    public var trainingReadiness as Number? = null;

    public var steps as Number = 0;
    public var stepGoal as Number = 10000;
    public var calories as Number = 0;
    public var activeMinutes as Number = 0;

    public var tempC as Float? = null;
    public var weatherCondition as Number? = null;
    public var sunriseStr as String = "--:--";
    public var sunsetStr as String = "--:--";

    public var altitudeM as Float? = null;
    public var pressureHpa as Float? = null;
}

class DataProvider {

    private var _useCelsius as Boolean = false;

    function initialize() {
    }

    function setUseCelsius(useCelsius as Boolean) as Void {
        _useCelsius = useCelsius;
    }

    function collect() as WatchData {
        var d = new WatchData();

        // System stats: battery, notifications, BT, alarms, DND
        var stats = System.getSystemStats();
        d.batteryPct = stats.battery.toNumber();
        if (stats has :batteryInDays && stats.batteryInDays != null) {
            d.batteryDays = stats.batteryInDays;
        }

        var dev = System.getDeviceSettings();
        d.phoneConnected = dev.phoneConnected;
        d.notificationCount = dev.notificationCount;
        if (dev has :alarmCount && dev.alarmCount != null) {
            d.alarmCount = dev.alarmCount;
        }
        if (dev has :doNotDisturb && dev.doNotDisturb != null) {
            d.dndActive = dev.doNotDisturb;
        }

        // Activity Monitor: steps, goal, calories, active minutes
        var actInfo = ActivityMonitor.getInfo();
        if (actInfo.steps != null) {
            d.steps = actInfo.steps;
        }
        if (actInfo.stepGoal != null && actInfo.stepGoal > 0) {
            d.stepGoal = actInfo.stepGoal;
        }
        if (actInfo.calories != null) {
            d.calories = actInfo.calories;
        }
        if (actInfo.activeMinutesDay != null && actInfo.activeMinutesDay.total != null) {
            d.activeMinutes = actInfo.activeMinutesDay.total;
        }

        // Heart rate: Activity.getActivityInfo() first, fallback to SensorHistory
        var current = Activity.getActivityInfo();
        if (current != null && current.currentHeartRate != null) {
            d.heartRate = current.currentHeartRate;
        } else if (Toybox has :SensorHistory && SensorHistory has :getHeartRateHistory) {
            var hrIter = SensorHistory.getHeartRateHistory({:period => 1, :order => SensorHistory.ORDER_NEWEST_FIRST});
            var hrSample = hrIter.next();
            if (hrSample != null && hrSample.data != null) {
                d.heartRate = hrSample.data.toNumber();
            }
        }

        // Altitude & Barometric pressure
        if (current != null) {
            if (current.altitude != null) {
                d.altitudeM = current.altitude;
            }
            if (current.ambientPressure != null) {
                d.pressureHpa = current.ambientPressure / 100.0;
            }
        }
        if (d.altitudeM == null && Toybox has :SensorHistory && SensorHistory has :getElevationHistory) {
            var elIter = SensorHistory.getElevationHistory({:period => 1, :order => SensorHistory.ORDER_NEWEST_FIRST});
            var elSample = elIter.next();
            if (elSample != null && elSample.data != null) {
                d.altitudeM = elSample.data.toFloat();
            }
        }
        if (d.pressureHpa == null && Toybox has :SensorHistory && SensorHistory has :getPressureHistory) {
            var prIter = SensorHistory.getPressureHistory({:period => 1, :order => SensorHistory.ORDER_NEWEST_FIRST});
            var prSample = prIter.next();
            if (prSample != null && prSample.data != null) {
                d.pressureHpa = prSample.data.toFloat() / 100.0;
            }
        }

        // Body Battery via SensorHistory
        if (Toybox has :SensorHistory && SensorHistory has :getBodyBatteryHistory) {
            var bbIter = SensorHistory.getBodyBatteryHistory({:period => 1, :order => SensorHistory.ORDER_NEWEST_FIRST});
            var bbSample = bbIter.next();
            if (bbSample != null && bbSample.data != null) {
                d.bodyBattery = bbSample.data.toNumber();
            }
        }

        // Complications API for Sleep Score, HRV Status, Body Battery fallback, Training Readiness
        if (Toybox has :Complications) {
            readComplications(d);
        }

        // Weather & Sunrise / Sunset
        if (Toybox has :Weather) {
            var cond = Weather.getCurrentConditions();
            if (cond != null) {
                if (cond.temperature != null) {
                    d.tempC = cond.temperature.toFloat();
                }
                d.weatherCondition = cond.condition;
                if (cond.observationLocationPosition != null) {
                    var now = Time.now();
                    var sr = Weather.getSunrise(cond.observationLocationPosition, now);
                    var ss = Weather.getSunset(cond.observationLocationPosition, now);
                    if (sr != null) {
                        d.sunriseStr = formatMoment(sr);
                    }
                    if (ss != null) {
                        d.sunsetStr = formatMoment(ss);
                    }
                }
            }
        }

        return d;
    }

    private function readComplications(d as WatchData) as Void {
        try {
            if (Complications has :COMPLICATION_TYPE_BODY_BATTERY && d.bodyBattery == null) {
                var bbComp = Complications.getComplication(new Complications.Id(Complications.COMPLICATION_TYPE_BODY_BATTERY));
                if (bbComp != null && bbComp.value instanceof Number) {
                    d.bodyBattery = bbComp.value as Number;
                }
            }
            if (Complications has :COMPLICATION_TYPE_SLEEP_SCORE) {
                var slComp = Complications.getComplication(new Complications.Id(Complications.COMPLICATION_TYPE_SLEEP_SCORE));
                if (slComp != null && slComp.value instanceof Number) {
                    d.sleepScore = slComp.value as Number;
                }
            }
            if (Complications has :COMPLICATION_TYPE_HRV_STATUS) {
                var hrvComp = Complications.getComplication(new Complications.Id(Complications.COMPLICATION_TYPE_HRV_STATUS));
                if (hrvComp != null && hrvComp.value != null) {
                    d.hrvStatus = hrvComp.value.toString();
                }
            }
            if (Complications has :COMPLICATION_TYPE_TRAINING_READINESS) {
                var trComp = Complications.getComplication(new Complications.Id(Complications.COMPLICATION_TYPE_TRAINING_READINESS));
                if (trComp != null && trComp.value instanceof Number) {
                    d.trainingReadiness = trComp.value as Number;
                }
            }
        } catch (ex) {
            // Complications may not be exposed in simulator or on all firmware builds
        }
    }

    function formatTemp(tempC as Float?) as String {
        if (tempC == null) {
            return "--°";
        }
        var t = _useCelsius ? tempC : (tempC * 9.0 / 5.0 + 32.0);
        return t.format("%.0f") + "°";
    }

    private function formatMoment(m as Time.Moment) as String {
        var info = Gregorian.info(m, Time.FORMAT_SHORT);
        return info.hour.format("%02d") + ":" + info.min.format("%02d");
    }
}
