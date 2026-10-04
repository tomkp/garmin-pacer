import Toybox.Lang;
import Toybox.Math;

//! The run's numbers as the fields show them. Distances and paces are in
//! km or miles, whichever the watch is set to.
module Format {
    //! Metres in a unit of distance
    const KM = 1000.0;
    const MILE = 1609.344;
    //! An hour a km or mile is standing still, not a pace.
    const SLOWEST_PACE = 3600;

    //! "4:05" up to an hour, then "1:04:05", from milliseconds.
    function duration(ms as Number) as String {
        var seconds = ms / 1000;
        var hours = seconds / 3600;
        var minutes = seconds / 60 % 60;
        if (hours > 0) {
            return hours + ":" + minutes.format("%02d") + ":" + (seconds % 60).format("%02d");
        }
        return minutes + ":" + (seconds % 60).format("%02d");
    }

    //! "4.67" to the hundredth, or "104.6" past 100, cut short rather than
    //! rounded, as the watch's own distance is: 4.999 km is still "4.99".
    function distance(metres as Float, unit as Float) as String {
        var hundredths = (metres * 100 / unit).toNumber();
        if (hundredths >= 10000) {
            var tenths = hundredths / 10;
            return tenths / 10 + "." + tenths % 10;
        }
        return hundredths / 100 + "." + (hundredths % 100).format("%02d");
    }

    //! "5:12" a km or mile at `speed` metres a second, or null standing still.
    function pace(speed as Float?, unit as Float) as String? {
        var seconds = paceSeconds(speed, unit);
        return seconds != null ? minutes(seconds) : null;
    }

    //! The seconds a km or mile takes at `speed` metres a second, to the
    //! second, as pace shows it; or null standing still.
    function paceSeconds(speed as Float?, unit as Float) as Number? {
        if (speed == null || speed <= 0) {
            return null;
        }
        var seconds = Math.round(unit / speed).toNumber();
        return seconds < SLOWEST_PACE ? seconds : null;
    }

    //! "4:40", from seconds under an hour.
    function minutes(seconds as Number) as String {
        return seconds / 60 + ":" + (seconds % 60).format("%02d");
    }

    //! "09:41" on a 24-hour watch, "9:41" on a 12-hour one.
    function clock(hour as Number, minute as Number, is24Hour as Boolean) as String {
        if (is24Hour) {
            return hour.format("%02d") + ":" + minute.format("%02d");
        }
        var twelve = hour % 12 == 0 ? 12 : hour % 12;
        return twelve + ":" + minute.format("%02d");
    }

    function number(value as Number?) as String? {
        return value != null ? value.toString() : null;
    }
}
