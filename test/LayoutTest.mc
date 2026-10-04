import Toybox.Lang;
import Toybox.Test;

//! A run's usual values take the biggest dots: an hour's timer, a two-figure
//! distance, a pace under 10:00.
(:test)
function usualValuesFitAtTheBiggestSizes(logger as Logger) as Boolean {
    Test.assertEqual(fittedSize(Layout.TOP, "59:59"), Dots.L10);
    Test.assertEqual(fittedSize(Layout.LEFT, "5:12"), Dots.L9);
    Test.assertEqual(fittedSize(Layout.RIGHT, "9:59"), Dots.L9);
    Test.assertEqual(fittedSize(Layout.BOTTOM, "42.19"), Dots.L10);
    return true;
}

//! Longer ones shrink, but no smaller than the face's values.
(:test)
function longerValuesShrinkToFit(logger as Logger) as Boolean {
    Test.assert(Layout.fits(Layout.slotAcross(Layout.TOP), "9:59:59", Layout.VALUE_Y[Layout.TOP], Dots.L));
    Test.assert(Layout.fits(Layout.slotAcross(Layout.LEFT), "59:59", Layout.VALUE_Y[Layout.LEFT], Dots.M));
    Test.assert(Layout.fits(Layout.slotAcross(Layout.RIGHT), "104.6", Layout.VALUE_Y[Layout.RIGHT], Dots.M));
    return true;
}

(:test)
function everyLabelFitsEverySlot(logger as Logger) as Boolean {
    for (var slot = 0; slot < Layout.SLOTS; slot++) {
        for (var field = 0; field < Fields.COUNT; field++) {
            Test.assertMessage(Layout.fits(Layout.slotAcross(slot as Layout.Slot), Fields.LABELS[field], Layout.LABEL_Y[slot], Layout.LABEL_SIZE),
                               Fields.LABELS[field] + " in slot " + slot);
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

function fittedSize(slot as Layout.Slot, str as String) as Dots.Size {
    return Layout.place(slot, str, Layout.VALUE_Y[slot], Layout.VALUE_SIZES)[0];
}
