import Toybox.Lang;
import Toybox.WatchUi;

class SnowDelegate extends WatchUi.BehaviorDelegate {

    private var _view as SnowListView;

    function initialize(view as SnowListView) {
        BehaviorDelegate.initialize();
        _view = view;
    }

    function onNextPage() as Boolean {
        _view.nextResort();
        return true;
    }

    function onPreviousPage() as Boolean {
        _view.prevResort();
        return true;
    }

    function onSelect() as Boolean {
        _view.refresh();
        return true;
    }
}
