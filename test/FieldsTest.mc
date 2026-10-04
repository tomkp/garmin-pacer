import Toybox.Lang;
import Toybox.System;
import Toybox.Test;

//! On the target or faster, to the second average pace shows: 4:40.4 shows
//! 4:40, so it's on a 4:40 target, and 4:40.6 shows 4:41, so it isn't.
(:test)
function averagePaceIsOnTargetAtItOrFaster(logger as Logger) as Boolean {
    Test.assertEqual(onTarget(275.0, 280), true);
    Test.assertEqual(onTarget(280.0, 280), true);
    Test.assertEqual(onTarget(280.4, 280), true);
    Test.assertEqual(onTarget(280.6, 280), false);
    Test.assertEqual(onTarget(312.0, 280), false);
    return true;
}

(:test)
function onlyAveragePaceWithATargetIsJudged(logger as Logger) as Boolean {
    var run = runAt(280.0);
    Test.assert(Fields.onTarget(Fields.PACE, run, 280) == null);
    Test.assert(Fields.onTarget(Fields.LAP_PACE, run, 280) == null);
    Test.assert(Fields.onTarget(Fields.AVERAGE_PACE, run, null) == null);
    Test.assert(Fields.onTarget(Fields.AVERAGE_PACE, new Run(), 280) == null);
    return true;
}

function onTarget(paceSeconds as Float, target as Number) as Boolean? {
    return Fields.onTarget(Fields.AVERAGE_PACE, runAt(paceSeconds), target);
}

//! A run averaging `paceSeconds` a km or mile, whichever the watch is set to
function runAt(paceSeconds as Float) as Run {
    var run = new Run();
    run.averageSpeed = Fields.unit(System.getDeviceSettings().paceUnits) / paceSeconds;
    return run;
}
