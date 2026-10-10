import Toybox.Lang;
import Toybox.System;

//! What a slot can show. The settings store a field by its number, so new
//! ones go on the end.
module Fields {
    enum Field {
        TIMER,
        DISTANCE,
        PACE,
        AVERAGE_PACE,
        LAP_TIME,
        LAP_DISTANCE,
        LAP_PACE,
        HEART_RATE,
        AVERAGE_HEART_RATE,
        CADENCE,
        TIME_OF_DAY,
        TARGET
    }

    //! On the screen
    const LABELS = [
        "TIMER", "DISTANCE", "PACE", "AVG PACE", "LAP TIME", "LAP DIST", "LAP PACE",
        "HEART", "AVG HEART", "CADENCE", "TIME", "TARGET"
    ] as Array<String>;
    const COUNT = 12;
    //! Metres run before average pace is judged
    const START = 100;

    //! In the settings
    function name(field as Field) as ResourceId {
        return [
            Rez.Strings.Timer, Rez.Strings.Distance, Rez.Strings.Pace, Rez.Strings.AveragePace,
            Rez.Strings.LapTime, Rez.Strings.LapDistance, Rez.Strings.LapPace,
            Rez.Strings.HeartRate, Rez.Strings.AverageHeartRate, Rez.Strings.Cadence, Rez.Strings.TimeOfDay,
            Rez.Strings.Target
        ][field];
    }

    //! The field's value as the screen shows it, or null if there's no
    //! reading. The lap's are counted from `lapStart`, the run as it was
    //! when the lap began; the target is the pace `plan` has for this 5K.
    function value(field as Field, run as Run, lapStart as Run, plan as Plan?) as String? {
        var settings = System.getDeviceSettings();
        var distanceUnit = unit(settings.distanceUnits);
        var paceUnit = unit(settings.paceUnits);
        var lapTimer = run.timer - lapStart.timer;
        var lapDistance = run.distance - lapStart.distance;
        switch (field) {
            case TIMER:
                return Format.duration(run.timer);
            case DISTANCE:
                return Format.distance(run.distance, distanceUnit);
            case PACE:
                return Format.pace(run.speed, paceUnit);
            case AVERAGE_PACE:
                return Format.pace(run.averageSpeed, paceUnit);
            case LAP_TIME:
                return Format.duration(lapTimer);
            case LAP_DISTANCE:
                return Format.distance(lapDistance, distanceUnit);
            case LAP_PACE:
                return Format.pace(lapTimer > 0 ? lapDistance * 1000 / lapTimer : null, paceUnit);
            case HEART_RATE:
                return Format.number(run.heartRate);
            case AVERAGE_HEART_RATE:
                return Format.number(run.averageHeartRate);
            case CADENCE:
                return Format.number(run.cadence);
            case TIME_OF_DAY:
                var clock = System.getClockTime();
                return Format.clock(clock.hour, clock.min, settings.is24Hour);
            case TARGET:
                return plan != null ? Format.minutes(plan.pace(plan.section(run.distance))) : null;
        }
        return null;
    }

    //! Whether average pace is ahead of `plan`, on it or behind it: the run's
    //! time against the plan's for its distance. Null for other fields, with
    //! no plan, or over the first START metres, while GPS settles.
    function status(field as Field, run as Run, plan as Plan?) as Plan.Status? {
        if (field != AVERAGE_PACE || plan == null || run.distance < START) {
            return null;
        }
        return plan.judge(run.timer / 1000.0, plan.time(run.distance));
    }

    //! Whether the field counts time, and so stops when the timer does.
    function isTimer(field as Field) as Boolean {
        return field == TIMER || field == LAP_TIME;
    }

    function unit(units as System.UnitsSystem) as Float {
        return units == System.UNIT_STATUTE ? Format.MILE : Format.KM;
    }
}
