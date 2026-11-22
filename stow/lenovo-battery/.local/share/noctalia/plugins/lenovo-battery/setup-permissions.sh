#!/usr/bin/env bash
set -euo pipefail
path=/sys/bus/platform/drivers/ideapad_acpi/VPC2004:00/conservation_mode
rule=/etc/udev/rules.d/99-noctalia-lenovo-conservation.rules
if (( EUID != 0 )) || [[ -z ${SUDO_USER:-} || ${SUDO_USER} == root ]]; then
  echo 'Run via sudo from your normal user account.' >&2
  exit 1
fi
if [[ ! -e $path || ! -d /etc/udev/rules.d ]]; then
  echo 'Lenovo conservation mode or the udev rules directory is unavailable.' >&2
  exit 1
fi
getent passwd "$SUDO_USER" >/dev/null
chgrp_bin=$(command -v chgrp)
chmod_bin=$(command -v chmod)
getent group battery_ctl >/dev/null || groupadd battery_ctl
usermod -aG battery_ctl "$SUDO_USER"
cat > "$rule" <<RULE
ACTION=="add|change", SUBSYSTEM=="platform", KERNEL=="VPC2004:00", RUN+="$chgrp_bin battery_ctl /sys\$devpath/conservation_mode", RUN+="$chmod_bin 0664 /sys\$devpath/conservation_mode"
RULE
udevadm control --reload-rules
udevadm trigger --action=change --subsystem-match=platform --sysname-match=VPC2004:00
udevadm settle
if [[ $(stat -c '%G %a' "$path") != 'battery_ctl 664' ]]; then
  echo 'Rule installed, but the attribute permissions did not update. Inspect udev logs.' >&2
  exit 1
fi
echo 'Permission setup complete. Log out and back in to apply group membership.'
