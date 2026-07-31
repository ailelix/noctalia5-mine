# OneDark Palette

Personal Noctalia v5 color palette based on
[`olimorris/onedarkpro.nvim`](https://github.com/olimorris/onedarkpro.nvim).
It matches the `onedark` and `onelight` themes at commit
`f5fddfd5122fe00421e199151ae4fe8571a02898`.

## Files

- `OneDark.json`: Noctalia v5 palette with dark and light modes.

## Dark color mapping

| Noctalia role | OneDark color | Purpose |
| --- | --- | --- |
| Primary | `#61afef` | Blue primary actions |
| Secondary | `#c678dd` | Magenta secondary accents |
| Tertiary | `#98c379` | Green success and tertiary accents |
| Error | `#e06c75` | Red errors and destructive actions |
| Surface | `#282c34` | Main background |
| Surface variant | `#2d313b` | Cursor-line and alternate surfaces |
| On surface | `#abb2bf` | Main foreground |
| Hover | `#56b6c2` | Cyan interactive highlight |
| Outline | `#5c6370` | Borders and selection background |

The dark colors in `~/.config/alacritty/alacritty.toml` exactly match the
repository's generated `extras/alacritty/onedarkpro_onedark.toml`; only the
local font and window settings differ. Both terminal sections are copied from
the repository's generated Alacritty extras. Noctalia's additional semantic
surface colors use the themes' core and generated editor colors.

## Install

Import `OneDark.json` from Noctalia's color-scheme settings and select
`OneDark` as the active palette.
