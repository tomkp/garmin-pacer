import Toybox.Application;
import Toybox.Lang;
import Toybox.WatchUi;

//! Which field each slot shows. It's an app setting, changed from the phone
//! (resources/settings) or on the watch, from the activity's settings menu,
//! with the menus below. A build copied onto the watch rather than installed
//! from the store only has the watch's.
module Settings {
    //! The properties, by slot
    const KEYS = ["Top", "Left", "Right", "Bottom"] as Array<String>;
    const DEFAULTS = [Fields.TIMER, Fields.PACE, Fields.AVERAGE_PACE, Fields.DISTANCE] as Array<Fields.Field>;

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
}

//! The four slots, each with the field it shows, which opens a FieldsMenu.
class SlotsMenu extends WatchUi.Menu2 {
    function initialize() {
        Menu2.initialize({:title => Rez.Strings.AppName});
        for (var i = 0; i < Layout.SLOTS; i++) {
            var slot = i as Layout.Slot;
            addItem(new WatchUi.MenuItem(Settings.slotName(slot), Fields.name(Settings.field(slot)), slot, null));
        }
    }
}

class SlotsMenuDelegate extends WatchUi.Menu2InputDelegate {
    function initialize() {
        Menu2InputDelegate.initialize();
    }

    function onSelect(item as WatchUi.MenuItem) as Void {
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
    //! In the SlotsMenu, to show the new field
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
