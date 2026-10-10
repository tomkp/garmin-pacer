import Toybox.Activity;
import Toybox.Lang;

//! A made-up run for the simulator, whose activity stands still:
//! `scripts/sim.sh demo` builds it in, for screenshots. Two thirds of a
//! sub-1:40 half marathon: 5K in 23:00, 10K in 46:05, and now 14.20 km in
//! 1:05:25, an average of 4:36 a km, running 4:33 now. The field passes
//! the 5K and the 10K in its first two seconds, to take its splits there.
//!
//! Against a 4:34 target 3 seconds faster each 5K (4:39, 4:36, 4:33), the
//! first 5K went out fast, the second was on its pace and the third is
//! slow, but the run as a whole is on the plan.
(:demo)
module Readings {
    const DISTANCES = [5000.0, 10000.0, 14200.0] as Array<Float>;
    const TIMERS = [1380000, 2765000, 3925000] as Array<Number>;
    var _reading as Number = 0;

    function run(info as Activity.Info) as Run {
        var i = _reading < DISTANCES.size() ? _reading : DISTANCES.size() - 1;
        _reading++;
        var run = new Run();
        run.timer = TIMERS[i];
        run.distance = DISTANCES[i];
        run.speed = 1000.0 / 273;
        run.averageSpeed = run.distance * 1000 / run.timer;
        run.heartRate = 168;
        run.averageHeartRate = 164;
        run.cadence = 178;
        return run;
    }
}
