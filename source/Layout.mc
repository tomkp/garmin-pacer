import Toybox.Lang;
import Toybox.Math;

//! Where the four fields go on the Forerunner 165's 390 pixels: one across
//! the top, two side by side in the middle, one across the bottom, with
//! dotted rules between. Labels sit on the outside of the top and bottom
//! values, where the round screen is too narrow for a value, and above the
//! middle ones. Each value takes the biggest dots it fits, so a timer past
//! an hour or a pace past 10:00 shrinks to fit.
//!
//! Coordinates are the screen's.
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
    //! How far from the centre a dot can go: the screen's edge, less a margin.
    const EDGE = 188;
    //! The room either side of the rule between the middle two
    const GUTTER = 10;
    const RULE_Y = [134, 256] as Array<Number>;
    //! The middle of each slot's value and label, top to bottom
    const VALUE_Y = [92, 205, 205, 296] as Array<Number>;
    const LABEL_Y = [40, 151, 151, 350] as Array<Number>;

    //! Biggest first. L10 is as big as a timer's "59:59" fits across the
    //! top, and the middle two have room for a pace like "5:12" at L9.
    const VALUE_SIZES = [Dots.L10, Dots.L9, Dots.L, Dots.M7, Dots.M] as Array<Dots.Size>;
    const LABEL_SIZE = Dots.XS;

    //! The first of `sizes` (biggest first) that `str` fits in `slot` at,
    //! centred on `centreY`, or else the last; and where to draw it, as
    //! Dots.textCentre takes it: [size, centre, top dot's y].
    function place(slot as Slot, str as String, centreY as Number, sizes as Array<Dots.Size>) as [Dots.Size, Number, Number] {
        var across = slotAcross(slot);
        var size = sizes[sizes.size() - 1];
        for (var i = 0; i < sizes.size(); i++) {
            if (fits(across, str, centreY, sizes[i])) {
                size = sizes[i];
                break;
            }
        }
        return placeAt(across, centreY, size);
    }

    //! Where to draw text in `size` centred on `centreY`, in the middle of
    //! the room `across` allows: [size, centre, top dot's y].
    function placeAt(across as [Number, Number], centreY as Number, size as Dots.Size) as [Dots.Size, Number, Number] {
        var extent = room(across, centreY, size);
        return [size, (extent[0] + extent[1]) / 2, centreY - Dots.height(size) / 2];
    }

    //! Whether `str` in `size`, centred on `centreY`, fits between the x's
    //! `across` and the screen's edge.
    function fits(across as [Number, Number], str as String, centreY as Number, size as Dots.Size) as Boolean {
        var extent = room(across, centreY, size);
        return Dots.width(str, size) + 2 * Dots.RADIUS[size] <= extent[1] - extent[0];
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

    //! From where to where between the x's `across` the round screen has
    //! room for a line of text in `size`, centred on `centreY`.
    function room(across as [Number, Number], centreY as Number, size as Dots.Size) as [Number, Number] {
        var half = halfWidth(centreY, Dots.height(size) / 2 + Dots.RADIUS[size]);
        var left = CX - half > across[0] ? CX - half : across[0];
        var right = CX + half < across[1] ? CX + half : across[1];
        return [left, right];
    }

    //! Half the screen's width across a band `halfHeight` either side of
    //! `centreY`, where it's narrowest: at the band's edge farther out.
    function halfWidth(centreY as Number, halfHeight as Numeric) as Number {
        var out = (centreY - CY).abs() + halfHeight;
        if (out >= EDGE) {
            return 0;
        }
        return Math.sqrt(EDGE * EDGE - out * out).toNumber();
    }
}
