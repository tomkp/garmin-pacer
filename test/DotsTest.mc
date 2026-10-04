import Toybox.Lang;
import Toybox.Test;

(:test)
function aGlyphIsFiveColumnsAndAGap(logger as Logger) as Boolean {
    // From the first dot to the last: five columns, a gap, five more
    Test.assertEqual(Dots.width("88", Dots.M), 10 * 6);
    Test.assertEqual(Dots.width("", Dots.M), 0);
    return true;
}

(:test)
function aColonTakesOnlyItsLitColumn(logger as Logger) as Boolean {
    // 8, gap, colon, gap, 8, gap, 8: 19 columns, 18 pitches across
    Test.assertEqual(Dots.width("8:88", Dots.L10), 18 * 10);
    return true;
}

(:test)
function aSpaceIsThreeColumns(logger as Logger) as Boolean {
    // A, gap, space, gap, B: 15 columns
    Test.assertEqual(Dots.width("A B", Dots.XS), 14 * 3);
    return true;
}

(:test)
function anUnknownCharacterIsAQuestionMark(logger as Logger) as Boolean {
    Test.assertEqual(Dots.width("é", Dots.S), Dots.width("??", Dots.S));
    return true;
}

(:test)
function everySizeHasAPitchAndARadius(logger as Logger) as Boolean {
    Test.assertEqual(Dots.PITCH.size(), Dots.XL + 1);
    Test.assertEqual(Dots.RADIUS.size(), Dots.XL + 1);
    return true;
}
