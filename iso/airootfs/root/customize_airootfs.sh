#!/bin/bash
# Runs inside the live system after packages are installed, then mkarchiso deletes it.
# The account, the passwordless sudo, and the greetd config are what make the ISO
# open the Stillo desktop and the installer on boot.
set -euo pipefail

sed -i 's/^#\(en_US.UTF-8 UTF-8\)/\1/' /etc/locale.gen
locale-gen
printf 'LANG=en_US.UTF-8\n' > /etc/locale.conf
printf 'KEYMAP=us\n' > /etc/vconsole.conf
printf 'stillo\n' > /etc/hostname
ln -sfn /usr/share/zoneinfo/UTC /etc/localtime
# The image is a first boot (machine-id is uninitialized). Without this mask,
# systemd stops on a text prompt for the time zone before the desktop starts.
mkdir -p /etc/systemd/system
ln -sfn /dev/null /etc/systemd/system/systemd-firstboot.service
cat > /etc/hosts << 'EOF'
127.0.0.1 localhost
::1       localhost
127.0.1.1 stillo
EOF
cat > /etc/motd << 'EOF'
Stillo live system. Sign-in, if you need it, is live / live.
The desktop opens the installer. This account is not kept after installation.
EOF

rm -f /etc/os-release
cat > /etc/os-release << EOF
NAME="Stillo"
PRETTY_NAME="Stillo"
ID=stillo
ID_LIKE=arch
VERSION_ID=$(date +%Y.%m.%d)
HOME_URL="https://stillo.org"
DOCUMENTATION_URL="https://stillo.org"
LOGO=stillo
EOF

if ! id live &>/dev/null; then
    useradd -m -G wheel -s /bin/bash live
fi
echo 'live:live' | chpasswd
install -d -m 0750 /etc/sudoers.d
printf '%s\n' '%wheel ALL=(ALL:ALL) NOPASSWD: ALL' > /etc/sudoers.d/live
chmod 0440 /etc/sudoers.d/live
if command -v xdg-user-dirs-update >/dev/null; then
    sudo -u live XDG_RUNTIME_DIR=/tmp xdg-user-dirs-update || true
fi

# greetd ships its own config.toml. Put the live session back if the package replaced it.
if ! grep -q stillo-live-session /etc/greetd/config.toml 2>/dev/null; then
    cat > /etc/greetd/config.toml << 'EOF'
[terminal]
vt = 1

[default_session]
command = "agreety --cmd /bin/bash"
user = "live"

[initial_session]
command = "/usr/local/bin/stillo-live-session"
user = "live"
EOF
fi
