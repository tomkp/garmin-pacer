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

**[tomkp.github.io/garmin-pacer](https://tomkp.github.io/garmin-pacer/)** · **[Install it](#install-it)** · [Set it up for a race](#set-it-up-for-a-race) · [What it shows](#what-it-shows) · [Building it yourself](#building-it-yourself)

## Install it

Pacer is in Garmin's Connect IQ store:
**[Pacer on the Connect IQ store](https://apps.garmin.com/apps/f8f82acb-a014-4e24-a1ed-cdaf201396f5)**.

**1. Install it from your phone**

Open that link on your phone, or search for **Pacer** in Garmin's Connect
IQ app, and install it. It goes onto the watch the next time the watch
syncs with the phone.

**2. Add it to a data screen**

On the watch, open the settings of an activity like **Run** and go to
**Data Screens**. Add a screen (or edit one), set its **layout** to **one
field**, and for that field pick **Connect IQ** → **Pacer**.

Pacer is made for a one-field layout, where it has the whole screen. In a
smaller part of a data screen it shows only the top slot's field.

Start a run and scroll to that screen, and it shows average pace, pace,
distance and the timer. The plan, the ring and the colours need a target
pace: see [Set it up for a race](#set-it-up-for-a-race).

### Without the store, over USB

The same app can go onto the watch from a computer. Installed this way,
its settings are only on the watch, not in the phone app.

**1. Download the file for your watch**

| Your watch | Download |
|---|---|
| Forerunner 165 | [Pacer-fr165.prg](https://github.com/tomkp/garmin-pacer/releases/latest/download/Pacer-fr165.prg) |
| Forerunner 165 Music | [Pacer-fr165m.prg](https://github.com/tomkp/garmin-pacer/releases/latest/download/Pacer-fr165m.prg) |

The Music is the model that can store songs. The model's name is on the
box, and on the watch under Settings → System → About.

**2. Plug the watch into the computer**

- **Windows:** the watch shows up in File Explorer, like a USB stick.
- **Mac:** the watch doesn't show up in Finder. Install
  [OpenMTP](https://openmtp.ganeshrvel.com) (free), open it, and the watch
  appears on the right-hand side.

**3. Copy the file into the watch's `GARMIN/APPS` folder**

Drag the `.prg` file you downloaded into `GARMIN` → `APPS`. Then eject the
watch and unplug it, and add Pacer to a data screen as above.

If it isn't in the list, the file is probably the one for the other
model: delete it from `GARMIN/APPS` and copy the right one. To remove
Pacer, delete `Pacer-fr165.prg` (or `-fr165m`) from `GARMIN/APPS` the same
way you copied it.

## Set it up for a race

The plan has three settings: the **race**, a **target pace** and a
**negative split**. They're on the watch, in the same activity
settings as the data screens, under **Connect IQ** (where Garmin puts a
data field's settings) → **Pacer**.

With no target pace there's no plan, no ring and no colours, only the four
numbers.

### What target pace to set

The watch's GPS nearly always measures a race a little long: a 5K comes
out around 5.05 km and a half marathon around 21.3 or 21.4 km. Pacer goes
by the watch's distance, so set the target **3 or 4 seconds a km quicker**
than your goal works out to on paper.

| Goal | Pace on paper | Set the target to |
|---|---|---|
| 5K in 20:00 | 4:00 /km | **3:57** |
| 5K in 25:00 | 5:00 /km | **4:57** |
| 5K in 30:00 | 6:00 /km | **5:56** |
| 10K in 50:00 | 5:00 /km | **4:57** |
| Half in 1:30 | 4:16 /km | **4:12** |
| Half in 1:45 | 4:59 /km | **4:55** |
| Half in 2:00 | 5:41 /km | **5:37** |

Those leave only a few seconds to spare. Take off another second or two
if the course has a lot of corners or tall buildings.

### Example: a half marathon in 1:45

| Setting | Choose |
|---|---|
| **Race** | Half marathon |
| **Target pace** | `4:__`, then `4:55` |
| **Negative split** | -3 sec each 5K |

The negative split menu shows the paces each choice gives you, so you can
see the plan before you pick it. This one is:

| Section | 0 to 5 km | 5 to 10 | 10 to 15 | 15 to 20 | Last 1.1 km |
|---|---|---|---|---|---|
| Pace | 5:00 | 4:57 | 4:54 | 4:51 | 4:48 |

In the race, the ring round the edge has five sections, the last one
short. Run the first 5K at 5:00 and keep average pace, at the top, green.
Blue in the first few kilometres is too fast for the plan, and hot orange
is behind it. For one pace throughout, choose **Even**.

### Example: a 5K in 25:00

| Setting | Choose |
|---|---|
| **Race** | 5K |
| **Target pace** | `4:__`, then `4:57` |
| **Negative split** | Even |

A 5K is a single section, so there's nothing to split and the ring is one
arc that fills as you run. The plan is the target pace throughout, and average
pace stays green while the run is within 10 seconds of it.

A 10K is two sections, so a negative split there makes the second 5K
quicker than the first.

### Changing what the four slots show

The same menu lists the four slots (top, middle left, middle right,
bottom). Each can show any of: timer, distance, pace, average pace, lap
time, lap distance, lap pace, heart rate, average heart rate, cadence, the
time of day and the plan's target pace for this 5K. With a negative split,
**Target pace for this 5K** in one of the slots shows the pace the plan
wants for the section you're in.

Installed from the store, Pacer's settings are also in the Connect IQ app
on your phone, with the target and the split as numbers of seconds (295
for 4:55). They aren't there for a file copied onto the watch.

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

## Building it yourself

You only need this to change the code. The scripts are for macOS.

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

Then copy `bin/Pacer-fr165.prg` to the watch as in [Install it](#install-it).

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

## For agents

Notes for an AI agent setting this up for someone.

- It's a Connect IQ data field in Monkey C, for the devices `fr165`
  and `fr165m` only.
- It's in the Connect IQ store at
  `https://apps.garmin.com/apps/f8f82acb-a014-4e24-a1ed-cdaf201396f5`,
  installed from Garmin's Connect IQ phone app.
- To install without the store, download `Pacer-fr165.prg` or
  `Pacer-fr165m.prg` from
  `https://github.com/tomkp/garmin-pacer/releases/latest/download/` and copy it
  to `GARMIN/APPS` on the watch, which mounts over MTP (not as a disk on
  macOS).
- Building needs macOS, with Garmin's SDK Manager, an SDK and both devices
  downloaded, and Java. `scripts/build.sh [fr165|fr165m]` writes
  `bin/Pacer-<device>.prg`; `scripts/test.sh` runs the unit tests on the
  simulator; `scripts/sim.sh demo` runs it there with made-up data.
- `developer_key.der`, which `scripts/key.sh` makes on the first build,
  stays out of git.
- The settings are the properties `Top`, `Left`, `Right`, `Bottom` (field per slot), `TargetPace` (seconds a km or mile, 0 for off), `NegativeSplit` (0 to 10 seconds faster each 5K) and `Race` (5000, 10000, 21098 or 42195 metres), in `resources/settings/`. On a sideloaded build they can only be changed from the watch's menu.

## Licence

[MIT](LICENSE).
