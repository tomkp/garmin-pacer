import Toybox.Lang;

//! What the fields show, read from the activity once a second (see
//! Readings). The timer and distance are 0 until the activity has them;
//! the rest is null while there's no reading, like heart rate with no
//! sensor or speed standing still.
class Run {
    //! The activity's timer, in milliseconds
    var timer as Number = 0;
    //! Metres
    var distance as Float = 0.0;
    //! Metres a second
    var speed as Float? = null;
    var averageSpeed as Float? = null;
    var heartRate as Number? = null;
    var averageHeartRate as Number? = null;
    //! Steps a minute
    var cadence as Number? = null;
    //! Whether the timer is stopped or paused, once started
    var paused as Boolean = false;

    function initialize() {
    }
}
