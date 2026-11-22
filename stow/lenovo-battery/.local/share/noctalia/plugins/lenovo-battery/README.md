# Lenovo Battery for Noctalia 5

A battery glyph and percentage bar widget. It uses a light blue color while BAT0 reports Charging, and shows a plug when external power is connected and the battery reports Not charging or Full. Click it to select an available power profile or use the Lenovo conservation-mode toggle. Power profiles require powerprofilesctl and a running power-profiles-daemon.

The Lenovo firmware controls the charge limit when conservation mode is enabled. This is an on/off control, not a configurable percentage. The plugin reads BAT0 and the ideapad_acpi VPC2004:00 conservation_mode attribute every five seconds. It writes 0 or 1 only when the toggle is clicked. The plugin does not run sudo or make system changes itself.

## Setup

The plugin is installed locally under Noctalia's plugins directory. Enable `ashin/lenovo-battery` in Noctalia Settings > Plugins, then add its widget to the bar. Remove the built-in battery widget if desired.

To allow the toggle to write the root-owned sysfs attribute, review and run:

```sh
sudo ~/.local/share/noctalia/plugins/lenovo-battery/setup-permissions.sh
```

The script creates the `battery_ctl` group if necessary, adds the invoking user to it, installs `/etc/udev/rules.d/99-noctalia-lenovo-conservation.rules`, and reloads and triggers the matching platform device. The rule grants group write access to the conservation-mode attribute. Log out and back in for group membership to take effect. These system changes persist independently of the plugin. If setup is skipped, the widget displays battery information and the panel explains that the control is read-only.

To remove the permission setup, remove that rule, reload udev rules, and remove your user from `battery_ctl` if no other software needs it. Existing attribute permissions may remain until the next device event or reboot. Do not remove the shared group if another application uses it.

The plugin is based on the structure of [Battery & Power Management](https://github.com/noctalia-dev/community-plugins/tree/main/battery-power-management), licensed GPL-3.0.
