import Toybox.Graphics;
import Toybox.Lang;

//! Dot Deck's dot engine (dots.c) on a watch, as Dot Face has it
//! (garmin-dots): everything on the screen is a dot. A size picks how big
//! the dots are and the pitch they're laid out on, so one 5x7 font makes
//! the labels and every size of value. The Forerunner 165 has the Waveshare
//! panel's pixel density, about 325 to the inch, so S, M, L and XL are Dot
//! Deck's sizes and look as big; the rest are in between, to make each
//! value as big as its room allows.
//!
//! Coordinates are dot centres: text at (x, y) has its top-left dot there,
//! and a width runs from the first dot's centre to the last's.
module Dots {
    // Dot Deck's palette, on the AMOLED's true black, where an unlit dot is off.
    const DIM = 0x34363A;    // an unlit LED
    const GREY = 0x969AA0;   // labels
    const WHITE = 0xF5F6F8;
    const ACCENT = 0xFF4828; // hot orange-red

    //! Named by Dot Deck's sizes, and the ones in between by their pitch.
    enum Size {
        XS,  // labels, smaller than Dot Deck's to leave room for values
        S,   // the rules
        M,
        M7,
        L,
        L9,
        L10,
        XL
    }
    const PITCH = [3, 4, 6, 7, 8, 9, 10, 12] as Array<Number>;
    const RADIUS = [1.1, 1.45, 2.15, 2.6, 3.0, 3.4, 3.8, 4.6] as Array<Float>;

    // Character codes, as String.toUtf8Array() gives them
    const SPACE = 32;
    const QUESTION_MARK = 63;
    //! A space is narrower than a letter, as words are always short here.
    const SPACE_COLUMNS = 3;

    function pitch(size as Size) as Number {
        return PITCH[size];
    }

    function text(dc as Dc, x as Number, y as Number, str as String, size as Size, colour as Number) as Void {
        dc.setColor(colour, Graphics.COLOR_TRANSPARENT);
        layOut(dc, x, y, str, size);
    }

    function textCentre(dc as Dc, cx as Number, y as Number, str as String, size as Size, colour as Number) as Void {
        Dots.text(dc, cx - width(str, size) / 2, y, str, size, colour);
    }

    function width(str as String, size as Size) as Number {
        var columns = layOut(null, 0, 0, str, size);
        return columns == 0 ? 0 : (columns - 1) * PITCH[size];
    }

    //! From the top row's dot centres to the bottom row's.
    function height(size as Size) as Number {
        return (Font.ROWS - 1) * PITCH[size];
    }

    //! Lays `str` out from (x, y), drawing it if there's a `dc`, and returns
    //! how many columns it takes. Letters and digits take all five of their
    //! columns, so numbers line up; punctuation only its lit ones, so a colon
    //! doesn't take a digit's room.
    function layOut(dc as Dc?, x as Number, y as Number, str as String, size as Size) as Number {
        var p = PITCH[size];
        var r = RADIUS[size];
        var codes = str.toUtf8Array();
        var column = 0;
        for (var i = 0; i < codes.size(); i++) {
            if (i > 0) {
                column++;
            }
            var code = codes[i];
            if (code == SPACE) {
                column += SPACE_COLUMNS;
                continue;
            }
            if (code < Font.FIRST || code > Font.LAST) {
                code = QUESTION_MARK;
            }
            var glyph = (code - Font.FIRST) * Font.COLUMNS;
            var first = 0;
            var last = Font.COLUMNS - 1;
            if (!isAlphanumeric(code)) {
                while (first < last && Font.GLYPHS[glyph + first] == 0) {
                    first++;
                }
                while (last > first && Font.GLYPHS[glyph + last] == 0) {
                    last--;
                }
            }
            for (var c = first; c <= last; c++) {
                var bits = Font.GLYPHS[glyph + c];
                for (var row = 0; dc != null && row < Font.ROWS; row++) {
                    if ((bits & (1 << row)) != 0) {
                        dc.fillCircle(x + column * p, y + row * p, r);
                    }
                }
                column++;
            }
        }
        return column;
    }

    function isAlphanumeric(code as Number) as Boolean {
        return (code >= 48 && code <= 57) || (code >= 65 && code <= 90) || (code >= 97 && code <= 122);
    }

    //! A dotted line across from x0 to x1, a dot every `spacing`.
    function rule(dc as Dc, x0 as Number, x1 as Number, y as Number, spacing as Number, size as Size, colour as Number) as Void {
        dc.setColor(colour, Graphics.COLOR_TRANSPARENT);
        for (var x = x0; x <= x1; x += spacing) {
            dc.fillCircle(x, y, RADIUS[size]);
        }
    }

    //! A dotted line down from y0 to y1, a dot every `spacing`.
    function ruleDown(dc as Dc, x as Number, y0 as Number, y1 as Number, spacing as Number, size as Size, colour as Number) as Void {
        dc.setColor(colour, Graphics.COLOR_TRANSPARENT);
        for (var y = y0; y <= y1; y += spacing) {
            dc.fillCircle(x, y, RADIUS[size]);
        }
    }
}
