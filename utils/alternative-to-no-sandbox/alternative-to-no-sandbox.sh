# shellcheck shell=bash

cat <<EOF | sudo tee /etc/apparmor.d/programos-appimage
abi <abi/4.0>,
include <tunables/global>

profile programos-appimage /home/$USER/Programos/**.AppImage flags=(unconfined) {
  userns,

  include if exists <local/programos-appimage>
}
EOF

sudo systemctl reload apparmor