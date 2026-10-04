import Toybox.Application;
import Toybox.Lang;
import Toybox.WatchUi;

//! Which field each slot shows, and the target pace average pace is judged
//! by. They're app settings, changed from the phone (resources/settings) or
//! on the watch, from the activity's settings menu, with the menus below. A
//! build copied onto the watch rather than installed from the store only
//! has the watch's.
module Settings {
    //! The properties, by slot
    const KEYS = ["Top", "Left", "Right", "Bottom"] as Array<String>;
    const DEFAULTS = [Fields.AVERAGE_PACE, Fields.PACE, Fields.DISTANCE, Fields.TIMER] as Array<Fields.Field>;
    //! Seconds a km or mile, as the watch's paces are; 0 for none
    const TARGET_PACE = "TargetPace";

    function field(slot as Layout.Slot) as Fields.Field {
        var field = Properties.getValue(KEYS[slot]);
        if (field instanceof Number && field >= 0 && field < Fields.COUNT) {
            return field as Fields.Field;
        }
        return DEFAULTS[slot];
    }

    function setField(slot as Layout.Slot, field as Fields.Field) as Void {
        Properties.setValue(KEYS[slot], field);
    }

    function slotName(slot as Layout.Slot) as ResourceId {
        return [Rez.Strings.Top, Rez.Strings.Left, Rez.Strings.Right, Rez.Strings.Bottom][slot];
    }

    //! The target pace in seconds a km or mile, or null for none.
    function targetPace() as Number? {
        var seconds = Properties.getValue(TARGET_PACE);
        if (seconds instanceof Number && seconds > 0 && seconds < Format.SLOWEST_PACE) {
            return seconds;
        }
        return null;
    }

    //! Null for none
    function setTargetPace(seconds as Number?) as Void {
        Properties.setValue(TARGET_PACE, seconds != null ? seconds : 0);
    }

    //! "4:40", or "Off"
    function targetPaceName() as String {
        var seconds = targetPace();
        return seconds != null ? Format.minutes(seconds) : WatchUi.loadResource(Rez.Strings.Off) as String;
    }
}

//! The four slots, each with the field it shows, which opens a FieldsMenu;
//! and the target pace, which opens a TargetMinutesMenu.
class SettingsMenu extends WatchUi.Menu2 {
    function initialize() {
        Menu2.initialize({:title => Rez.Strings.AppName});
        for (var i = 0; i < Layout.SLOTS; i++) {
            var slot = i as Layout.Slot;
            addItem(new WatchUi.MenuItem(Settings.slotName(slot), Fields.name(Settings.field(slot)), slot, null));
        }
        addItem(new WatchUi.MenuItem(Rez.Strings.TargetPace, Settings.targetPaceName(), :targetPace, null));
    }
}

class SettingsMenuDelegate extends WatchUi.Menu2InputDelegate {
    function initialize() {
        Menu2InputDelegate.initialize();
    }

    function onSelect(item as WatchUi.MenuItem) as Void {
        if (item.getId() == :targetPace) {
            WatchUi.pushView(new TargetMinutesMenu(), new TargetMinutesMenuDelegate(item), WatchUi.SLIDE_LEFT);
            return;
        }
        var slot = item.getId() as Layout.Slot;
        WatchUi.pushView(new FieldsMenu(slot), new FieldsMenuDelegate(slot, item), WatchUi.SLIDE_LEFT);
    }
}

//! Every field, to pick the one for a slot.
class FieldsMenu extends WatchUi.Menu2 {
    function initialize(slot as Layout.Slot) {
        Menu2.initialize({:title => Settings.slotName(slot)});
        for (var field = 0; field < Fields.COUNT; field++) {
            addItem(new WatchUi.MenuItem(Fields.name(field as Fields.Field), null, field, null));
        }
        setFocus(Settings.field(slot));
    }
}

class FieldsMenuDelegate extends WatchUi.Menu2InputDelegate {
    private var _slot as Layout.Slot;
    //! In the SettingsMenu, to show the new field
    private var _slotItem as WatchUi.MenuItem;

    function initialize(slot as Layout.Slot, slotItem as WatchUi.MenuItem) {
        Menu2InputDelegate.initialize();
        _slot = slot;
        _slotItem = slotItem;
    }

    function onSelect(item as WatchUi.MenuItem) as Void {
        var field = item.getId() as Fields.Field;
        Settings.setField(_slot, field);
        _slotItem.setSubLabel(Fields.name(field));
        WatchUi.popView(WatchUi.SLIDE_RIGHT);
    }
}

//! The target pace's minutes, which open its seconds; or off.
class TargetMinutesMenu extends WatchUi.Menu2 {
    const FIRST = 2;
    const LAST = 12;

    function initialize() {
        Menu2.initialize({:title => Rez.Strings.TargetPace});
        addItem(new WatchUi.MenuItem(Rez.Strings.Off, null, 0, null));
        for (var minutes = FIRST; minutes <= LAST; minutes++) {
            addItem(new WatchUi.MenuItem(minutes + ":__", null, minutes, null));
        }
        var target = Settings.targetPace();
        if (target != null && target / 60 >= FIRST && target / 60 <= LAST) {
            setFocus(target / 60 - FIRST + 1);
        }
    }
}

class TargetMinutesMenuDelegate extends WatchUi.Menu2InputDelegate {
    //! In the SettingsMenu, to show the new target
    private var _targetItem as WatchUi.MenuItem;

    function initialize(targetItem as WatchUi.MenuItem) {
        Menu2InputDelegate.initialize();
        _targetItem = targetItem;
    }

    function onSelect(item as WatchUi.MenuItem) as Void {
        var minutes = item.getId() as Number;
        if (minutes == 0) {
            Settings.setTargetPace(null);
            _targetItem.setSubLabel(Settings.targetPaceName());
            WatchUi.popView(WatchUi.SLIDE_RIGHT);
            return;
        }
        WatchUi.pushView(new TargetSecondsMenu(minutes), new TargetSecondsMenuDelegate(_targetItem), WatchUi.SLIDE_LEFT);
    }
}

//! The target pace to the 5 seconds, within its minute.
class TargetSecondsMenu extends WatchUi.Menu2 {
    const STEP = 5;

    function initialize(minutes as Number) {
        Menu2.initialize({:title => Rez.Strings.TargetPace});
        for (var seconds = 0; seconds < 60; seconds += STEP) {
            addItem(new WatchUi.MenuItem(Format.minutes(minutes * 60 + seconds), null, minutes * 60 + seconds, null));
        }
        var target = Settings.targetPace();
        if (target != null && target / 60 == minutes) {
            setFocus(target % 60 / STEP);
        }
    }
}

class TargetSecondsMenuDelegate extends WatchUi.Menu2InputDelegate {
    private var _targetItem as WatchUi.MenuItem;

    function initialize(targetItem as WatchUi.MenuItem) {
        Menu2InputDelegate.initialize();
        _targetItem = targetItem;
    }

    //! Sets the target, and goes back past the minutes to the SettingsMenu.
    function onSelect(item as WatchUi.MenuItem) as Void {
        Settings.setTargetPace(item.getId() as Number);
        _targetItem.setSubLabel(Settings.targetPaceName());
        WatchUi.popView(WatchUi.SLIDE_RIGHT);
        WatchUi.popView(WatchUi.SLIDE_RIGHT);
    }
}
