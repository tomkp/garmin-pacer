import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Test;

//! A sub-1:40 half marathon's values, in the slots they start in: average
//! pace at full height, pace and a distance under 10 near it, and the timer
//! past the hour still over 60px.
(:test)
function usualValuesStayBig(logger as Logger) as Boolean {
    Test.assertEqual(fittedSize(Layout.TOP, "4:44"), biggestSize(Layout.TOP));
    Test.assert(digitHeight(Layout.LEFT, "4:44") >= 64);
    Test.assert(digitHeight(Layout.RIGHT, "9.99") >= 64);
    Test.assert(digitHeight(Layout.BOTTOM, "1:39:59") >= 60);
    return true;
}

//! Longer ones shrink, but their digits stay at least 50px tall: a
//! two-figure distance, a walking pace, a long ride's distance.
(:test)
function longerValuesShrinkToFit(logger as Logger) as Boolean {
    Test.assert(digitHeight(Layout.RIGHT, "21.10") >= 50);
    Test.assert(digitHeight(Layout.LEFT, "12:05") >= 50);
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
