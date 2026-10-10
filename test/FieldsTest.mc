import Toybox.Application;
import Toybox.Lang;
import Toybox.Test;

//! Average pace is judged by the run's time against the plan's for its
//! distance: 10 seconds either way is on it.
(:test)
function averagePaceIsJudgedAgainstThePlan(logger as Logger) as Boolean {
    var plan = halfAt(280, 3);
    var planned = plan.time(10000.0);
    Test.assertEqual(averagePace(10000.0, planned - 11, plan), Plan.AHEAD);
    Test.assertEqual(averagePace(10000.0, planned - 9, plan), Plan.ON);
    Test.assertEqual(averagePace(10000.0, planned + 9, plan), Plan.ON);
    Test.assertEqual(averagePace(10000.0, planned + 11, plan), Plan.BEHIND);
    return true;
}

//! With a negative split, a 4:40 half's first 5K at 4:40 is going out too
//! fast: the plan has it at 4:45.
(:test)
function goingOutAtTheTargetIsAheadOfANegativeSplit(logger as Logger) as Boolean {
    Test.assertEqual(averagePace(5000.0, 1400.0, halfAt(280, 3)), Plan.AHEAD);
    Test.assertEqual(averagePace(5000.0, 1400.0, halfAt(280, 0)), Plan.ON);
    return true;
}

(:test)
function onlyAveragePaceWithAPlanIsJudged(logger as Logger) as Boolean {
    var plan = halfAt(280, 3);
    var run = runOf(5000.0, 1500.0);
    Test.assert(Fields.status(Fields.PACE, run, plan) == null);
    Test.assert(Fields.status(Fields.LAP_PACE, run, plan) == null);
    Test.assert(Fields.status(Fields.AVERAGE_PACE, run, null) == null);
    // Not until the first 100 m
    Test.assert(Fields.status(Fields.AVERAGE_PACE, runOf(99.0, 60.0), plan) == null);
    return true;
}

//! The target is the pace for the 5K the run is in.
(:test)
function theTargetIsThisFiveKsPace(logger as Logger) as Boolean {
    var plan = halfAt(280, 3);
    Test.assertEqual(target(0.0, plan), "4:45");
    Test.assertEqual(target(12000.0, plan), "4:39");
    Test.assertEqual(target(21300.0, plan), "4:33");
    Test.assert(target(12000.0, null) == null);
    return true;
}

function averagePace(metres as Float, seconds as Float, plan as Plan) as Plan.Status? {
    return Fields.status(Fields.AVERAGE_PACE, runOf(metres, seconds), plan);
}

function target(metres as Float, plan as Plan?) as String? {
    return Fields.value(Fields.TARGET, runOf(metres, 0.0), new Run(), plan);
}

//! The watch's settings menus open, with a target pace and without: the
//! negative split's lists the 5K paces it makes of the target.
(:test)
function theSettingsMenusOpen(logger as Logger) as Boolean {
    var target = Properties.getValue(Settings.TARGET_PACE);
    Settings.setTargetPace(274);
    Test.assertEqual(Settings.planPaces(3), "4:39 4:36 4:33 4:30 4:27");
    openMenus();
    Settings.setTargetPace(null);
    Test.assert(Settings.planPaces(3) == null);
    openMenus();
    Properties.setValue(Settings.TARGET_PACE, target);
    return true;
}

function openMenus() as Void {
    new SettingsMenu();
    new SplitMenu();
    new RaceMenu();
    new TargetMinutesMenu();
    new TargetSecondsMenu(4);
}
