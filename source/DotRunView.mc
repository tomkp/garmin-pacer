import Toybox.Activity;
import Toybox.Graphics;
import Toybox.Lang;
import Toybox.System;
import Toybox.WatchUi;

//! Four fields of a run in big dots, laid out by Layout, each a white value
//! with a small grey label. A timer turns hot orange while it's stopped,
//! and a field with no reading shows a dim "--".
//!
//! It needs a page to itself, a one-field layout, for all four. Put in a
//! smaller part of a page, it shows just the top slot's field.
class DotRunView extends WatchUi.DataField {
    //! The rules' dots
    const RULE_SPACING = 10;
    //! Kept clear inside a smaller part of a page, off its neighbours
    const SMALL_MARGIN = 8;

    private var _run as Run = new Run();
    //! The run as it was when the lap began
    private var _lapStart as Run = new Run();

    function initialize() {
        DataField.initialize();
    }

    function compute(info as Activity.Info) as Void {
        _run = Readings.run(info);
    }

    function onTimerLap() as Void {
        var info = Activity.getActivityInfo();
        if (info != null) {
            _lapStart = Readings.run(info);
        }
    }

    function onTimerReset() as Void {
        _lapStart = new Run();
    }

    function onUpdate(dc as Dc) as Void {
        dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_BLACK);
        dc.clear();
        dc.setAntiAlias(true);

        var settings = System.getDeviceSettings();
        if (dc.getWidth() < settings.screenWidth || dc.getHeight() < settings.screenHeight) {
            drawSmall(dc, Settings.field(Layout.TOP));
            return;
        }
        drawRules(dc);
        for (var i = 0; i < Layout.SLOTS; i++) {
            var slot = i as Layout.Slot;
            drawSlot(dc, slot, Settings.field(slot));
        }
    }

    private function drawSlot(dc as Dc, slot as Layout.Slot, field as Fields.Field) as Void {
        var label = Fields.LABELS[field];
        var at = Layout.place(slot, label, Layout.LABEL_Y[slot], [Layout.LABEL_SIZE]);
        Dots.textCentre(dc, at[1], at[2], label, at[0], Dots.GREY);

        var value = Fields.value(field, _run, _lapStart);
        var shown = value != null ? value : "--";
        at = Layout.place(slot, shown, Layout.VALUE_Y[slot], Layout.VALUE_SIZES);
        Dots.textCentre(dc, at[1], at[2], shown, at[0], colour(field, value));
    }

    //! Dim dotted rules across, between the top, middle and bottom, and down
    //! between the middle two, stopping short of the screen's edge.
    private function drawRules(dc as Dc) as Void {
        for (var i = 0; i < Layout.RULE_Y.size(); i++) {
            var y = Layout.RULE_Y[i];
            var half = Layout.halfWidth(y, 0) - 2 * RULE_SPACING;
            Dots.rule(dc, Layout.CX - half, Layout.CX + half, y, RULE_SPACING, Dots.S, Dots.DIM);
        }
        Dots.ruleDown(dc, Layout.CX, Layout.RULE_Y[0] + RULE_SPACING, Layout.RULE_Y[1] - RULE_SPACING,
                      RULE_SPACING, Dots.S, Dots.DIM);
    }

    //! In a smaller part of a page, the field's label over its value, in the
    //! middle of the part, the value as big as fits the part and the round
    //! screen. The part's place on the screen comes from the edges the
    //! screen's curve cuts into, and Layout works in the screen's
    //! coordinates, so they're shifted by it to draw.
    private function drawSmall(dc as Dc, field as Fields.Field) as Void {
        var settings = System.getDeviceSettings();
        var width = dc.getWidth();
        var height = dc.getHeight();
        var flags = getObscurityFlags();
        var x0 = origin(flags & OBSCURE_LEFT, flags & OBSCURE_RIGHT, settings.screenWidth, width);
        var y0 = origin(flags & OBSCURE_TOP, flags & OBSCURE_BOTTOM, settings.screenHeight, height);
        var across = [x0 + SMALL_MARGIN, x0 + width - SMALL_MARGIN] as [Number, Number];

        var label = Fields.LABELS[field];
        var value = Fields.value(field, _run, _lapStart);
        var shown = value != null ? value : "--";
        var labelHeight = Dots.height(Layout.LABEL_SIZE) + 4 * Dots.pitch(Dots.S);

        var sizes = [Dots.XL, Dots.L10, Dots.L9, Dots.L, Dots.M7, Dots.M, Dots.S] as Array<Dots.Size>;
        var size = Dots.S;
        for (var i = 0; i < sizes.size(); i++) {
            var blockHeight = labelHeight + Dots.height(sizes[i]) + 2 * Dots.RADIUS[sizes[i]];
            if (blockHeight <= height * 0.8 && Layout.fits(across, shown, valueY(y0, height, labelHeight, sizes[i]), sizes[i])) {
                size = sizes[i];
                break;
            }
        }
        var valueAt = Layout.placeAt(across, valueY(y0, height, labelHeight, size), size);
        var labelAt = Layout.placeAt(across, valueAt[2] - labelHeight + Dots.height(Layout.LABEL_SIZE) / 2, Layout.LABEL_SIZE);
        Dots.textCentre(dc, labelAt[1] - x0, labelAt[2] - y0, label, Layout.LABEL_SIZE, Dots.GREY);
        Dots.textCentre(dc, valueAt[1] - x0, valueAt[2] - y0, shown, size, colour(field, value));
    }

    //! Where a part of the page starts across (or down) the screen: at the
    //! edge whose curve cuts into it, or in the middle if neither.
    private function origin(start as Number, end as Number, screen as Number, size as Number) as Number {
        if (start != 0) {
            return 0;
        }
        if (end != 0) {
            return screen - size;
        }
        return (screen - size) / 2;
    }

    //! The middle of the value, when it's in `size` under the label, both
    //! centred down a part of the page `height` tall from `y0`.
    private function valueY(y0 as Number, height as Number, labelHeight as Number, size as Dots.Size) as Number {
        var valueHeight = Dots.height(size);
        return y0 + (height - labelHeight - valueHeight) / 2 + labelHeight + valueHeight / 2;
    }

    private function colour(field as Fields.Field, value as String?) as Number {
        if (value == null) {
            return Dots.DIM;
        }
        if (_run.paused && Fields.isTimer(field)) {
            return Dots.ACCENT;
        }
        return Dots.WHITE;
    }
}
