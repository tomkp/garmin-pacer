# Pacer

A data field for races on the Garmin Forerunner 165 (and 165 Music): four
numbers in type big enough to read at a glance, and a plan to pace the race
by. The plan is 5K sections, each a few seconds faster than the last, shown
as a ring round the edge, with average pace and each 5K blue ahead of the
plan, green on it and hot orange behind it.

![On the plan](screenshots/run.png) ![Behind](screenshots/run-behind.png)

![Ahead](screenshots/run-ahead.png) ![Paused](screenshots/run-paused.png)

Two thirds of a half marathon, 14.20 km in 1:05:25, averaging 4:36 a km.
Against a 4:34 target 3 seconds faster each 5K (4:39, 4:36, 4:33...) it's
on the plan, though the first 5K went out fast, in blue, and the third is
going slow, in hot orange. Against a 4:30 target it's behind, and against
4:40 ahead. Last, paused: the timer turns hot orange, and pace, standing
still, is a dim `--`.

The numbers are in Roboto Condensed Bold, which the watch has built in as a
scalable font, in white, grey and a hot orange on the AMOLED's true black,
with dotted rules between them, as on
[Dot Face](https://github.com/tomkp/garmin-dots).

## Putting it on your watch

Pacer isn't in the Connect IQ store yet, so you copy it onto the watch
over USB.

### 1. Download it

From the [latest release](https://github.com/tomkp/garmin-pacer/releases/latest),
download `Pacer-fr165.prg` for the Forerunner 165, or `Pacer-fr165m.prg`
for the 165 Music.

### 2. Copy it to the watch

Plug the watch in and copy the file into its `GARMIN/APPS` folder, then
unplug it. If the watch doesn't show up in Finder, it's
connecting over MTP, and [OpenMTP](https://openmtp.ganeshrvel.com) will copy
the file.

### 3. Add it to a data screen

On the watch, in the settings of an activity like Run, edit or add a data
screen, set its layout to one field, and pick **Pacer** from the Connect IQ
fields.

It's made for a one-field layout, where it has the whole screen. In a
smaller part of a data screen it shows only the top slot's field, fitted
to that part.

### 4. Set a target

The target pace is off to begin with, and with no target there's no plan,
no ring and no colours: only the four numbers. To set one, see
[Changing the fields and the plan](#changing-the-fields-and-the-plan).

## What it shows

| | Shows, to begin with |
|---|---|
| **Top** | **AVG PACE**, over the run: judged against a target pace, if there is one |
| **Middle left** | **PACE**, now |
| **Middle right** | **DISTANCE** |
| **Bottom** | **TIMER**, the activity's timer, across the screen to keep it big past the hour |

Each slot can show any of: timer, distance, pace, average pace, lap time, lap
distance, lap pace, heart rate, average heart rate, cadence, the time of
day and the plan's target pace for this 5K. Distances and paces are in km
or miles, as the watch is set.

Every value is drawn as big as fits its room on the round screen: digits
72px tall at the top and bottom, about 5.6mm, and 65px in the middle, where
a pace like `4:44` fills the width first. Longer values shrink to fit: a
timer past the hour to 60px, a two-figure distance like `21.10` to 51px.
The labels are small grey capitals, to leave the values the room. The timer
turns hot orange while it's paused, and a field with no reading (pace
standing still, heart rate with no sensor) is a dim `--`.

### The plan

With a target pace set, Pacer plans the race in 5K sections, each a few
seconds a km faster than the one before, for a negative split, centred on
the target so the race as a whole averages it. A 4:34 half marathon 3
seconds faster each 5K runs them at 4:39, 4:36, 4:33 and 4:30, and the last
1.1 km at 4:27. Even, to begin with, runs it all at the target.

Average pace is judged against the plan by the clock: the run's time
against the plan's for the same distance. Within 10 seconds of it either
way it's green, more than 10 seconds ahead it's blue, and more than 10
behind it's hot orange. That's lenient early, when 10 seconds is a lot of
pace (at 2 km, 5 seconds a km), and strict late, when it isn't (at 20 km,
half a second a km). With a negative split, going out at the target pace is
blue: too fast for the plan.

The ring round the edge is the race's 5K sections, clockwise from the top,
each as long as its distance, so a half marathon's last 1.1 km is a short
one. It fills as the run goes, each section in the colour of how it's
going, or went, against its own pace, by the same 10 seconds; the rest is
dim. The target field, if a slot shows it, is the pace for the 5K you're in.

It all goes by the watch's distance, which GPS usually measures long over a
race: a half marathon often comes to 21.3 or 21.4 km. The watch then
reaches 21.1 km before the finish, and the plan goes on past it at the last
section's pace. At 21.4 km, a 4:34 average on the watch finishes in about
1:37:45, and 4:38 in about 1:39:10, inside 1:40.

The target and the split are in the watch's pace units, a km or a mile; the
sections are 5 km either way.

### Changing the fields and the plan

On the watch: in the activity's settings, Garmin puts a data field's
settings under **Connect IQ**. There, Pacer lists the four slots, the
target pace, the negative split and the race:

- each **slot** opens the list of fields;
- the **target** opens its minutes, then its seconds, or Off;
- the **negative split** opens Even or 1 to 10 seconds faster each 5K, each
  with the 5K paces it makes of the target;
- the **race** opens 5K, 10K, half marathon (to begin with) and marathon.

From the phone, the Connect IQ app has the same settings (the target and
the split as numbers of seconds, 274 for 4:34), but only for an app
installed from the store, not for a `.prg` copied onto the watch.

## Building it yourself

The scripts are for macOS.

### Set up Garmin's SDK (once)

```sh
brew install --cask connectiq-sdk-manager
```

Then open **SDK Manager** and:

1. sign in with a Garmin account (a free one will do);
2. under **SDKs**, download the latest Connect IQ SDK and set it as the
   current one;
3. under **Devices**, download **Forerunner 165** and **Forerunner 165
   Music**.

The SDK's compiler needs Java. If `java -version` finds none,
`brew install --cask temurin` installs one.

### Build it

```sh
git clone https://github.com/tomkp/garmin-pacer.git
cd garmin-pacer
scripts/build.sh           # bin/Pacer-fr165.prg, for the Forerunner 165
scripts/build.sh fr165m    # bin/Pacer-fr165m.prg, for the 165 Music
```

The first build makes `developer_key.der`, the key every build is signed
with. It's kept out of git. Keep a copy if you mean to put a build of your
own in the Connect IQ store, which only takes updates signed with the key
an app was first uploaded with.

Then copy `bin/Pacer-fr165.prg` to the watch as above.

## Working on it

```sh
scripts/sim.sh         # the data field on the simulator
scripts/sim.sh demo    # with a made-up run, for screenshots
scripts/test.sh        # the unit tests, on the simulator
scripts/package.sh     # bin/Pacer.iq for the Connect IQ store
```

The simulator's activity doesn't move, so `sim.sh demo` builds in
`source/Demo.mc` in place of the activity's numbers. On the simulator,
Settings → Trigger App Settings opens the watch's menu, Settings → Units
Display switches between km and miles, and Data Fields → Layout tries the
smaller layouts.

`scripts/icon.py` draws the launcher icon (it needs Pillow).

### How it's built

```
source/
  PacerView.mc   the data field: four slots, or one in a smaller layout
  Layout.mc      where the slots go, and the biggest size each value fits
  Fields.mc      what a slot can show, and its value as the screen shows it
  Plan.mc        the race in 5K sections, and the run against it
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

## Licence

[MIT](LICENSE).
