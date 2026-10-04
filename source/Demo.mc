import Toybox.Activity;
import Toybox.Lang;

//! A made-up run for the simulator, whose activity stands still:
//! `scripts/sim.sh demo` builds it in, for screenshots. 4.67 km in
//! 24:18, an average of 5:12 a km, running 5:04 now.
(:demo)
module Readings {
    function run(info as Activity.Info) as Run {
        var run = new Run();
        run.timer = 1458000;
        run.distance = 4670.0;
        run.speed = 1000.0 / 304;
        run.averageSpeed = 4670.0 / 1458;
        run.heartRate = 152;
        run.averageHeartRate = 146;
        run.cadence = 172;
        return run;
    }
}
