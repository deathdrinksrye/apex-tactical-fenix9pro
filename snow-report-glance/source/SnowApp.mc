import Toybox.Application;
import Toybox.Lang;
import Toybox.WatchUi;

class SnowApp extends Application.AppBase {

    function initialize() {
        AppBase.initialize();
    }

    function getGlanceView() as [GlanceView] or [GlanceView, GlanceViewDelegate] or Null {
        return [new SnowGlanceView()];
    }

    function getInitialView() as [Views] or [Views, InputDelegates] {
        var view = new SnowListView();
        return [view, new SnowDelegate(view)];
    }
}
