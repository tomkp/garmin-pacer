# Dot Run

A data field for runs on the Garmin Forerunner 165 (and 165 Music): four
fields in dots big enough to read at a glance, for a data screen of its own.
It's in the dot-matrix look of [Dot Deck](https://github.com/tomkp/waveshare-dot-deck) and
Dot Face (garmin-dots): white, grey and a hot orange on the AMOLED's true
black, in chunky 5×7 type.

![Running](screenshots/run.png) ![Paused, past an hour](screenshots/run-paused.png)

On the left, `scripts/sim.sh demo` on the simulator, at the watch's 390 by
390. On the right, a run past the hour with its timer paused and no current
pace.

| | Shows, to begin with |
|---|---|
| **Top** | **TIMER**, the activity's timer |
| **Middle left** | **PACE**, now |
| **Middle right** | **AVG PACE**, over the run, beside it to compare |
| **Bottom** | **DISTANCE** |

Each slot can show any of: timer, distance, pace, average pace, lap time, lap
distance, lap pace, heart rate, average heart rate, cadence and the time of
day. Distances and paces are in km or miles, as the watch is set.

Every value takes the biggest dots that fit its room on the round screen:
a 10px pitch at the top and bottom, about 5mm tall, and 9px in the middle,
which is just wide enough for a pace like `5:12`. A timer past the hour or
a pace slower than `9:59` shrinks to fit. The labels are in small dots, to
leave the values the room. The timer turns hot orange while it's paused,
and a field with no reading (pace standing still, heart rate with no
sensor) is a dim `--`.

It's made for a one-field layout, where it has the whole screen. In a
smaller part of a data screen it shows only the top slot's field, fitted
to that part.

### Changing the fields

On the watch: in the activity's settings, Garmin puts a data field's
settings under **Connect IQ**. There, Dot Run lists the four slots, and
each one opens the list of fields. From the phone, the Connect IQ app has
the same settings, but only for an app installed from the store, not for a
`.prg` copied onto the watch.

On the simulator: Settings → Trigger App Settings opens the watch's menu,
Settings → Units Display switches between km and miles, and Data Fields →
Layout tries the smaller layouts.

## Build and run

Needs Garmin's SDK Manager, signed in with a Garmin account, with an SDK and
the Forerunner 165 downloaded (the same set-up as
[hangten-garmin](https://github.com/tomkp/hangten-garmin)):

```sh
brew install --cask connectiq-sdk-manager
```

```sh
scripts/sim.sh         # the data field on the simulator
scripts/sim.sh demo    # with a made-up run, for screenshots
scripts/test.sh        # the unit tests, on the simulator
scripts/build.sh       # bin/DotRun-fr165.prg for the watch (fr165m for the Music)
scripts/package.sh     # bin/DotRun.iq for the Connect IQ store
```

The simulator's activity doesn't move, so `sim.sh demo` builds in
`source/Demo.mc` in place of the activity's numbers.

Every build is signed with `developer_key.der`, which `scripts/key.sh` makes
the first time. It's kept out of git; keep a copy, as the Connect IQ store
only takes updates signed with the key an app was first uploaded with.

`scripts/icon.py` draws the launcher icon (it needs Pillow).

### Onto the watch

Plug the watch in and copy `bin/DotRun-fr165.prg` (from `scripts/build.sh`)
into its `GARMIN/APPS` folder, then unplug it. If the watch doesn't show up in
Finder, it's connecting over MTP, and [OpenMTP](https://openmtp.ganeshrvel.com)
will copy the file. Then, in the settings of an activity like Run, edit or
add a data screen, set its layout to one field, and pick Dot Run from the
Connect IQ fields.

## How it's built

```
source/
  DotRunView.mc  the data field: four slots, or one in a smaller layout
  Layout.mc      where the slots go, and the biggest dots each value fits
  Fields.mc      what a slot can show, and its value as the screen shows it
  Run.mc         the activity's numbers, once a second
  Readings.mc    ...from the activity's Activity.Info
  Demo.mc        a made-up run for `sim.sh demo`
  Format.mc      times, distances and paces
  Settings.mc    which field each slot shows, and the watch's menus to pick
  Dots.mc        the dot engine from Dot Face, a port of Dot Deck's dots.c:
                 palette, dot sizes, 5x7 text, dotted rules
  Font.mc        the 5x7 glyph table from Dot Deck's font5x7.c (Adafruit GFX, BSD)
```

The activity hands the field its numbers once a second, and the field draws
them as anti-aliased `fillCircle` dots on a grid of dot centres, around 450
a frame. It uses about 15 kB of the 252 kB a data field gets. Each value's
room is the part of its slot inside the round screen, worked out from the
circle at the value's top or bottom, whichever is farther out.
