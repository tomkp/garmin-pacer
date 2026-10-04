import Toybox.Application;
import Toybox.Lang;
import Toybox.WatchUi;

//! A data field with four fields of a run, in type big enough to read at a
//! glance.
class DotRunApp extends Application.AppBase {
    function initialize() {
        AppBase.initialize();
    }

    function getInitialView() as [WatchUi.Views] or [WatchUi.Views, WatchUi.InputDelegates] {
        return [new DotRunView()];
    }

    //! Picking the fields and the target pace on the watch: see Settings.
    function getSettingsView() as [WatchUi.Views] or [WatchUi.Views, WatchUi.InputDelegates] or Null {
        return [new SettingsMenu(), new SettingsMenuDelegate()];
    }
}
