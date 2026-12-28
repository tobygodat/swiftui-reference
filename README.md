# swiftui-reference

Small Swift programs, and recordings of what Apple's frameworks do when those programs run. If you are writing a SwiftUI, Combine or Foundation replacement for another platform, you can check it against these recordings without a Mac.

GitHub's Mac runner builds every program with Xcode, plays its steps in the iOS Simulator and writes JSON. This repository holds only our own programs and the text and numbers they produced: no Apple files and no screenshots. The pictures in `drawings/` are by another program; [their notes](drawings/README.md) say which.

## Compare your trace

You need Python 3 and nothing else.

```sh
python3 compare.py trace.json recordings/Studio.add.json
python3 compare.py output.txt recordings/CombineOrder.main.json
```

The first form compares screens, the second compares printed lines. The command names the first difference:

```
step 0 start, item 4, label: Linux 'Made 0', Apple 'Made 2'
```

It exits 0 when they agree, 1 when they differ and 2 when it cannot compare them.

A screen trace looks like this. Leave out steps that only check something if you like; every screen you include is compared with the same step number in the recording.

```json
{"completed": 1, "frames": [
  {"step": 0, "tree": [{"kind": "column", "children": [
    {"kind": "text", "title": "0 prints"},
    {"kind": "button", "title": "Add"}]}]}
]}
```

Text, buttons, toggles and fields are compared in order: kind, label, enabled state, and the value of toggles and fields. Frames and other kinds are in the recordings but are not compared.

## Add a case

1. Write `cases/Name.swift`. A program with a view is shown on screen; the last `struct …: View` in the file is the root, unless the file has its own `@main` app. A program without a view just runs and prints. Import anything in the iOS SDK.
2. Write `cases/Name.json`: scenario names, each with a list of steps. A program without a view has `{"main": []}`.
   A case that needs a font or another open file lists it in `cases/Name.files`, one `SHA-256 URL` on each line. The run downloads the files into the app; they are not kept here.
3. Push it to a branch and open a pull request. The run fails because the recording is missing, and keeps it as the `recordings` artifact.
4. Read the recording, copy it to `recordings/` and commit it. The next run checks that it repeats.

| Step | What it does |
| --- | --- |
| `["tap", "Add"]` | Presses the button or link, or switches the toggle, with that label. With several of them, `["tap", "Add", "2"]` presses the second from the top |
| `["touch", "Card"]` | Touches the middle of the element with that label with a real finger, sent by a UI test |
| `["touch", "Card", "100 0"]` | Touches the point that many points right of and below its middle |
| `["touch twice", "Card"]` | Touches it twice quickly |
| `["press", "Card", "0.5"]` | Holds the finger there for that many seconds |
| `["drag", "Card", "60 20"]` | Moves the finger from there by that many points right and down. A third number holds it still for that many seconds first |
| `["pull", "Card", "0 -60 40"]` | Moves the finger as `drag` does, at the speed of the third number, then holds it still for half a second before it lifts, so that nothing keeps moving. A fourth number holds it still for that many seconds first, as dragging and dropping needs |
| `["pinch", "Card", "2 45"]` | Puts two fingers beside each other, 50 points from its middle, and moves them until their distance is that many times as large and turned by that many degrees clockwise. They move evenly for a second |
| `["color", "Card", "20 -5"]` | Records the color of one pixel of the simulator's screen, that many points right of and below the middle of the element. `["color", "screen", "20 400"]` counts from the top left corner |
| `["ink", "Card"]` | Records the color in the frame of the element that differs most from its most common color, such as the color of its letters |
| `["line", "Card", "25.8"]` | Records every color along one row of pixels across the element's frame, that many points below its middle, each after the point where it starts. `["line", "screen", "846"]` reads the whole width at that height |
| `["enter", "Street", "Avenue"]` | Replaces the text of the field with that placeholder, or the text editor with that label |
| `["expect", "2 prints"]` | Fails unless the text is on the screen |
| `["eventually", "Sent", "2000"]` | Waits until the text is on the screen, and fails after that many milliseconds. The whole scenario has 240 seconds |
| `["absent", "2 prints"]` | Fails if the text is on the screen |
| `["value", "Open", "on"]` | Fails unless the toggle or field has that value |
| `["scroll", "300"]` | Moves the first scroll view that can scroll by that many points, within its limits |
| `["action", "Row", "Delete"]` | Runs that accessibility action of the element, which is how VoiceOver reaches swipe actions |
| `["slide", "Speed", "0.7"]` | Moves the slider with that label to that part of its track, 0 to 1, with the events of a finger |
| `["adjust", "Speed", "up"]` | Raises or lowers (`"down"`) a slider as VoiceOver does, or steps a stepper once |
| `["pick", "Day", "1790300000"]` | Sets the date picker in the row of that label to that second since 1970 |
| `["select", "Row"]` | Selects the list row that holds the element, or deselects it where several can be selected |

Use `print` to record events, counts and values. Start a line with `~` when Apple does not keep a fixed order: neighbouring `~` lines are sorted before they are saved or compared. Apple sometimes evaluates a `body` that it skips in another run. For a case about that, record it several times and join the runs with `python3 merge.py recordings run1 run2 run3`: lines only some runs printed go in `sometimes`, and a comparison accepts them or their absence. Otherwise print only the first evaluation, as `ListRows` does.

## Read a recording

Each file names the hashes of its source and steps, the Xcode, SDK, Swift, runtime and device, and the Swift language mode. A program that Swift 6 mode rejects is built in Swift 5 mode, and `swift6Errors` says why.

Every step has the lines printed since the step before and the elements on the screen, top to bottom, with frames in points as `[x, y, width, height]`. `title` is text in a navigation bar, and `element` is anything else with an accessibility label. The navigation bar's back button is always labelled `Back`; its `value` is the label Apple gives it. Pressing it pops the navigation controller, because that button refuses an accessibility press. `EditButton` refuses it too, so the recorder runs the action of its bar button item.

A selected element, such as a tab, a segment or a list row, has the value `selected`. The dots of a page control have no label on iOS; the recording calls them `page dots`, with a value such as `2 of 3`. An element with accessibility actions of its own or of its list row lists their names in `actions`. `select` asks the list's delegate as a touch would, but it is not a touch. Tabs also refuse an accessibility press, so the recorder sets the selected index of the tab bar controller instead. Pressing the tab that is already selected therefore does nothing here, which says nothing about a finger.

While a sheet, cover, alert or dialog is up, the recording leaves out what it hides from accessibility behind it.

Only `volatile` may change between two runs of the same commit: the time, duration, run, commit and runner image. The run fails if anything else does.

## Score pictures

A recording holds no colors, shadows or shapes. `drawings/` has pictures of our cases drawn by vphone-linux on Linux. Run the workflow by hand with `pictures` on, and a Mac plays the same steps, compares each picture with the simulator's screen, and uploads scores. The simulator's screen goes to a disk made of memory, is deleted once it is read, and never leaves the Mac. A check refuses to upload anything but names and numbers.

```sh
python3 pictures/worst.py scores.json            # the screens and elements that look least like Apple's
python3 pictures/worst.py scores.json --case Tabs --text
python3 pictures/draw.py path/to/vphone-linux    # draws the pictures again
```

100 means identical. Lower scores say how much of the difference is position, shape or color; [score.py](pictures/score.py) defines them. Before scoring, each run plays a screen with four deliberate mistakes and fails unless the scores notice them. Read text apart from the rest: it is drawn with Inter, which is not Apple's font, so it never reaches 100. A score measures likeness and has no pass mark. The status bar and home indicator are left out.

## Limits

- Elements come from the accessibility tree. Colours, fonts, images, animation and shapes without a label are not recorded.
- `tap` presses through accessibility, which can differ from a finger. Use the finger steps, `touch` to `pinch`, for gestures, hit testing and menu items. Nothing types on the keyboard.
- A screen is recorded once it stops changing, so nothing says how long a change took.
- This is one device and one iOS version. An observation is not a promise by Apple.

## Run it on your own Mac

`python3 record.py Studio --out new` needs Xcode with the iOS 27.2 runtime. It makes its own simulator and deletes it afterwards. Set `RUNTIME` for another iOS version.
