# Spotlight Menu

A macOS Spotlight-style take on the Omarchy menu. It replaces the built-in menu while enabled.

![Search bar with round buttons](screenshots/search.png)

![Results grouped by section](screenshots/results.png)

![Settings](screenshots/settings.png)

- Opens as a single search bar; results are grouped under Applications, Actions and Menus
- Round shortcut buttons beside the search bar: Applications, Files, Actions, Emoji (off by default), Settings
- List or grid view, compact mode, width, item size, corner radius, opacity, dim and animations
- Buttons can be turned on or off and reordered

## Install

    omarchy plugin add https://github.com/rafaelnuansa/omarchy-spotlight-menu.git --enable

## Remove

    omarchy plugin remove rafael.menu

Settings are kept in `~/.config/omarchy/rafael.menu.json`; delete that file to discard them.

## Keys

| Key | Action |
| --- | --- |
| `Ctrl+1`…`Ctrl+5` | Press the matching round button |
| `Ctrl+,` | Settings |
| `Esc` | Clear the search, then close |

## Dependencies

Omarchy 4.6+. The Files button opens `folio`, which Omarchy ships. No other packages.

Like the built-in menu it is cloned from, the plugin runs the commands your menu entries define (including `~/.config/omarchy/extensions/omarchy-menu.jsonc`).

## Test

    node test.js

## Credits

Based on Omarchy's `omarchy.menu` plugin, MIT, copyright David Heinemeier Hansson.
