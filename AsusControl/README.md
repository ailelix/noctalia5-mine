# ASUS Control

Noctalia v5 bar widget for ASUS laptop fan profiles and graphics modes.

## Plugin

| Field | Value |
| --- | --- |
| ID | `ailelix/asus-control` |
| Bar widget | `widget` |
| Panel | `panel` |
| Service | `service` |

## Requirements

- `asusctl`
- `supergfxctl` with `supergfxd` enabled
- `niri`

## Usage

Add the `ASUS Control` widget to a Noctalia bar. The widget uses the `settings`
glyph and opens an attached panel containing:

- Quiet, Balanced, and Performance fan-profile buttons.
- Integrated and Hybrid graphics-mode buttons.

The active mode uses Noctalia's primary button color. Fan state is refreshed
after a change and every three seconds while idle.

After a successful graphics-mode change, the current button remains selected
and graphics polling stops for the rest of the session. The plugin then runs
`niri msg action quit` without `--skip-confirmation`, so Niri displays its normal
logout confirmation. If the confirmation is cancelled, clicking the requested
mode opens the confirmation again without rerunning `supergfxctl`.

The panel can also be toggled from a terminal:

```sh
noctalia msg panel-toggle ailelix/asus-control:panel
```

## Commands

The service uses these commands:

```text
asusctl profile get
asusctl profile set Quiet|Balanced|Performance
supergfxctl -g
supergfxctl -m Integrated|Hybrid
niri msg action quit
```
