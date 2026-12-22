import Toybox.Application;
import Toybox.Background;
import Toybox.Lang;
import Toybox.System;
import Toybox.Time;
import Toybox.WatchUi;

(:background)
class ApexTacticalApp extends Application.AppBase {

    private var _view as ApexTacticalView?;

    function initialize() {
        AppBase.initialize();
    }

    function onStart(state as Dictionary?) as Void {
    }

    function onStop(state as Dictionary?) as Void {
    }

    function getInitialView() as [Views] or [Views, InputDelegates] {
        // Schedule Open-Meteo snow report refresh every 30 minutes
        if (Toybox.System has :ServiceDelegate) {
            try {
                Background.registerForTemporalEvent(new Time.Duration(1800));
            } catch (ex) {
            }
        }
        _view = new ApexTacticalView();
        return [_view as ApexTacticalView];
    }

    function getServiceDelegate() as [System.ServiceDelegate] {
        return [new SnowBackgroundDelegate()];
    }

    function onBackgroundData(data as Application.PersistableType) as Void {
        if (data instanceof Dictionary) {
            SnowStore.save(data as Dictionary);
        }
        WatchUi.requestUpdate();
    }

    function onSettingsChanged() as Void {
        if (_view != null) {
            (_view as ApexTacticalView).reloadSettings();
        }
        WatchUi.requestUpdate();
    }
}

function getApp() as ApexTacticalApp {
    return Application.getApp() as ApexTacticalApp;
}
