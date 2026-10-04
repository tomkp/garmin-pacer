import Toybox.Lang;
import Toybox.Test;

(:test)
function durationIsMinutesAndSecondsUpToAnHour(logger as Logger) as Boolean {
    Test.assertEqual(Format.duration(0), "0:00");
    Test.assertEqual(Format.duration(999), "0:00");
    Test.assertEqual(Format.duration(61000), "1:01");
    Test.assertEqual(Format.duration(1458000), "24:18");
    Test.assertEqual(Format.duration(3599999), "59:59");
    return true;
}

(:test)
function durationHasHoursFromAnHour(logger as Logger) as Boolean {
    Test.assertEqual(Format.duration(3600000), "1:00:00");
    Test.assertEqual(Format.duration(3725000), "1:02:05");
    Test.assertEqual(Format.duration(36000000), "10:00:00");
    return true;
}

(:test)
function distanceIsCutShortToTheHundredth(logger as Logger) as Boolean {
    Test.assertEqual(Format.distance(0.0, Format.KM), "0.00");
    Test.assertEqual(Format.distance(4670.0, Format.KM), "4.67");
    Test.assertEqual(Format.distance(4999.0, Format.KM), "4.99");
    Test.assertEqual(Format.distance(10050.0, Format.KM), "10.05");
    Test.assertEqual(Format.distance(1610.0, Format.MILE), "1.00");
    return true;
}

(:test)
function distanceIsToTheTenthFrom100(logger as Logger) as Boolean {
    Test.assertEqual(Format.distance(99999.0, Format.KM), "99.99");
    Test.assertEqual(Format.distance(100000.0, Format.KM), "100.0");
    Test.assertEqual(Format.distance(104690.0, Format.KM), "104.6");
    return true;
}

(:test)
function paceIsMinutesAndSecondsAUnit(logger as Logger) as Boolean {
    Test.assertEqual(Format.pace(1000.0 / 312, Format.KM), "5:12");
    Test.assertEqual(Format.pace(1000.0 / 300, Format.KM), "5:00");
    Test.assertEqual(Format.pace(1609.344 / 480, Format.MILE), "8:00");
    Test.assertEqual(Format.pace(1000.0 / 725, Format.KM), "12:05");
    return true;
}

(:test)
function standingStillHasNoPace(logger as Logger) as Boolean {
    Test.assert(Format.pace(null, Format.KM) == null);
    Test.assert(Format.pace(0.0, Format.KM) == null);
    Test.assert(Format.pace(1000.0 / 3600, Format.KM) == null);
    Test.assertEqual(Format.pace(1000.0 / 3599, Format.KM), "59:59");
    return true;
}

(:test)
function paceSecondsAreRoundedToTheSecond(logger as Logger) as Boolean {
    Test.assertEqual(Format.paceSeconds(1000.0 / 312, Format.KM), 312);
    Test.assertEqual(Format.paceSeconds(1000.0 / 280.4, Format.KM), 280);
    Test.assertEqual(Format.paceSeconds(1000.0 / 280.6, Format.KM), 281);
    Test.assert(Format.paceSeconds(null, Format.KM) == null);
    Test.assertEqual(Format.minutes(280), "4:40");
    Test.assertEqual(Format.minutes(605), "10:05");
    return true;
}

(:test)
function clockFollowsTheWatchsHours(logger as Logger) as Boolean {
    Test.assertEqual(Format.clock(8, 5, true), "08:05");
    Test.assertEqual(Format.clock(0, 7, false), "12:07");
    Test.assertEqual(Format.clock(13, 30, false), "1:30");
    return true;
}
