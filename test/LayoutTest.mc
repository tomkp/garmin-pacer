import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Test;

//! A run's usual values stand as tall as their slots allow, or near it in
//! the middle, whose width a pace like 5:12 fills first.
(:test)
function usualValuesFitAtFullSize(logger as Logger) as Boolean {
    Test.assertEqual(fittedSize(Layout.TOP, "59:59"), biggestSize(Layout.TOP));
    Test.assertEqual(fittedSize(Layout.BOTTOM, "42.19"), biggestSize(Layout.BOTTOM));
    Test.assert(digitHeight(Layout.LEFT, "5:12") >= 64);
    Test.assert(digitHeight(Layout.RIGHT, "9:59") >= 64);
    return true;
}

//! Longer ones shrink, but their digits stay at least 50px tall.
(:test)
function longerValuesShrinkToFit(logger as Logger) as Boolean {
    Test.assert(digitHeight(Layout.TOP, "9:59:59") >= 50);
    Test.assert(digitHeight(Layout.LEFT, "59:59") >= 50);
    Test.assert(digitHeight(Layout.RIGHT, "104.6") >= 50);
    return true;
}

(:test)
function everyLabelFitsEverySlot(logger as Logger) as Boolean {
    for (var slot = 0; slot < Layout.SLOTS; slot++) {
        for (var field = 0; field < Fields.COUNT; field++) {
            var label = Fields.LABELS[field];
            var fits = Layout.fits(Layout.slotAcross(slot as Layout.Slot), Layout.LABEL_Y[slot], Layout.LABEL_SIZE,
                                   Type.measure(testDc(), label));
            Test.assertMessage(fits, label + " in slot " + slot);
        }
    }
    return true;
}

(:test)
function everyFieldHasALabel(logger as Logger) as Boolean {
    Test.assertEqual(Fields.LABELS.size(), Fields.COUNT);
    Test.assertEqual(Settings.KEYS.size(), Layout.SLOTS);
    return true;
}

function fittedSize(slot as Layout.Slot, str as String) as Number {
    return Layout.fit(Layout.slotAcross(slot), Layout.VALUE_Y[slot], Layout.VALUE_HEIGHT[slot], Type.measure(testDc(), str));
}

function biggestSize(slot as Layout.Slot) as Number {
    return (Layout.VALUE_HEIGHT[slot] / Type.CAP).toNumber();
}

function digitHeight(slot as Layout.Slot, str as String) as Number {
    return Type.capHeight(fittedSize(slot, str));
}

//! To measure text with, as the watch's fonts do
function testDc() as Dc {
    return Graphics.createBufferedBitmap({:width => 1, :height => 1}).get().getDc();
}
