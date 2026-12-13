# Lawliet Ultime

A GNOME-like desktop for Hyprland 0.57, configured in native Lua, with a cream
day palette and a navy night palette that switch on a schedule.

Version française : [README.fr.md](README.fr.md) · Versão portuguesa: [README.pt.md](README.pt.md)

![Lawliet Ultime, day mode](screenshots/jour.png)

Note: the comments in the config files, the messages of the scripts and the
on-screen keybinding help are written in French.

## 1. Gallery

| Day | Night |
|---|---|
| ![Day mode](screenshots/jour.png) | ![Night mode](screenshots/nuit.png) |

| Launcher | Minimized windows, shown over the dimmed desktop (`SUPER + SHIFT + H`) |
|---|---|
| ![Launcher](screenshots/lanceur.png) | ![Minimized windows](screenshots/fenetres-reduites.png) |

| Smart dock on an empty workspace | Keybinding help (`SUPER + F1`) |
|---|---|
| ![Dock](screenshots/dock.png) | ![Keybinding help](screenshots/raccourcis.png) |

| The palette | Folder colors (day: steel blue, night: gold) |
|---|---|
| ![The Lawliet palette, day and night](screenshots/palette.png) | ![Folder icons in day and night mode](screenshots/dossiers.png) |

The screenshots were taken in an isolated nested session, with a fresh home
folder and the kitty example from `exemples/`. The top bar is hidden until the
pointer touches the top edge, so it does not appear. The lock screen is the one
from Noctalia and is not shown: it cannot be captured.

## 2. What makes it different

Every point below can be checked in the code.

- **Native, modular Lua config.** `hyprland.lua` only loads ten small modules
  from `config/hypr/lawliet/`. One file, `preferences.lua`, holds the settings
  a user is expected to change (apps, keyboard, monitors, sizes, style).
- **Automatic day and night palette.** Noctalia switches the theme at 07:00 and
  19:00 (`[location]` in `config.toml`, no geolocation). A template rewrites
  `couleurs_auto.lua`, so Hyprland borders follow. GTK 3 and 4, Qt and kitty
  are recolored by Noctalia. A hook (`scripts/mode.sh`) switches the icon theme
  and swaps wallpapers that come in `name-jour` / `name-nuit` pairs.
- **One palette file.** All colors derive from
  `config/noctalia/palettes/Lawliet.json`. `outils/contraste.py` measures the
  WCAG contrast of every text and background pair and fails if one is too low.
- **A 3D ledge under each window, without patching Hyprland.** It is a sharp
  shadow with a vertical offset (`apparence.lua`).
- **Minimize, like GNOME.** Hyprland has no minimize, so `reduire.lua` parks
  windows in a special workspace. `SUPER + H` minimizes, and a restored window
  goes back to the workspace it came from.
- **Hidden bar, smart dock.** The top bar appears when the pointer touches the
  top edge. The dock is visible on an empty workspace and hides as soon as a
  window opens. Neither reserves screen space.
- **A display menu like Windows + P.** `SUPER + P` offers laptop only,
  duplicate, extend, external only (`ecrans.lua`). The four modes were tested.
  The config also turns the laptop panel back on if the external monitor is
  unplugged in "external only" mode, but that path was not tested with a real
  unplug.
- **Folder colors that follow the mode.** `outils/dossiers.py` builds two small
  icon themes that inherit from Papirus and only recolor the folders. Nothing
  is written to `/usr/share`.
- **Self-documenting keybindings.** Each bind is declared with its description,
  and `SUPER + F1` shows the list generated from those declarations.
- **Layout-independent workspace keys.** Workspaces 1 to 10 are bound by key
  position (`code:10` to `code:19`), so they work on AZERTY without Shift.
- **Two looks and a battery mode.** `SUPER + F2` toggles flat (3D ledge) and
  glass (blur, soft shadows). `SUPER + F3` turns off animations, blur and
  wobble. Both survive config reloads until the session ends.
- **Offline by default.** Noctalia runs with `offline_mode = true`, no
  telemetry, no plugins and no plugin sources.
- **An installer you can undo.** Dry run, dated backup of everything it
  replaces, a list of everything it creates, and an uninstall script.

## 3. Requirements

| | |
|---|---|
| Hyprland | **0.57 or newer**. The config is Lua only and the installer refuses older versions. Tested on 0.57.2. |
| Distribution | **Fedora 44**. It is the only one tested, and the installer only runs on Fedora (it uses `dnf` and `rpm`). |
| Shell | Noctalia 5.4.1, from the Fedora repositories. |
| Session | Started from GDM as "Hyprland (uwsm-managed)". GNOME stays installed and usable. |

Install Hyprland first (on the test machine it comes from this COPR):

```bash
sudo dnf copr enable lionheartp/Hyprland
sudo dnf install hyprland hyprland-uwsm
```

The installer then installs these packages itself, with one `sudo dnf install`:

```bash
sudo dnf install noctalia adw-gtk3-theme papirus-icon-theme qt6ct playerctl hyprpicker hyprlauncher flameshot
```

Expected to be there already: `python3`, `gsettings`, the "Adwaita Sans" font,
and the three default apps of `preferences.lua` (kitty, nautilus, firefox),
which you can change. Optional: `python3-pillow` for `outils/avatar-rond.py`,
the "JetBrains Mono" font and `tmux` for the examples.

## 4. Installation

**Before you start**, open `config/hypr/lawliet/preferences.lua` and check the
keyboard layout (the default is French AZERTY), the apps and the monitor names.

1. From your GNOME session, look at what would happen, then install:

   ```bash
   bash 1-installer-depuis-gnome.sh --dry-run
   bash 1-installer-depuis-gnome.sh
   ```

2. Log out. On the login screen, click your name, then the gear icon, and
   choose **Hyprland (uwsm-managed)**.

3. In Hyprland, open a terminal (`SUPER + Enter`) and run the check:

   ```bash
   bash 2-configurer-dans-hyprland.sh
   ```

To try it without installing, from GNOME: `bash outils/essai-isole.sh`. It
installs everything into `~/.cache/lawliet-essai` and opens Hyprland in a
window. In that trial the modifier is Alt instead of Super.

### What each script does

`1-installer-depuis-gnome.sh`:

1. checks Fedora, Hyprland 0.57 or newer, and the uwsm session;
2. installs the missing packages (the only use of `sudo`);
3. backs up what it will replace into `~/.config/lawliet-sauvegardes/<date>/`,
   writes `restaurer.sh` there, and writes `crees.txt`, the list of files it
   creates that did not exist before;
4. replaces `~/.config/hypr`, copies the Noctalia config into
   `~/.config/noctalia`, resets the two `gtk.css` files and points `qt6ct` to
   the Noctalia colors;
5. copies the wallpapers into `Fonds-ecran` inside your Pictures folder, builds
   the two folder icon themes, takes your GNOME favorites for the dock, and
   masks the `dunst` user service if it exists;
6. validates the result with `Hyprland --verify-config` and
   `noctalia config validate`.

It never writes to `/etc` or `/usr`. Your kitty and tmux configs are left alone
unless you add `--avec-kitty-tmux`, which installs the examples from
`exemples/`. Other options: `--sans-paquets` (install the packages yourself).
Running it again is safe: the result is the same, and each run adds a backup.

`2-configurer-dans-hyprland.sh` changes almost nothing. It checks that each
piece runs (config, Noctalia, colors, notifications, portal, monitors), applies
the colors once, and says what is wrong if something is.

## 5. Uninstall

```bash
bash 3-desinstaller.sh --dry-run
bash 3-desinstaller.sh
```

It restores the **oldest** backup, which is the state before the first
installation: config files, GTK theme, icon theme, color scheme, and the
`dunst` service. It removes the folder icon themes and every file listed in
`crees.txt`. The Lawliet config is not destroyed: it is set aside in
`~/.config/hypr.lawliet-retire-*` and `~/.config/noctalia.lawliet-retire-*`.
Packages are not removed.

To go back to one specific backup instead:
`bash ~/.config/lawliet-sauvegardes/<date>/restaurer.sh`.

## 6. Main keybindings

`SUPER` is the Windows key. The full list is in [RACCOURCIS.md](RACCOURCIS.md)
(in French), and on screen with `SUPER + F1`.

| Keys | Action |
|---|---|
| `SUPER` (tap) | App launcher |
| `SUPER + Enter` | Terminal |
| `SUPER + E` / `SUPER + B` | Files / web browser |
| `SUPER + Q` | Close window |
| `SUPER + F` / `SUPER + SHIFT + F` | Maximize / fullscreen |
| `SUPER + H` / `SUPER + SHIFT + H` | Minimize or restore / show minimized windows |
| `SUPER + W` | Floating or tiled |
| `SUPER + arrows` | Focus the neighbor window |
| `SUPER + SHIFT + arrows` | Move the window |
| `SUPER + CTRL + arrows` | Resize |
| `SUPER + 1` to `0` (number row) | Workspace 1 to 10 |
| `SUPER + SHIFT +` number row | Send the window to that workspace |
| `ALT + Tab` | Window switcher |
| `SUPER + N` | Quick settings and notifications |
| `SUPER + V` | Clipboard history |
| `SUPER + P` | Display menu: duplicate, extend, one screen |
| `SUPER + L` | Lock |
| `Print` / `SUPER + SHIFT + S` | Screenshot of a region |
| `SUPER + SHIFT + T` / `SUPER + CTRL + T` | Day or night now / back to automatic |
| `SUPER + F2` / `SUPER + F3` | Flat or glass style / battery mode |
| `CTRL + ALT + Delete` | Power menu |

## 7. Customization

- **Everyday settings**: `~/.config/hypr/lawliet/preferences.lua`. Save the
  file and Hyprland reloads by itself.
- **Wallpaper**: put two images in `Fonds-ecran` inside your Pictures folder,
  named `something-jour.png` and `something-nuit.png` (same extension for
  both). Pick one with `SUPER + SHIFT + W`. The other takes over at the switch.
- **Colors**: edit `~/.config/noctalia/palettes/Lawliet.json`, then check the
  contrasts with `python3 outils/contraste.py`. For the folders, run
  `outils/dossiers.py` again with other colors (`--help` lists the options).
- **Switch times**: `sunrise` and `sunset` in the `[location]` section of
  `~/.config/noctalia/config.toml`.
- **Keybindings**: in `raccourcis.lua`, add a line such as
  `lier("SUPER + G", "Super + G", "Open GIMP", cmd("gimp"))`. It also shows up
  in the `SUPER + F1` help. Personal additions can go in `lawliet/perso.lua`,
  which is loaded last if it exists.
- **Monitors**: in `preferences.lua`, set `ecran_portable` and
  `ecran_externe_nom` (names from `hyprctl monitors all`), `ecran_externe`
  (`"droite"`, `"gauche"`, `"dessus"`, `"miroir"`) and `frequence_externe`
  (`"preferred"` or `"highrr"`). For a temporary change, use `SUPER + P`.
- **Bar and dock**: `~/.config/noctalia/config.toml`, or the settings window
  (`SUPER + I`). Settings changed in that window are stored in
  `~/.local/state/noctalia/settings.toml` and take priority over `config.toml`.
- **kitty and tmux**: example configs are in `exemples/`. To make your own
  kitty follow day and night, add `include themes/noctalia.conf` at the end of
  `~/.config/kitty/kitty.conf`.

## 8. Troubleshooting

1. **Noctalia shows its stock look and a "Welcome to Noctalia" wizard.** One
   syntax error in a `.toml` file makes Noctalia ignore the whole config. Run
   `noctalia config validate`: it gives the file and the line.
2. **No notifications, or notifications with another style.** An older
   notification daemon took the name. Run
   `systemctl --user mask dunst.service`, then log out and back in.
3. **Window borders do not change color at the day or night switch.** Check
   that `~/.config/hypr/lawliet/couleurs_auto.lua` exists. Running
   `bash 2-configurer-dans-hyprland.sh` writes it again.
4. **Wrong keyboard layout, or the external monitor is ignored or unstable.**
   Both are set in `preferences.lua`. `hyprctl monitors all` gives the monitor
   names. If the picture goes black with `frequence_externe = "highrr"`, go
   back to `"preferred"`.
5. **On a laptop with a fingerprint reader, the lock screen accepts the
   password only after about 25 seconds.** On Fedora with the fingerprint
   profile, the PAM service used by the lock screen (`login`) waits for the
   reader before it checks the password. This config already sets
   `[lockscreen] fingerprint = false`. The remaining fix is outside this
   project and touches a system file: on the test machine,
   `auth substack system-auth` was changed to `auth substack password-auth` in
   `/etc/pam.d/login`. Back the file up first, and only do it if you know PAM.

If the config itself is broken, Hyprland keeps three emergency binds:
`SUPER + Q` opens a terminal, `SUPER + R` a launcher, `SUPER + M` exits.

## 9. File structure

```
1-installer-depuis-gnome.sh     install, from GNOME (supports --dry-run)
2-configurer-dans-hyprland.sh   check, from inside Hyprland
3-desinstaller.sh               uninstall, restores the backup
config/
  hypr/
    hyprland.lua                loads the modules below, nothing else
    lawliet/
      preferences.lua           your settings
      palette.lua               border colors, read from couleurs_auto.lua
      entrees.lua               keyboard, mouse, touchpad, environment
      ecrans.lua                monitor layout and the SUPER + P menu
      apparence.lua             borders, 3D ledge, blur, flat and glass styles
      animations.lua            curves and animations
      regles.lua                window and layer rules
      reduire.lua               minimize and restore
      raccourcis.lua            all keybindings and the SUPER + F1 help
      demarrage.lua             starts Noctalia, welcome message
      perso.lua                 your own additions, loaded last
  noctalia/
    config.toml                 bar, dock, panels, theme, schedule
    palettes/Lawliet.json       the palette
    templates/                  color template for Hyprland
    scripts/mode.sh             icons and wallpaper follow day and night
exemples/
  kitty/                        example kitty config and background
  tmux/                         example tmux config
fonds/                          wallpapers (day and night pair)
icones/                         kitty icon used by the kitty example
outils/
  contraste.py                  WCAG contrast check of the palette
  dossiers.py                   builds the recolored folder icon themes
  avatar-rond.py                round avatar image for the lock screen
  essai-isole.sh                try it in a window, from GNOME
screenshots/
RACCOURCIS.md                   all keybindings (French)
ESSENTIEL.md                    the two-minute guide (French)
```

## 10. Credits and license

- [Hyprland](https://hypr.land/) by the hyprwm team: the compositor.
- [Noctalia](https://docs.noctalia.dev/): bar, dock, launcher, notifications,
  lock screen, wallpaper, theming.
- [Papirus icon theme](https://github.com/PapirusDevelopmentTeam/papirus-icon-theme)
  (GPL-3.0): the folder icons are recolored on your machine from the installed
  package, and the folder preview above shows icons derived from it.
- [summer-day-and-night](https://github.com/MathisP75/summer-day-and-night) by
  MathisP75: the rice that inspired the thick border, the 3D ledge and the day
  and night idea. Its wallpapers are not included here: get them from that
  repository if you want the matching pair.
- adw-gtk3, qt6ct, kitty, tmux, Flameshot, hyprpicker, hyprlauncher.

The code, scripts and config files are under the **MIT license**, copyright
2026 Lawliet06: see [LICENSE](LICENSE). Keep that notice in any copy.

The images in `fonds/`, `icones/` and `exemples/kitty/` show the character L
from Death Note. They are provided as is, they are not covered by the MIT
license, and Death Note belongs to its rights holders.
