import Toybox.Application;
import Toybox.Lang;
import Toybox.WatchUi;

//! A data field in Dot Deck's dot matrix: four fields of a run, big enough
//! to read at a glance.
class DotRunApp extends Application.AppBase {
    function initialize() {
        AppBase.initialize();
    }

    function getInitialView() as [WatchUi.Views] or [WatchUi.Views, WatchUi.InputDelegates] {
        return [new DotRunView()];
    }

    //! Picking the fields on the watch: see Settings.
    function getSettingsView() as [WatchUi.Views] or [WatchUi.Views, WatchUi.InputDelegates] or Null {
        return [new SlotsMenu(), new SlotsMenuDelegate()];
    }
}
