import Toybox.Application;
import Toybox.Lang;
import Toybox.WatchUi;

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
        _view = new ApexTacticalView();
        return [_view as ApexTacticalView];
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
