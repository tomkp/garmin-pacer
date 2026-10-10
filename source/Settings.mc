import Toybox.Application;
import Toybox.Lang;
import Toybox.System;
import Toybox.WatchUi;

//! Which field each slot shows, and the plan average pace is judged by: a
//! target pace, how much faster each 5K is, and the race's distance. They're
//! app settings, changed from the phone (resources/settings) or on the
//! watch, from the activity's settings menu, with the menus below. A build
//! copied onto the watch rather than installed from the store only has the
//! watch's.
module Settings {
    //! The properties, by slot
    const KEYS = ["Top", "Left", "Right", "Bottom"] as Array<String>;
    const DEFAULTS = [Fields.AVERAGE_PACE, Fields.PACE, Fields.DISTANCE, Fields.TIMER] as Array<Fields.Field>;
    //! Seconds a km or mile, as the watch's paces are; 0 for none
    const TARGET_PACE = "TargetPace";
    //! Seconds a km or mile faster each 5K; 0 for an even pace
    const SPLIT = "NegativeSplit";
    const MAX_SPLIT = 10;
    //! Metres
    const RACE = "Race";
    const RACES = [5000, 10000, 21098, 42195] as Array<Number>;
    const HALF_MARATHON = 21098;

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

    //! Seconds a km or mile faster each 5K
    function split() as Number {
        var seconds = Properties.getValue(SPLIT);
        if (seconds instanceof Number && seconds >= 0 && seconds <= MAX_SPLIT) {
            return seconds;
        }
        return 0;
    }

    function setSplit(seconds as Number) as Void {
        Properties.setValue(SPLIT, seconds);
    }

    //! "-3 sec each 5K", or "Even"
    function splitName(seconds as Number) as String {
        if (seconds == 0) {
            return WatchUi.loadResource(Rez.Strings.Even) as String;
        }
        return Lang.format(WatchUi.loadResource(Rez.Strings.SplitSeconds) as String, [seconds]);
    }

    //! The race's distance, in metres
    function race() as Number {
        var metres = Properties.getValue(RACE);
        if (metres instanceof Number && RACES.indexOf(metres) >= 0) {
            return metres;
        }
        return HALF_MARATHON;
    }

    function setRace(metres as Number) as Void {
        Properties.setValue(RACE, metres);
    }

    function raceName(metres as Number) as ResourceId {
        return [Rez.Strings.Race5K, Rez.Strings.Race10K, Rez.Strings.HalfMarathon, Rez.Strings.Marathon][RACES.indexOf(metres)];
    }

    //! The plan for the race at `split` seconds faster each 5K, or null with
    //! no target pace.
    function plan(split as Number) as Plan? {
        var target = targetPace();
        if (target == null) {
            return null;
        }
        return new Plan(target, split, race(), Fields.unit(System.getDeviceSettings().paceUnits));
    }

    //! The plan's 5K paces, "4:45 4:42 4:39 4:36 4:33", or null with no
    //! target pace.
    function planPaces(split as Number) as String? {
        var plan = plan(split);
        if (plan == null) {
            return null;
        }
        var paces = Format.minutes(plan.pace(0));
        for (var k = 1; k < plan.sections(); k++) {
            paces += " " + Format.minutes(plan.pace(k));
        }
        return paces;
    }
}

//! The four slots, each with the field it shows, which opens a FieldsMenu;
//! the target pace, which opens a TargetMinutesMenu; the negative split,
//! which opens a SplitMenu; and the race, which opens a RaceMenu.
class SettingsMenu extends WatchUi.Menu2 {
    function initialize() {
        Menu2.initialize({:title => Rez.Strings.AppName});
        for (var i = 0; i < Layout.SLOTS; i++) {
            var slot = i as Layout.Slot;
            addItem(new WatchUi.MenuItem(Settings.slotName(slot), Fields.name(Settings.field(slot)), slot, null));
        }
        addItem(new WatchUi.MenuItem(Rez.Strings.TargetPace, Settings.targetPaceName(), :targetPace, null));
        addItem(new WatchUi.MenuItem(Rez.Strings.NegativeSplit, Settings.splitName(Settings.split()), :split, null));
        addItem(new WatchUi.MenuItem(Rez.Strings.Race, Settings.raceName(Settings.race()), :race, null));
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
        if (item.getId() == :split) {
            WatchUi.pushView(new SplitMenu(), new SplitMenuDelegate(item), WatchUi.SLIDE_LEFT);
            return;
        }
        if (item.getId() == :race) {
            WatchUi.pushView(new RaceMenu(), new RaceMenuDelegate(item), WatchUi.SLIDE_LEFT);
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

//! The target pace to the second, within its minute: to the 5 seconds left
//! a sub-1:40 half too little room for the watch's distance running long.
class TargetSecondsMenu extends WatchUi.Menu2 {
    function initialize(minutes as Number) {
        Menu2.initialize({:title => Rez.Strings.TargetPace});
        for (var seconds = 0; seconds < 60; seconds++) {
            addItem(new WatchUi.MenuItem(Format.minutes(minutes * 60 + seconds), null, minutes * 60 + seconds, null));
        }
        var target = Settings.targetPace();
        if (target != null && target / 60 == minutes) {
            setFocus(target % 60);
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

//! Even, or a second to MAX_SPLIT seconds faster each 5K, each with the 5K
//! paces it makes of the target pace, if there is one.
class SplitMenu extends WatchUi.Menu2 {
    function initialize() {
        Menu2.initialize({:title => Rez.Strings.NegativeSplit});
        for (var seconds = 0; seconds <= Settings.MAX_SPLIT; seconds++) {
            addItem(new WatchUi.MenuItem(Settings.splitName(seconds), Settings.planPaces(seconds), seconds, null));
        }
        setFocus(Settings.split());
    }
}

class SplitMenuDelegate extends WatchUi.Menu2InputDelegate {
    //! In the SettingsMenu, to show the new split
    private var _splitItem as WatchUi.MenuItem;

    function initialize(splitItem as WatchUi.MenuItem) {
        Menu2InputDelegate.initialize();
        _splitItem = splitItem;
    }

    function onSelect(item as WatchUi.MenuItem) as Void {
        var seconds = item.getId() as Number;
        Settings.setSplit(seconds);
        _splitItem.setSubLabel(Settings.splitName(seconds));
        WatchUi.popView(WatchUi.SLIDE_RIGHT);
    }
}

//! The race's distance, which the plan's paces are centred on.
class RaceMenu extends WatchUi.Menu2 {
    function initialize() {
        Menu2.initialize({:title => Rez.Strings.Race});
        for (var i = 0; i < Settings.RACES.size(); i++) {
            addItem(new WatchUi.MenuItem(Settings.raceName(Settings.RACES[i]), null, Settings.RACES[i], null));
        }
        setFocus(Settings.RACES.indexOf(Settings.race()));
    }
}

class RaceMenuDelegate extends WatchUi.Menu2InputDelegate {
    //! In the SettingsMenu, to show the new race
    private var _raceItem as WatchUi.MenuItem;

    function initialize(raceItem as WatchUi.MenuItem) {
        Menu2InputDelegate.initialize();
        _raceItem = raceItem;
    }

    function onSelect(item as WatchUi.MenuItem) as Void {
        var metres = item.getId() as Number;
        Settings.setRace(metres);
        _raceItem.setSubLabel(Settings.raceName(metres));
        WatchUi.popView(WatchUi.SLIDE_RIGHT);
    }
}
