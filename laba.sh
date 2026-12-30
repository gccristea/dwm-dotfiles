#!/bin/sh

# laba.sh - modified from larbs.sh (LARBS)
# Autor original: Luke Smith <luke@lukesmith.xyz>
# Nume derivat din larbs, nu din alte referinte culturale
# License: GNU GPLv3
#
# Run as a regular user with sudo rights: bash laba.sh

### OPTIONS AND VARIABLES ###

src=$(cd -- "$(dirname -- "$0")" && pwd)
progsfile="$src/progs.csv"
aurhelper="yay"
log=/var/log/laba.log
export TERM=ansi

### FUNCTIONS ###

installpkg() {
	pacman --noconfirm --needed -S "$1" </dev/null >>"$log" 2>&1
}

error() {
	# Log to stderr and exit with failure.
	printf "%s\n" "$1" >&2
	exit 1
}

welcomemsg() {
	whiptail --title "Welcome!" \
		--msgbox "Welcome to laba.sh!\\n\\nThis script installs a dwm configuration based on LARBS (larbs.xyz)." 10 70

	whiptail --title "Important Note!" --yes-button "All ready!" \
		--no-button "Return..." \
		--yesno "Be sure the computer you are using has current pacman updates and refreshed Arch keyrings.\\n\\nIf it does not, the installation of some programs might fail." 8 70
}

preinstallmsg() {
	whiptail --title "Let's laba.sh!" --yes-button "Let's laba.sh!" \
		--no-button "No, never mind!" \
		--yesno "The rest of the installation will now be automated.\\n\\nIt will take some time to install and configure your dwm setup.\\n\\nPress <Let's laba.sh!> to begin." 11 60 || {
		clear
		exit 1
	}
}

refreshkeys() {
	whiptail --infobox "Refreshing Arch Keyring..." 7 40
	pacman --noconfirm -Sy archlinux-keyring >>"$log" 2>&1
}

manualinstall() {
	# Installs an AUR package: build as the user, install as root (no sudo rules needed).
	# Should be run after repodir is created and var is set.
	pacman -Qq "$1" >/dev/null 2>&1 && return 0
	whiptail --infobox "Installing \"$1\" manually." 7 50
	sudo -u "$name" mkdir -p "$repodir/$1"
	sudo -u "$name" git -C "$repodir" clone --depth 1 --single-branch \
		--no-tags -q "https://aur.archlinux.org/$1.git" "$repodir/$1" ||
		{
			cd "$repodir/$1" || return 1
			sudo -u "$name" git pull --force origin master
		}
	cd "$repodir/$1" || return 1
	deps=$(sed -nE 's/^\t(make)?depends(_x86_64)? = ([^<>=]+).*/\3/p' .SRCINFO)
	# shellcheck disable=SC2086
	[ -z "$deps" ] || pacman --noconfirm --needed --asdeps -S $deps </dev/null >>"$log" 2>&1 || return 1
	sudo -u "$name" makepkg --noconfirm -f </dev/null >>"$log" 2>&1 || return 1
	sudo -u "$name" makepkg --packagelist | grep -v -- '-debug-' |
		xargs pacman --noconfirm -U >>"$log" 2>&1 || return 1
	cd /tmp || return 1
}

maininstall() {
	# Installs all needed programs from main repo.
	pacman -Qq "$1" >/dev/null 2>&1 && return 0
	whiptail --title "laba.sh Installation" --infobox "Installing \`$1\` ($n of $total). $1 $2" 9 70
	installpkg "$1" || failed="$failed $1"
}

gitmakeinstall() {
	# Compiles a folder from this repo (dwm, st, dmenu, dwmblocks).
	progname="$1"
	dir="$repodir/$progname"
	whiptail --title "laba.sh Installation" \
		--infobox "Installing \`$progname\` ($n of $total) via \`make\`. $2" 8 70
	rm -rf "${repodir:?}/$progname"
	cp -r "$src/$progname" "$dir" && chown -R "$name": "$dir" && cd "$dir" &&
		{ make clean && make && make install && chown -R "$name": "$dir"; } >>"$log" 2>&1 ||
		failed="$failed $progname"
	cd /tmp || return 1
}

aurinstall() {
	pacman -Qq "$1" >/dev/null 2>&1 && return 0
	whiptail --title "laba.sh Installation" \
		--infobox "Installing \`$1\` ($n of $total) from the AUR. $1 $2" 9 70
	manualinstall "$1" || failed="$failed $1"
}

installationloop() {
	sed '/^#/d' "$progsfile" >/tmp/progs.csv
	total=$(wc -l </tmp/progs.csv)
	while IFS=, read -r tag program comment; do
		n=$((n + 1))
		echo "$comment" | grep -q "^\".*\"$" &&
			comment="$(echo "$comment" | sed -E "s/(^\"|\"$)//g")"
		case "$tag" in
		"A") aurinstall "$program" "$comment" ;;
		"G") gitmakeinstall "$program" "$comment" ;;
		*) maininstall "$program" "$comment" ;;
		esac
	done </tmp/progs.csv
}

put() {
	# Copies $1 to $2 as the user; a different old file is kept as .bak-DATE
	sudo -u "$name" mkdir -p "$(dirname "$2")"
	if [ -f "$2" ] && ! cmp -s "$1" "$2"; then
		sudo -u "$name" cp "$2" "$2.bak-$(date +%Y%m%d-%H%M%S)"
	fi
	sudo -u "$name" cp "$1" "$2" || failed="$failed $2"
}

putconfig() {
	whiptail --infobox "Installing config files..." 7 60
	c="$home/.config"
	# Install the desktop application settings used by the dwm session.
	put "$src/config/qt5ct.conf" "$c/qt5ct/qt5ct.conf"
	put "$src/config/qt6ct.conf" "$c/qt6ct/qt6ct.conf"
	put "$src/config/dwm-portals.conf" "$c/xdg-desktop-portal/dwm-portals.conf"
	put "$src/config/helium-browser-flags.conf" "$c/helium-browser-flags.conf"
	put "$src/config/xsettingsd.conf" "$c/xsettingsd/dwm.conf"
	put "$src/config/fontconfig-meslo.conf" "$c/fontconfig/conf.d/50-dwm-meslo.conf"
	put "$src/config/touchegg.conf" "$c/touchegg/touchegg.conf"
	put "$src/config/zathurarc" "$c/zathura/zathurarc"
	put "$src/config/dunstrc" "$c/dunst/dunstrc"
	put "$src/config/networkmanager-dmenu.ini" "$c/networkmanager-dmenu/config.ini"
	sudo -u "$name" mkdir -p "$home/Pictures/wallpapers"
	[ ! -d "$src/wallpapers" ] ||
		sudo -u "$name" cp -r --update=none "$src"/wallpapers/. "$home/Pictures/wallpapers/"
	if command -v xdg-user-dirs-update >/dev/null 2>&1; then
		sudo -u "$name" env HOME="$home" xdg-user-dirs-update >>"$log" 2>&1 || true
	fi

	# zsh: Oh My Zsh + powerlevel10k
	omz="$home/.oh-my-zsh"
	p10k="$omz/custom/themes/powerlevel10k"
	[ -d "$omz" ] || sudo -u "$name" git clone -q --depth 1 https://github.com/ohmyzsh/ohmyzsh.git "$omz" || failed="$failed oh-my-zsh"
	[ -d "$p10k" ] || sudo -u "$name" git clone -q --depth 1 https://github.com/romkatv/powerlevel10k.git "$p10k" || failed="$failed powerlevel10k"
	put "$src/config/zshrc" "$home/.zshrc"
	if [ -f "$src/config/p10k.zsh" ]; then
		put "$src/config/p10k.zsh" "$home/.p10k.zsh"
	elif [ ! -f "$home/.p10k.zsh" ]; then
		sudo -u "$name" cp "$p10k/config/p10k-lean.zsh" "$home/.p10k.zsh"
	fi

	put "$src/config/katerc" "$c/katerc"
	put "$src/config/xfce4/xfconf/xfce-perchannel-xml/thunar-volman.xml" \
		"$c/xfce4/xfconf/xfce-perchannel-xml/thunar-volman.xml"
	put "$src/config/gtk.ini" "$c/gtk-3.0/settings.ini"
	put "$src/config/gtk.ini" "$c/gtk-4.0/settings.ini"
	put "$src/config/gtk.css" "$c/gtk-3.0/gtk.css"
	put "$src/config/gtk.css" "$c/gtk-4.0/gtk.css"
	put "$src/config/gtkrc-2.0" "$home/.gtkrc-2.0"
	put "$src/config/Xresources" "$home/.Xresources"
	put "$src/config/cursor.theme" "$home/.icons/default/index.theme"
	put "$src/config/mimeapps.list" "$c/mimeapps.list"
	put "$src/config/uca.xml" "$c/Thunar/uca.xml"
	# dark mode for GTK4/libadwaita, browsers, Electron and portal-aware apps
	if command -v gsettings >/dev/null 2>&1 && command -v dbus-run-session >/dev/null 2>&1; then
		sudo -u "$name" env HOME="$home" dbus-run-session sh -c "
			gsettings set org.gnome.desktop.interface color-scheme 'prefer-dark'
			gsettings set org.gnome.desktop.interface gtk-theme 'Breeze-Dark'
			gsettings set org.gnome.desktop.interface icon-theme 'Papirus-Dark'
			gsettings set org.gnome.desktop.interface cursor-theme 'Bibata-Modern-Classic'
			gsettings set org.gnome.desktop.interface cursor-size 24
			gsettings set org.gnome.desktop.interface font-name 'Noto Sans 10'
			gsettings set org.gnome.desktop.interface monospace-font-name 'Hack 10'
			gsettings set org.gnome.desktop.interface enable-animations false
		" >>"$log" 2>&1 || true
	fi
}

putsystem() {
	for f in "$src"/scripts/*; do
		install -Dm755 "$f" "/usr/local/bin/${f##*/}" || failed="$failed ${f##*/}"
	done
	install -Dm644 "$src/config/dwm.desktop" /usr/share/xsessions/dwm.desktop || failed="$failed dwm.desktop"
}

configure_kwallet_pam() {
	# Ly starts the dwm session, so unlock KWallet through Ly's PAM stack.
	pamfile=/etc/pam.d/ly
	if [ ! -f "$pamfile" ]; then
		dm_service=$(readlink -f /etc/systemd/system/display-manager.service 2>/dev/null)
		dm_name=${dm_service##*/}
		dm_name=${dm_name%.service}
		pamfile="/etc/pam.d/$dm_name"
		[ -n "$dm_name" ] && [ -f "$pamfile" ] || pamfile=/etc/pam.d/system-login
	fi
	[ -f "$pamfile" ] || {
		failed="$failed kwallet PAM (missing $pamfile)"
		return
	}

	has_auth=0
	has_session=0
	has_gnome=0
	grep -Eq '^[[:space:]]*-?auth[[:space:]].*pam_kwallet5\.so' "$pamfile" && has_auth=1
	grep -Eq '^[[:space:]]*-?session[[:space:]].*pam_kwallet5\.so' "$pamfile" && has_session=1
	grep -q 'pam_gnome_keyring\.so' "$pamfile" && has_gnome=1
	if [ "$has_auth" -eq 1 ] && [ "$has_session" -eq 1 ] && [ "$has_gnome" -eq 0 ]; then
		return
	fi
	cp -p "$pamfile" "$pamfile.bak-$(date +%Y%m%d-%H%M%S)" || {
		failed="$failed kwallet PAM backup"
		return
	}
	if [ "$has_gnome" -eq 1 ]; then
		sed -i '/pam_gnome_keyring\.so/d' "$pamfile"
	fi
	{
		printf '\n# laba.sh: optional KDE Wallet login integration\n'
		[ "$has_auth" -eq 1 ] || printf '%s\n' '-auth       optional    pam_kwallet5.so'
		[ "$has_session" -eq 1 ] || printf '%s\n' '-session    optional    pam_kwallet5.so auto_start kwalletd=/usr/bin/ksecretd'
	} >>"$pamfile"
}

services() {
	whiptail --infobox "Enabling services..." 7 40
	other_network=0
	for s in systemd-networkd.service iwd.service dhcpcd.service connman.service; do
		if systemctl is-active --quiet "$s" || systemctl is-enabled --quiet "$s" 2>/dev/null; then
			other_network=1
		fi
	done
	if [ "$other_network" -eq 0 ] || systemctl is-active --quiet NetworkManager.service; then
		systemctl enable NetworkManager.service >>"$log" 2>&1 || failed="$failed NetworkManager"
	fi
	systemctl enable bluetooth.service >>"$log" 2>&1 || failed="$failed bluetooth"
	systemctl enable power-profiles-daemon.service >>"$log" 2>&1 || true
	systemctl enable touchegg.service >>"$log" 2>&1 || true

	# Add KDE Connect rules only to a firewall that is already running.
	if systemctl is-active --quiet ufw.service; then
		ufw allow 1714:1764/tcp >>"$log" 2>&1 || failed="$failed UFW KDE Connect TCP rules"
		ufw allow 1714:1764/udp >>"$log" 2>&1 || failed="$failed UFW KDE Connect UDP rules"
	elif systemctl is-active --quiet firewalld.service; then
		firewall-cmd --permanent --add-port=1714-1764/tcp >>"$log" 2>&1 || failed="$failed firewalld KDE Connect TCP rules"
		firewall-cmd --permanent --add-port=1714-1764/udp >>"$log" 2>&1 || failed="$failed firewalld KDE Connect UDP rules"
		firewall-cmd --reload >>"$log" 2>&1 || failed="$failed firewalld reload"
	fi

	for s in sddm lightdm gdm plasmalogin greetd; do
		systemctl is-enabled --quiet "$s.service" 2>/dev/null && systemctl disable "$s.service" >>"$log" 2>&1
	done
	configure_kwallet_pam
	if [ -f /usr/lib/systemd/system/ly@.service ]; then
		systemctl disable getty@tty2.service >>"$log" 2>&1
		systemctl enable ly@tty2.service >>"$log" 2>&1 || failed="$failed ly"
	else
		systemctl enable ly.service >>"$log" 2>&1 || failed="$failed ly"
	fi
}

finalize() {
	[ -z "$failed" ] || {
		clear
		printf 'Failed:%s\nDetails: %s\n' "$failed" "$log" >&2
		exit 1
	}
	if whiptail --title "Installation complete" \
		--yes-button "Restart now" --no-button "Restart later" \
		--yesno "Installation completed successfully.\\n\\nReboot, select dwm from the greeter (Ly), then enjoy laba.sh!" 10 76; then
		systemctl reboot
	fi
}

### THE ACTUAL SCRIPT ###

### This is how everything happens in an intuitive format and order.

# Started as a normal user: restart with sudo (the password is asked only once).
[ "$(id -u)" -eq 0 ] || exec sudo sh "$src/laba.sh"

name="$SUDO_USER"
{ [ -n "$name" ] && [ "$name" != root ]; } || error "Run it as a normal user: bash laba.sh"
home=$(getent passwd "$name" | cut -d: -f6)
repodir="$home/.local/src"
failed=""
: >"$log"

[ -s "$progsfile" ] || error "Missing package list: $progsfile"

# Check for an Arch distro and internet. Install whiptail.
pacman --noconfirm --needed -Sy libnewt >>"$log" 2>&1 ||
	error "Are you on an Arch-based distribution with an internet connection? See $log"

# Welcome user and pick dotfiles.
welcomemsg || error "User exited."

# Last chance for user to back out before install.
preinstallmsg || error "User exited."

### The rest of the script requires no user input.

# Refresh Arch keyrings.
refreshkeys ||
	error "Error automatically refreshing Arch keyring. See $log"

# Full upgrade, so that new packages do not end up on an old system.
whiptail --infobox "Upgrading the system..." 7 40
pacman --noconfirm -Su </dev/null >>"$log" 2>&1 || error "System upgrade failed. See $log"

for x in curl ca-certificates base-devel git zsh; do
	whiptail --title "laba.sh Installation" \
		--infobox "Installing \`$x\` which is required to install and configure other programs." 8 70
	installpkg "$x" || error "Failed to install $x. See $log"
done

timedatectl set-ntp true >>"$log" 2>&1

sudo -u "$name" mkdir -p "$repodir"

# Make pacman colorful, concurrent downloads and Pacman eye-candy.
grep -q "ILoveCandy" /etc/pacman.conf || sed -i "/#VerbosePkgLists/a ILoveCandy" /etc/pacman.conf
sed -Ei "s/^#(ParallelDownloads).*/\1 = 5/;/^#Color$/s/#//" /etc/pacman.conf

# Use all cores for compilation.
sed -i "s/-j2/-j$(nproc)/;/^#MAKEFLAGS/s/^#//" /etc/makepkg.conf

manualinstall $aurhelper || error "Failed to install AUR helper. See $log"

# Make sure .*-git AUR packages get updated automatically.
sudo -u "$name" $aurhelper -Y --save --devel >>"$log" 2>&1

# The command that does all the installing. Reads the progs.csv file and
# installs each needed program the way required.
installationloop

# Install our config files, scripts and the dwm session.
putconfig
putsystem

# Most important command! Get rid of the beep!
rmmod pcspkr
echo "blacklist pcspkr" >/etc/modprobe.d/nobeep.conf

# Make zsh the default shell for the user.
chsh -s /bin/zsh "$name" >>"$log" 2>&1 || failed="$failed chsh"
# Enable tap to click, natural scrolling, disable-while-typing and flat mouse accel
[ ! -f /etc/X11/xorg.conf.d/40-libinput.conf ] && printf 'Section "InputClass"
        Identifier "libinput touchpad catchall"
        MatchIsTouchpad "on"
        MatchDevicePath "/dev/input/event*"
        Driver "libinput"
        Option "Tapping" "on"
        Option "NaturalScrolling" "true"
        Option "DisableWhileTyping" "true"
EndSection

Section "InputClass"
        Identifier "libinput pointer catchall"
        MatchIsPointer "on"
        MatchDevicePath "/dev/input/event*"
        Driver "libinput"
        Option "AccelProfile" "flat"
EndSection
' >/etc/X11/xorg.conf.d/40-libinput.conf

services

# Last message! Install complete!
finalize
