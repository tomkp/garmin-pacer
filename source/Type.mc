import Toybox.Graphics;
import Toybox.Lang;

//! The field's type: Roboto Condensed Bold, which the watch has built in as
//! a scalable font, so each value can be drawn at exactly the size its room
//! allows. Sizes are the font's, in pixels; text is placed by the middle of
//! its digits and capitals.
module Type {
    const FACE = "RobotoCondensedBold";
    //! How tall digits and capitals stand, for a size: a size is the font's
    //! whole height, ascent and descent, not Roboto's em (whose capitals
    //! are 0.711 of it). Measured on the simulator: 63px at size 101.
    const CAP = 0.62;
    //! Widths are measured at this size and scaled.
    const MEASURE_SIZE = 100;

    //! Fonts by size, as getting one is slow and sizes rarely change
    var _fonts as Dictionary<Number, FontType> = {};

    function font(size as Number) as FontType {
        var font = _fonts[size];
        if (font == null) {
            font = Graphics.getVectorFont({:face => FACE, :size => size});
            if (font == null) {
                font = Graphics.FONT_NUMBER_HOT;
            }
            _fonts[size] = font;
        }
        return font;
    }

    //! How tall `size`'s digits and capitals stand
    function capHeight(size as Number) as Number {
        return (size * CAP).toNumber();
    }

    //! How wide `str` is at MEASURE_SIZE: other sizes are in proportion.
    function measure(dc as Dc, str as String) as Number {
        return dc.getTextWidthInPixels(str, font(MEASURE_SIZE));
    }

    //! `str` centred on cx, the middle of its digits and capitals at cy.
    function draw(dc as Dc, cx as Number, cy as Number, str as String, size as Number, colour as Number) as Void {
        var font = font(size);
        var baseline = cy + capHeight(size) / 2;
        dc.setColor(colour, Graphics.COLOR_TRANSPARENT);
        dc.drawText(cx, baseline - Graphics.getFontAscent(font), font, str, Graphics.TEXT_JUSTIFY_CENTER);
    }
}
