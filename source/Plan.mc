import Toybox.Lang;
import Toybox.Math;

//! A race run to a target pace in 5K sections, each a few seconds a km or
//! mile faster than the one before, for a negative split. The paces are
//! centred on the target so the race as a whole averages it: a 4:40 half
//! marathon 3 seconds faster each 5K runs them at 4:45, 4:42, 4:39 and 4:36,
//! and the last 1.1 km at 4:33.
//!
//! The run is judged by the clock, against the plan's time for the same
//! distance: on the plan within SLACK seconds of it, ahead or behind past
//! that. So it's lenient early, when a few seconds is a lot of pace, and
//! strict late, when it isn't.
class Plan {
    enum Status {
        AHEAD,
        ON,
        BEHIND
    }

    //! Metres
    const SECTION = 5000;
    //! Seconds either way of the plan that are still on it
    const SLACK = 10;

    //! The race's, in metres
    var distance as Number;
    //! The watch's pace unit, in metres
    private var _unit as Float;
    //! Seconds a metre, by section
    private var _paces as Array<Float>;

    //! `target` and `step` are seconds a km or mile, whichever `unit` is:
    //! the race's average, and how much faster each 5K is than the last.
    function initialize(target as Number, step as Number, distance as Number, unit as Float) {
        self.distance = distance;
        _unit = unit;
        var count = sections();
        var weighted = 0.0;
        for (var k = 0; k < count; k++) {
            weighted += length(k) * k;
        }
        var middle = weighted / distance;
        _paces = new Array<Float>[count];
        for (var k = 0; k < count; k++) {
            _paces[k] = (target + step * (middle - k)) / unit;
        }
    }

    function sections() as Number {
        return (distance + SECTION - 1) / SECTION;
    }

    //! Where section `k` starts and ends, in metres
    function start(k as Number) as Number {
        return k * SECTION;
    }

    function end(k as Number) as Number {
        var end = (k + 1) * SECTION;
        return end < distance ? end : distance;
    }

    function length(k as Number) as Number {
        return end(k) - start(k);
    }

    //! The section `metres` is in: past the race's distance, the last.
    function section(metres as Float) as Number {
        var k = (metres / SECTION).toNumber();
        return k < sections() ? k : sections() - 1;
    }

    //! Section `k`'s pace, in seconds a km or mile, to the second.
    function pace(k as Number) as Number {
        return Math.round(_paces[k] * _unit).toNumber();
    }

    //! The seconds the plan takes to run `metres`: past the race's distance,
    //! at the last section's pace.
    function time(metres as Float) as Float {
        var seconds = 0.0;
        var last = sections() - 1;
        for (var k = 0; k <= last && metres > start(k); k++) {
            var to = k < last && end(k) < metres ? end(k) : metres;
            seconds += (to - start(k)) * _paces[k];
        }
        return seconds;
    }

    //! Whether a stretch run in `seconds` that the plan gives `planned` is
    //! ahead of it, on it or behind it.
    function judge(seconds as Float, planned as Float) as Status {
        if (seconds < planned - SLACK) {
            return AHEAD;
        }
        if (seconds > planned + SLACK) {
            return BEHIND;
        }
        return ON;
    }
}

//! The run's time at the end of each section of the plan it's passed, to
//! judge the sections by.
class Splits {
    //! Seconds, by the metres a section ends at
    private var _times as Dictionary<Number, Float> = {};

    function initialize() {
    }

    //! Notes the time at each section's end the run has passed. Read once a
    //! second, the run passes an end between readings, and the time there is
    //! the run's scaled back to it, a fraction of a second out. A field
    //! started mid-run takes the ends it missed at the run's average pace.
    function update(run as Run, plan as Plan) as Void {
        for (var k = 0; k < plan.sections() && plan.end(k) <= run.distance; k++) {
            var end = plan.end(k);
            if (!_times.hasKey(end)) {
                _times[end] = run.timer / 1000.0 * end / run.distance;
            }
        }
    }

    //! How section `k` went against the plan, or is going so far; null
    //! before it's begun.
    function status(k as Number, run as Run, plan as Plan) as Plan.Status? {
        var start = plan.start(k);
        var startTime = k > 0 ? _times[start] : 0.0;
        if (run.distance <= start || startTime == null) {
            return null;
        }
        var end = plan.end(k);
        var endTime = _times[end];
        if (endTime != null) {
            return plan.judge(endTime - startTime, plan.time(end.toFloat()) - plan.time(start.toFloat()));
        }
        return plan.judge(run.timer / 1000.0 - startTime, plan.time(run.distance) - plan.time(start.toFloat()));
    }
}
