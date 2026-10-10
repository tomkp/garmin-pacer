import Toybox.Activity;
import Toybox.Graphics;
import Toybox.Lang;
import Toybox.System;
import Toybox.WatchUi;

//! Four fields of a run in big bold type, laid out by Layout, each a white
//! value with a small grey label, between dim dotted rules. A timer turns
//! hot orange while it's stopped, and a field with no reading shows a dim
//! "--".
//!
//! With a target pace set, the run has a Plan, in 5K sections: average pace
//! is blue ahead of the plan, green on it and hot orange behind it, and a
//! ring of the sections round the edge fills as the run goes, each section
//! coloured the same way by how it went against its own pace.
//!
//! It needs a page to itself, a one-field layout, for all four. Put in a
//! smaller part of a page, it shows just the top slot's field.
class PacerView extends WatchUi.DataField {
    // Dot Deck's palette, on the AMOLED's true black
    const DIM = 0x34363A;    // the rules, and a field with no reading
    const GREY = 0x969AA0;   // labels
    const WHITE = 0xF5F6F8;
    const ACCENT = 0xFF4828; // a paused timer, or behind the plan
    const GREEN = 0x4ADE80;  // on the plan
    const BLUE = 0x60A5FA;   // ahead of the plan
    //! By Plan.Status
    const STATUS = [BLUE, GREEN, ACCENT] as Array<Number>;

    //! The rules' dots, and how far apart
    const RULE_DOT = 1.45;
    const RULE_SPACING = 10;
    //! Between a label and its value, in a smaller part of a page
    const LABEL_GAP = 12;
    //! Kept clear inside a smaller part of a page, off its neighbours
    const SMALL_MARGIN = 8;

    private var _run as Run = new Run();
    //! The run as it was when the lap began
    private var _lapStart as Run = new Run();
    //! From the settings, read each second; null with no target pace
    private var _plan as Plan? = null;
    private var _splits as Splits = new Splits();

    function initialize() {
        DataField.initialize();
    }

    function compute(info as Activity.Info) as Void {
        _run = Readings.run(info);
        _plan = Settings.plan(Settings.split());
        if (_plan != null) {
            _splits.update(_run, _plan);
        }
    }

    function onTimerLap() as Void {
        var info = Activity.getActivityInfo();
        if (info != null) {
            _lapStart = Readings.run(info);
        }
    }

    function onTimerReset() as Void {
        _lapStart = new Run();
        _splits = new Splits();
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
        drawSections(dc);
        for (var i = 0; i < Layout.SLOTS; i++) {
            var slot = i as Layout.Slot;
            drawSlot(dc, slot, Settings.field(slot));
        }
    }

    private function drawSlot(dc as Dc, slot as Layout.Slot, field as Fields.Field) as Void {
        var across = Layout.slotAcross(slot);
        var labelY = Layout.LABEL_Y[slot];
        var labelX = Layout.centre(across, labelY, Type.capHeight(Layout.LABEL_SIZE) / 2);
        Type.draw(dc, labelX, labelY, Fields.LABELS[field], Layout.LABEL_SIZE, GREY);

        var value = Fields.value(field, _run, _lapStart, _plan);
        var shown = value != null ? value : "--";
        var valueY = Layout.VALUE_Y[slot];
        var size = Layout.fit(across, valueY, Layout.VALUE_HEIGHT[slot], Type.measure(dc, shown));
        var valueX = Layout.centre(across, valueY, Type.capHeight(size) / 2);
        Type.draw(dc, valueX, valueY, shown, size, colour(field, value));
    }

    //! Dim dotted rules across, between the top, middle and bottom, and down
    //! between the middle two, stopping short of the screen's edge.
    private function drawRules(dc as Dc) as Void {
        dc.setColor(DIM, Graphics.COLOR_TRANSPARENT);
        for (var i = 0; i < Layout.RULE_Y.size(); i++) {
            var y = Layout.RULE_Y[i];
            var half = Layout.halfWidth(y, 0) - 2 * RULE_SPACING;
            for (var x = Layout.CX - half; x <= Layout.CX + half; x += RULE_SPACING) {
                dc.fillCircle(x, y, RULE_DOT);
            }
        }
        for (var y = Layout.RULE_Y[0] + RULE_SPACING; y <= Layout.RULE_Y[1] - RULE_SPACING; y += RULE_SPACING) {
            dc.fillCircle(Layout.CX, y, RULE_DOT);
        }
    }

    //! The plan's sections in a ring round the edge, clockwise from the top,
    //! each as long as its distance: the part run in the colour of how the
    //! section is going, or went, and the rest dim.
    private function drawSections(dc as Dc) as Void {
        var plan = _plan;
        if (plan == null) {
            return;
        }
        dc.setPenWidth(Layout.RING_WIDTH);
        for (var k = 0; k < plan.sections(); k++) {
            var from = Layout.ringAngle(plan.start(k), plan.distance) - Layout.RING_GAP / 2.0;
            var to = Layout.ringAngle(plan.end(k), plan.distance) + Layout.RING_GAP / 2.0;
            var run = (_run.distance - plan.start(k)) / plan.length(k);
            var reached = from - (from - to) * (run < 0 ? 0 : run > 1 ? 1 : run);
            var status = _splits.status(k, _run, plan);
            if (status != null) {
                drawArc(dc, from, reached, STATUS[status]);
            }
            drawArc(dc, reached, to, DIM);
        }
        dc.setPenWidth(1);
    }

    //! Clockwise, from and to in degrees, skipping one too short to see (as
    //! an arc that starts where it ends is a whole circle)
    private function drawArc(dc as Dc, from as Float, to as Float, colour as Number) as Void {
        if (from - to < 1) {
            return;
        }
        dc.setColor(colour, Graphics.COLOR_TRANSPARENT);
        dc.drawArc(Layout.CX, Layout.CY, Layout.RING_RADIUS, Graphics.ARC_CLOCKWISE, from, to);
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

        var value = Fields.value(field, _run, _lapStart, _plan);
        var shown = value != null ? value : "--";
        var labelHalf = Type.capHeight(Layout.LABEL_SIZE) / 2;
        var labelBlock = 2 * labelHalf + LABEL_GAP;
        var valueY = y0 + (height + labelBlock) / 2;
        var size = Layout.fit(across, valueY, (height - labelBlock) * 0.75, Type.measure(dc, shown));
        var valueHalf = Type.capHeight(size) / 2;
        var labelY = valueY - valueHalf - LABEL_GAP - labelHalf;

        Type.draw(dc, Layout.centre(across, labelY, labelHalf) - x0, labelY - y0, Fields.LABELS[field], Layout.LABEL_SIZE, GREY);
        Type.draw(dc, Layout.centre(across, valueY, valueHalf) - x0, valueY - y0, shown, size, colour(field, value));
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

    private function colour(field as Fields.Field, value as String?) as Number {
        if (value == null) {
            return DIM;
        }
        if (_run.paused && Fields.isTimer(field)) {
            return ACCENT;
        }
        var status = Fields.status(field, _run, _plan);
        if (status != null) {
            return STATUS[status];
        }
        return WHITE;
    }
}
