# [dwm config (based on Luke Smith)](https://larbs.xyz/)

From larbs.sh to laba.sh

## Install on a new computer

You need a base Arch install, an internet connection and a regular user with `sudo` rights. Log in as that user:

```sh
sudo pacman -S git
git clone https://github.com/gccristea/dwm-dotfiles.git
cd dwm-dotfiles
bash laba.sh
reboot
```

Keep the cloned folder if you want to change things later.

The installer asks for the sudo password once. Installation log: `/var/log/laba.log`.


## Screenshot

How the installer looks

![Demo](screenshots/2.gif)

How the config looks

![Screenshot 1](screenshots/1.png)


## Where to make changes

| What | File |
|---|---|
| Key bindings and window rules | `dwm/config.h` |
| Status bar modules | `dwmblocks/config.h` and `scripts/sb-*` |
| Terminal (font and keys) | `st/config.h` |
| zsh | `config/zshrc` |
| Prompt | `config/p10k.zsh` (copied to `~/.p10k.zsh`; the lean style is used if absent) |
| GTK / Qt themes | `config/gtk.ini`, `config/gtk.css`, `config/gtkrc-2.0`, `config/qt5ct.conf`, `config/qt6ct.conf`, `config/xsettingsd.conf` |
| Portal dark mode (GTK4, browsers, Electron) | `config/dwm-portals.conf` |
| X11 fonts and cursor | `config/Xresources`, `config/fontconfig-meslo.conf`, `config/cursor.theme`, `scripts/start-dwm` |
| Default applications | `config/mimeapps.list` |
| Touchpad gestures | `config/touchegg.conf` |
| Notifications | `config/dunstrc` |
| Session startup | `scripts/start-dwm` |

## Key bindings (Super = Windows key or Caps Lock)

| Keys | Action |
|---|---|
| Super+Enter, Ctrl+Alt+T | Open terminal (`st`) |
| Super+D, Alt+Space | App launcher (`dmenu_run`) |
| Super+B | Firefox |
| Super+E | Thunar |
| Super+P | ARandR monitor layout editor |
| Super+Shift+P | Xfce Display Settings |
| Super+N | Notification history, same as clicking the bell |
| Super+W / Super+Shift+W | Wi-Fi menu / `nmtui` |
| Super+K | KDE Connect |
| Super+V | Clipboard history (`clipmenu`) |
| Ctrl+Shift+Esc | Mission Center (`missioncenter`) |
| Super+Q, Alt+F4 | Close window |
| Alt+Tab / Alt+Shift+Tab, Super+arrows | Next / previous window |
| Super+Shift+Up/Down | Move window through the stack |
| Super+Shift+Enter | Make window the master |
| Super+Z / X | Resize the tiled master area left / right |
| Super+Shift+Z / X | Move the tiled split up / down (bottomstack layout) |
| Super+F / Space | Fullscreen / floating window |
| Super+T / M | Switch directly to tile / monocle layout |
| Super+Y / U | Cycle to the previous / next layout |
| Super+Shift+B | Hide / show the bar |
| Super+Tab | Return to the previous tag |
| Super+1..9 | View tag 1–9 |
| Super+Ctrl+1..9 | Toggle tag 1–9 in the current view |
| Super+Shift+1..9 | Move the focused window to tag 1–9 |
| Super+Ctrl+Shift+1..9 | Toggle the focused window on tag 1–9 |
| Super+0 / Super+Shift+0 | View all tags / put window on all tags |
| Super+PageUp / PageDown | Previous / next tag |
| Three-finger touchpad swipe left / right | Next / previous tag |
| Super+, and Super+. | Focus another monitor (with Shift, move window) |
| Super+L | Lock screen |
| Ctrl+Alt+Delete, Super+Backspace, Super+Shift+E | (`sysact`) |
| PrintScreen, Super+Shift+S | Screenshot |

## Notes

- **Taskbar:** click to view, right-click to toggle, scroll to switch.
- **Mouse:** Super+drag moves a window (drop a tiled one on another to swap them), Super+right-drag resizes, Super+scroll changes gaps.
- **Backgrounds:** in Thunar, use `Set as background` for images or `Set animated background` for GIFs and videos (muted, software rendered). The choice is restored at login.
- **Firewall:** `laba.sh` opens the KDE Connect ports (1714–1764) when `ufw` or `firewalld` is active.
- **Bluetooth:** press Super+D and search for `blueman-manager`.
- **Tray and brightness:** tray icons hide with the bar; the brightness block is hidden if there is no backlight.
- **Backups:** existing config files are saved as `name.bak-DATE`.
- **🔑** 
