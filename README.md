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
| Dim-It blink | Receives the current blink phase from Dim-It's shared idle timer while its bar-color timer or manual test is active. The active color pair is white/black normally and gray/black while the display is dimmed. |
| Clock precision | Uses `SystemClock` at minute precision. It has no seconds formats or the upstream `WallClock` suspend/wake resync behavior. |
| Calendar language | Calendar labels are English literals. Date strings use Qt's system locale; they do not follow Omarchy's live translation catalog. |
| Popup placement | Centers the calendar over the bar and suppresses center-hover reveal while the calendar is open. |
| Vertical bar spacing | Uses a compact `0.69` icon-slot line height for stacked clock text. |

The clone retains the upstream calendar, format cycling, week-start setting,
and lifetime/year progress features. Its `moduleName` and IPC target remain
`omarchy.clock` to keep the built-in clock's saved settings and shell commands
compatible. The manifest id is `zm.clock`; enable it as a replacement for the
built-in widget rather than loading both at once.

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
- **Dim-It:** optional for the clock itself; required for clock blinking. Keep
  the `Dim-It > Blink Clock` setting enabled. The widget requests current
  status once when it loads, then receives `barTimerIdle`, `testDimActive`,
  `isDimmed`, `blinkClockEnabled`, and `blinkPhase` through its `omarchy.clock`
  IPC handler. Dim-It owns the only blink timer. If Dim-It is absent or
  inactive, the clock uses the normal bar foreground.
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

## License and attribution

This clone is derived from Omarchy's clock plugin. The upstream Omarchy project
is MIT-licensed; the upstream copyright and license notice are retained in
[`LICENSE`](LICENSE). The clone-specific changes are documented above.
