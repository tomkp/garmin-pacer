import Toybox.Activity;
import Toybox.Lang;

//! The run, from the Activity.Info the activity hands the field every second.
(:live)
module Readings {
    function run(info as Activity.Info) as Run {
        var run = new Run();
        var timer = info.timerTime;
        if (timer != null) {
            run.timer = timer;
        }
        var distance = info.elapsedDistance;
        if (distance != null) {
            run.distance = distance;
        }
        run.speed = info.currentSpeed;
        run.averageSpeed = info.averageSpeed;
        run.heartRate = info.currentHeartRate;
        run.averageHeartRate = info.averageHeartRate;
        run.cadence = info.currentCadence;
        run.paused = info.timerState == Activity.TIMER_STATE_STOPPED || info.timerState == Activity.TIMER_STATE_PAUSED;
        return run;
    }
}
