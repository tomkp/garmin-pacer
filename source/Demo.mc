import Toybox.Activity;
import Toybox.Lang;

//! A made-up run for the simulator, whose activity stands still:
//! `scripts/sim.sh demo` builds it in, for screenshots. Two thirds of a
//! sub-1:40 half marathon: 14.20 km in 1:06:05, an average of 4:39 a km,
//! running 4:35 now.
(:demo)
module Readings {
    function run(info as Activity.Info) as Run {
        var run = new Run();
        run.timer = 3965000;
        run.distance = 14200.0;
        run.speed = 1000.0 / 275;
        run.averageSpeed = 14200.0 / 3965;
        run.heartRate = 168;
        run.averageHeartRate = 164;
        run.cadence = 178;
        return run;
    }
}
