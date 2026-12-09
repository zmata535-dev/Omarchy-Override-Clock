# Omarchy Override Clock (My Clock)

A downstream clone of Omarchy's built-in `omarchy.clock`, published as a
standalone bar-widget plugin with the plugin id `zm.clock`.

The upstream source lives in [`shell/plugins/panels/clock/`](https://github.com/omacom/omarchy/tree/quattro/shell/plugins/panels/clock/)
inside [omacom/omarchy](https://github.com/omacom/omarchy). This repository
contains only the clock plugin, not a fork of the full Omarchy repository.
The manifest's `omarchy.clonedFrom` field and the `upstream` Git remote record
the relationship to `omarchy.clock`.

## What differs from the built-in clock

| Area | This clone |
| --- | --- |
| Bar color | Uses the exact `bar.barForeground` color that Omarchy's glyph buttons and status indicators use, instead of the separate urgent/active accent. |
| Clock precision | Uses `SystemClock` at minute precision while not blinking and second precision while blinking. The display formats do not show seconds. |
| Calendar language | Calendar labels are English literals. Date strings use Qt's system locale; they do not follow Omarchy's live translation catalog. |
| Popup placement | Centers the calendar over the bar and suppresses center-hover reveal while the calendar is open. |
| Vertical bar spacing | Uses a compact `0.69` icon-slot line height for stacked clock text. |

The clone retains the upstream calendar, format cycling, week-start setting,
and lifetime/year progress features. Its `moduleName` remains `omarchy.clock`
so it continues to use the built-in clock's saved settings. Its plugin id and
IPC target are `zm.clock`; use that target for clone-specific commands such as
blink control. Enable it as a replacement for the built-in widget rather than
loading both at once.

## Install

Use Omarchy's plugin installer so it can register the clone and replace the
built-in clock while retaining its bar placement and settings:

```sh
omarchy plugin add https://github.com/zmata535-dev/omarchy-override-clock.git --enable
```

If Omarchy already has a `zm.clock` plugin installed, update that existing
checkout with `omarchy plugin update zm.clock`.

## Dependencies and integrations

- **Omarchy shell / Quickshell:** required. The widget uses Omarchy's
  `BarWidget`, `WidgetButton`, `KeyboardPanel`, `PanelKeyCatcher`, theme
  singletons, plugin manifest, and shell IPC.
- **Omarchy timezone menu:** middle-click uses `omarchy-menu-timezone`.
- **No third-party runtime packages:** the clock and calendar math use the
  Omarchy/Quickshell APIs and the bundled `Model.js`.

## Controls

- Left-click: open or close the calendar.
- Right-click: cycle the clock format; the chosen format is saved in
  `shell.json`. Formats include a compact 24-hour `HHmm` display with no
  separator.
- Middle-click: open the timezone menu.
- Click the calendar's week heading to switch the week start.

## Blink modes

Call `omarchy-shell zm.clock setBlinkMode <mode>` to start a mode with its
default one-second phases. Mode `0` stops blinking and restores the normal bar
color. The QML `setBlinkMode` function also accepts optional integer phase
durations in seconds. Blinking starts on a `SystemClock` second tick; the clock
uses minute precision when blinking is off and second precision while blinking.
The IPC command accepts the mode only; optional durations are available to QML
callers. Valid durations are positive whole seconds.

| Mode | Color cycle |
| --- | --- |
| 1 | Black, then the normal bar color |
| 2 | Dark gray (`#404040`), then the normal bar color |
| 3 | Black (`#000000`), then dark gray (`#404040`) |
| 4 | Black (`#000000`), then light gray (`#B0B0B0`) |
| 5 | Gray (`#808080`), then dark gray (`#404040`) |
| 6 | Light gray (`#B0B0B0`), then dark gray (`#404040`) |
| 7 | Gray (`#808080`), then black (`#000000`) |
| 8 | Transparent, then gray (`#808080`) |
| 9 | Transparent, then the normal bar color |
| 10 | Transparent, then black (`#000000`) |
| 11 | Transparent, then light gray (`#B0B0B0`) |
| 12 | Transparent, then dark gray (`#404040`) |
| 13 | Transparent, then a newly randomized color each cycle |
| 14 | Random native color (normal, light gray, gray, dark gray, or black), then a newly randomized color |
| 15 | Selects a random mode from 1–14 when activated, then keeps running that mode |

Each phase lasts one second by default.

## License and attribution

This clone is derived from Omarchy's clock plugin. The upstream Omarchy project
is MIT-licensed; the upstream copyright and license notice are retained in
[`LICENSE`](LICENSE). The clone-specific changes are documented above.
