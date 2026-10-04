# Pacer

A data field for runs on the Garmin Forerunner 165 (and 165 Music): four
fields in type big enough to read at a glance, for a data screen of its own,
with average pace green or orange against a target pace.
The numbers are in Roboto Condensed Bold, which the watch has built in as a
scalable font, in white, grey and a hot orange on the AMOLED's true black,
with [Dot Deck](https://github.com/tomkp/waveshare-dot-deck)'s palette and its dotted rules between
them, as on Dot Face (garmin-dots).

![On target](screenshots/run.png) ![Behind](screenshots/run-behind.png) ![Paused](screenshots/run-paused.png)

`scripts/sim.sh demo` on the simulator, at the watch's 390 by 390: two
thirds of a sub-1:40 half marathon, averaging 4:39 a km. Against a 4:40
target pace that's on track, and against 4:35 it's behind. On the right,
paused: the timer turns hot orange, and pace, standing still, is a dim `--`.

| | Shows, to begin with |
|---|---|
| **Top** | **AVG PACE**, over the run: judged against a target pace, if there is one |
| **Middle left** | **PACE**, now |
| **Middle right** | **DISTANCE** |
| **Bottom** | **TIMER**, the activity's timer, across the screen to keep it big past the hour |

Each slot can show any of: timer, distance, pace, average pace, lap time, lap
distance, lap pace, heart rate, average heart rate, cadence and the time of
day. Distances and paces are in km or miles, as the watch is set.

Every value is drawn as big as fits its room on the round screen: digits
72px tall at the top and bottom, about 5.6mm, and 67px in the middle, where
a pace like `4:44` fills the width first. Longer values shrink to fit: a
timer past the hour to 61px, a two-figure distance like `21.10` to 52px. The labels are small grey capitals, to
leave the values the room. The timer turns hot orange while it's paused,
and a field with no reading (pace standing still, heart rate with no
sensor) is a dim `--`.

It's made for a one-field layout, where it has the whole screen. In a
smaller part of a data screen it shows only the top slot's field, fitted
to that part.

### Target pace

With a target pace set, average pace is green while it's on the target or
faster, and hot orange while it's behind, as in the first two pictures. It's
judged on the number shown, so `4:40` against a 4:40 target is green and
`4:41` is orange. A sub-1:40 half needs 4:44 a km; a 4:40 target finishes
in about 1:38:30, which leaves room for the watch's distance running a
little long, as GPS distance usually does over a race. The target is
in the watch's pace units, a km or a mile, and it's off to begin with.

### Changing the fields and the target

On the watch: in the activity's settings, Garmin puts a data field's
settings under **Connect IQ**. There, Pacer lists the four slots and the
target pace. Each slot opens the list of fields; the target opens its
minutes, then its seconds in steps of 5, or Off. From the phone, the
Connect IQ app has the same settings (the target as a number of seconds,
280 for 4:40), but only for an app installed from the store, not for a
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
scripts/build.sh       # bin/Pacer-fr165.prg for the watch (fr165m for the Music)
scripts/package.sh     # bin/Pacer.iq for the Connect IQ store
```

The simulator's activity doesn't move, so `sim.sh demo` builds in
`source/Demo.mc` in place of the activity's numbers.

Every build is signed with `developer_key.der`, which `scripts/key.sh` makes
the first time. It's kept out of git; keep a copy, as the Connect IQ store
only takes updates signed with the key an app was first uploaded with.

`scripts/icon.py` draws the launcher icon (it needs Pillow).

### Onto the watch

Plug the watch in and copy `bin/Pacer-fr165.prg` (from `scripts/build.sh`)
into its `GARMIN/APPS` folder, then unplug it. If the watch doesn't show up in
Finder, it's connecting over MTP, and [OpenMTP](https://openmtp.ganeshrvel.com)
will copy the file. Then, in the settings of an activity like Run, edit or
add a data screen, set its layout to one field, and pick Pacer from the
Connect IQ fields.

## How it's built

```
source/
  PacerView.mc   the data field: four slots, or one in a smaller layout
  Layout.mc      where the slots go, and the biggest size each value fits
  Fields.mc      what a slot can show, and its value as the screen shows it
  Run.mc         the activity's numbers, once a second
  Readings.mc    ...from the activity's Activity.Info
  Demo.mc        a made-up run for `sim.sh demo`
  Format.mc      times, distances and paces
  Settings.mc    which field each slot shows and the target pace, and the
                 watch's menus to pick them
  Type.mc        the watch's Roboto Condensed Bold, at any size
```

The activity hands the field its numbers once a second. Each value's room
is the part of its slot inside the round screen, worked out from the circle
at the top or bottom of its digits, whichever is farther out; its width is
measured at one size and scaled, to find the biggest size that fits. A
font size on the watch is the font's whole height, so Roboto's digits stand
0.62 of it, measured on the simulator, rather than the 0.711 of its em.
