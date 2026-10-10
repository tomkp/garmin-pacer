import Toybox.Lang;
import Toybox.Math;

//! Where the four fields go on the Forerunner 165's 390 pixels: one across
//! the top, two side by side in the middle, one across the bottom, with
//! dotted rules between. Labels sit on the outside of the top and bottom
//! values, where the round screen is too narrow for a value, and above the
//! middle ones. Each value is drawn as big as fits its room, up to its
//! slot's height, so a timer past an hour or a pace past 10:00 shrinks.
//!
//! Coordinates are the screen's; sizes are Type's.
module Layout {
    enum Slot {
        TOP,
        LEFT,
        RIGHT,
        BOTTOM
    }
    const SLOTS = 4;

    const CX = 195;
    const CY = 195;
    //! How far from the centre text can go: inside the ring, with a margin.
    const EDGE = 186;
    //! The room either side of the rule between the middle two
    const GUTTER = 10;
    //! Kept clear either side of a value, besides the gutter and edge
    const MARGIN = 4;
    const RULE_Y = [134, 256] as Array<Number>;
    //! The middle of each slot's digits and label, top to bottom, and how
    //! tall its digits can stand
    const VALUE_Y = [90, 209, 209, 297] as Array<Number>;
    const VALUE_HEIGHT = [72, 80, 80, 72] as Array<Number>;
    const LABEL_Y = [36, 152, 152, 354] as Array<Number>;
    const LABEL_SIZE = 24;
    //! The smallest a value goes
    const MIN_SIZE = 24;
    //! The ring of the plan's sections, round the screen's edge (its outer
    //! pixel past it), and the degrees between sections
    const RING_RADIUS = 192;
    const RING_WIDTH = 8;
    const RING_GAP = 4;

    //! The angle round the ring, clockwise from the top, `metres` into a race
    //! of `distance`, in Dc.drawArc's degrees: anticlockwise from 3 o'clock.
    function ringAngle(metres as Number, distance as Number) as Float {
        return 90 - 360.0 * metres / distance;
    }

    //! The x's a slot's text has to stay between, before the screen's edge.
    function slotAcross(slot as Slot) as [Number, Number] {
        if (slot == LEFT) {
            return [0, CX - GUTTER];
        }
        if (slot == RIGHT) {
            return [CX + GUTTER, 2 * CX];
        }
        return [0, 2 * CX];
    }

    //! The biggest size, its digits up to `maxHeight` tall, at which text
    //! `measured` wide at Type.MEASURE_SIZE fits between the x's `across`
    //! and the screen's edge, its digits' middle at `centreY`.
    function fit(across as [Number, Number], centreY as Number, maxHeight as Numeric, measured as Number) as Number {
        for (var size = (maxHeight / Type.CAP).toNumber(); size > MIN_SIZE; size--) {
            if (fits(across, centreY, size, measured)) {
                return size;
            }
        }
        return MIN_SIZE;
    }

    function fits(across as [Number, Number], centreY as Number, size as Number, measured as Number) as Boolean {
        var extent = room(across, centreY, Type.capHeight(size) / 2);
        return measured * size / Type.MEASURE_SIZE + 2 * MARGIN <= extent[1] - extent[0];
    }

    //! The middle of the room between the x's `across` and the screen's
    //! edge, for text `halfHeight` either side of `centreY`.
    function centre(across as [Number, Number], centreY as Number, halfHeight as Number) as Number {
        var extent = room(across, centreY, halfHeight);
        return (extent[0] + extent[1]) / 2;
    }

    //! From where to where between the x's `across` the round screen has
    //! room, `halfHeight` either side of `centreY`.
    function room(across as [Number, Number], centreY as Number, halfHeight as Number) as [Number, Number] {
        var half = halfWidth(centreY, halfHeight);
        var left = CX - half > across[0] ? CX - half : across[0];
        var right = CX + half < across[1] ? CX + half : across[1];
        return [left, right];
    }

    //! Half the screen's width across a band `halfHeight` either side of
    //! `centreY`, where it's narrowest: at the band's edge farther out.
    function halfWidth(centreY as Number, halfHeight as Number) as Number {
        var out = (centreY - CY).abs() + halfHeight;
        if (out >= EDGE) {
            return 0;
        }
        return Math.sqrt(EDGE * EDGE - out * out).toNumber();
    }
}
