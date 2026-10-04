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
        TIME_OF_DAY
    }

    //! On the screen
    const LABELS = [
        "TIMER", "DISTANCE", "PACE", "AVG PACE", "LAP TIME", "LAP DIST", "LAP PACE",
        "HEART", "AVG HEART", "CADENCE", "TIME"
    ] as Array<String>;
    const COUNT = 11;

    //! In the settings
    function name(field as Field) as ResourceId {
        return [
            Rez.Strings.Timer, Rez.Strings.Distance, Rez.Strings.Pace, Rez.Strings.AveragePace,
            Rez.Strings.LapTime, Rez.Strings.LapDistance, Rez.Strings.LapPace,
            Rez.Strings.HeartRate, Rez.Strings.AverageHeartRate, Rez.Strings.Cadence, Rez.Strings.TimeOfDay
        ][field];
    }

    //! The field's value as the screen shows it, or null if there's no
    //! reading. The lap's are counted from `lapStart`, the run as it was
    //! when the lap began.
    function value(field as Field, run as Run, lapStart as Run) as String? {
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
        }
        return null;
    }

    //! Whether average pace is on `target`, the seconds a km or mile it
    //! should be: at it or faster, to the second it shows. Null for other
    //! fields, or with no target or pace.
    function onTarget(field as Field, run as Run, target as Number?) as Boolean? {
        if (field != AVERAGE_PACE || target == null) {
            return null;
        }
        var seconds = Format.paceSeconds(run.averageSpeed, unit(System.getDeviceSettings().paceUnits));
        return seconds != null ? seconds <= target : null;
    }

    //! Whether the field counts time, and so stops when the timer does.
    function isTimer(field as Field) as Boolean {
        return field == TIMER || field == LAP_TIME;
    }

    function unit(units as System.UnitsSystem) as Float {
        return units == System.UNIT_STATUTE ? Format.MILE : Format.KM;
    }
}
