import Toybox.Lang;
import Toybox.Test;

//! A 4:40 half marathon 3 seconds faster each 5K: 4:45, 4:42, 4:39, 4:36 and
//! the last 1.1 km at 4:33, which average 4:40 over the 21.1 km.
(:test)
function aNegativeSplitAveragesTheTarget(logger as Logger) as Boolean {
    var plan = halfAt(280, 3);
    Test.assertEqual(plan.sections(), 5);
    Test.assertEqual(plan.pace(0), 285);
    Test.assertEqual(plan.pace(1), 282);
    Test.assertEqual(plan.pace(2), 279);
    Test.assertEqual(plan.pace(3), 276);
    Test.assertEqual(plan.pace(4), 273);
    assertNear(plan.time(21098.0), 280 * 21.098);
    return true;
}

(:test)
function anEvenPlanIsTheTargetThroughout(logger as Logger) as Boolean {
    var plan = halfAt(280, 0);
    for (var k = 0; k < plan.sections(); k++) {
        Test.assertEqual(plan.pace(k), 280);
    }
    assertNear(plan.time(10000.0), 2800.0);
    return true;
}

//! As the watch's distance usually runs long, the plan goes on past the
//! race's at its last section's pace.
(:test)
function thePlanGoesOnPastTheRace(logger as Logger) as Boolean {
    var plan = halfAt(280, 3);
    Test.assertEqual(plan.section(21500.0), 4);
    assertNear(plan.time(21398.0) - plan.time(21098.0), 300 * (280 + 3 * (34392.0 / 21098 - 4)) / 1000);
    return true;
}

(:test)
function racesAreIn5kSections(logger as Logger) as Boolean {
    Test.assertEqual(new Plan(280, 3, 5000, Format.KM).sections(), 1);
    Test.assertEqual(new Plan(280, 3, 10000, Format.KM).sections(), 2);
    Test.assertEqual(new Plan(280, 3, 42195, Format.KM).sections(), 9);
    Test.assertEqual(halfAt(280, 3).end(4), 21098);
    Test.assertEqual(halfAt(280, 3).section(4999.0), 0);
    Test.assertEqual(halfAt(280, 3).section(5000.0), 1);
    return true;
}

//! In miles, the target and the split are a mile's.
(:test)
function aPlanInMilesIsAMilesPace(logger as Logger) as Boolean {
    var plan = new Plan(480, 0, 10000, Format.MILE);
    Test.assertEqual(plan.pace(0), 480);
    assertNear(plan.time(Format.MILE), 480.0);
    return true;
}

//! Within 10 seconds of the plan either way is on it.
(:test)
function slackEitherWayIsOnThePlan(logger as Logger) as Boolean {
    var plan = halfAt(280, 3);
    Test.assertEqual(plan.judge(99.9, 110.0), Plan.AHEAD);
    Test.assertEqual(plan.judge(100.0, 110.0), Plan.ON);
    Test.assertEqual(plan.judge(120.0, 110.0), Plan.ON);
    Test.assertEqual(plan.judge(120.1, 110.0), Plan.BEHIND);
    return true;
}

//! Read once a second, the time at 5K is the run's scaled back to 5K: 4 m
//! past it at 23:44, 23:42.9.
(:test)
function splitsAreTakenAtEachSectionsEnd(logger as Logger) as Boolean {
    var plan = halfAt(280, 3);
    var splits = new Splits();
    splits.update(runOf(4990.0, 1420.0), plan);
    var run = runOf(5004.0, 1424.0);
    splits.update(run, plan);
    // 5K in 23:42.9 against the plan's 23:44.5
    Test.assertEqual(splits.status(0, run, plan), Plan.ON);
    // Just begun
    Test.assertEqual(splits.status(1, run, plan), Plan.ON);
    Test.assert(splits.status(2, run, plan) == null);
    return true;
}

//! Each section is judged on its own time: a slow first 5K, then the second
//! on its pace, still behind overall.
(:test)
function eachSectionIsJudgedOnItsOwn(logger as Logger) as Boolean {
    var plan = halfAt(280, 3);
    var splits = new Splits();
    var fiveK = plan.time(5000.0) + 30;
    var run = runOf(5000.0, fiveK);
    splits.update(run, plan);
    run = runOf(7500.0, fiveK + plan.time(7500.0) - plan.time(5000.0));
    splits.update(run, plan);
    Test.assertEqual(splits.status(0, run, plan), Plan.BEHIND);
    Test.assertEqual(splits.status(1, run, plan), Plan.ON);
    Test.assertEqual(Fields.status(Fields.AVERAGE_PACE, run, plan), Plan.BEHIND);

    run = runOf(10000.0, fiveK + plan.time(10000.0) - plan.time(5000.0) - 25);
    splits.update(run, plan);
    Test.assertEqual(splits.status(1, run, plan), Plan.AHEAD);
    Test.assertEqual(Fields.status(Fields.AVERAGE_PACE, run, plan), Plan.ON);
    return true;
}

//! Started mid-run, the field takes the 5Ks it missed at the run's average.
(:test)
function splitsMissedAreAtTheAverage(logger as Logger) as Boolean {
    var plan = halfAt(280, 3);
    var splits = new Splits();
    var run = runOf(12000.0, 3360.0);
    splits.update(run, plan);
    // 1400 s a 5K, against the plan's 1424.5 and 1409.5
    Test.assertEqual(splits.status(0, run, plan), Plan.AHEAD);
    Test.assertEqual(splits.status(1, run, plan), Plan.ON);
    return true;
}

function halfAt(target as Number, split as Number) as Plan {
    return new Plan(target, split, 21098, Format.KM);
}

function runOf(metres as Float, seconds as Float) as Run {
    var run = new Run();
    run.distance = metres;
    run.timer = (seconds * 1000).toNumber();
    return run;
}

function assertNear(actual as Float, expected as Float) as Void {
    Test.assertMessage((actual - expected).abs() < 0.01, actual + " is not " + expected);
}
