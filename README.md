# taomarchy-fooyin-size

Makes fooyin's whole interface (text, icons, buttons, rows) the same size as
the rest of the desktop, and puts it in the Omarchy font.

- fooyin already follows the monitor scale. What made it look too big is its
  font: Qt apps on Omarchy use 11 pt (`~/.config/qtengine/config.json`), while the
  rest of the desktop uses the GTK font, 9 pt times a text scaling factor of
  0.91.
- fooyin has no setting for the size of its interface, so `bin/fooyin` starts
  it with `QT_SCALE_FACTOR` set to the ratio of the two (0.74 with those sizes). The ratio is computed at every start, so it follows a change of
  either font.
- It works on top of the monitor scale: fooyin still gets larger and smaller
  with each screen.
- The font is the Omarchy font, the one `omarchy font set` chooses and the
  bar, the menus and the terminal use (JetBrains Mono Nerd Font unless you changed it). Qt apps
  get Adwaita Sans instead, so `bin/fooyin` copies the Qt settings to
  `~/.cache/fooyin-size/qtengine.json` with the font family replaced and
  points fooyin alone at the copy (`QTENGINE_CONFIG`). The copy is rewritten
  at every start, so it follows a change of the Omarchy font or of the Qt
  settings.
- Other Qt apps are not touched.

## Install

```sh
git clone https://github.com/praxis-dev/taomarchy-fooyin-size ~/.local/share/taomarchy-fooyin-size
cd ~/.local/share/taomarchy-fooyin-size
./install.sh            # link ~/.local/bin/fooyin to bin/fooyin
./install.sh --remove   # remove the link
```

Applies the next time fooyin starts. `~/.local/bin` must come before
`/usr/bin` in `PATH`, which it does on Omarchy, for the app list, the file
manager and the terminal alike. Needs `jq`, `gsettings` and `fc-match`.

## Use

```sh
fooyin --scale-factor      # print the factor in use
FOOYIN_SCALE=0.9 fooyin    # start once with another factor
fooyin --font              # print the font family in use
FOOYIN_FONT=Inter fooyin   # start once with another font
FOOYIN_FONT= fooyin        # start once with the Qt font (Adwaita Sans)
```

## Test

```sh
tests/run.sh
```
