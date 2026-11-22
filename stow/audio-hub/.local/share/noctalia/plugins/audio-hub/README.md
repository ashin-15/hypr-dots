# Audio Hub

Experimental Noctalia v5 plugin for PipeWire audio devices, output groups, and application streams. Derived from Audio Switcher; see [NOTICE](NOTICE). For the changelog and future plans, see [DEVELOPMENT.md](DEVELOPMENT.md).

## Current status

This is an early implementation and has not yet been verified in a running Noctalia panel. It is not a complete implementation of the Audio Hub roadmap. In particular, named and editable persistent groups, group restoration, virtual devices, controlled source piping, and routing presets are not implemented. Group modules disappear when the audio server restarts.

The device panel and bar widget are adapted from Audio Switcher. The Applications tab adds playback and recording stream selection, volume, mute, and routing to available devices. Internal virtual streams are excluded from the application mixer and bulk stream moves. Connecting a Bluetooth device does not deliberately disconnect other Bluetooth devices. Group creation requires at least two available non-virtual outputs. Removing an active group requires an available member as a fallback.

## Requirements and development

Noctalia plugin API 43 or newer, PipeWire with its PulseAudio compatibility service, `pactl`, `bluetoothctl`, and `sleep`. Output groups require `module-combine-sink`. Bluetooth controls require BlueZ. This plugin targets the `ashin/audio-hub` local development identity.

Add the parent directory as a Noctalia path plugin source, enable `ashin/audio-hub`, then add its widget or open its panel:

```sh
noctalia msg plugins source add audio-hub-dev path /home/ashin/Projects
noctalia msg plugins enable ashin/audio-hub
noctalia msg panel-toggle ashin/audio-hub:audio-hub
```

These commands modify your Noctalia configuration. For this development installation, the plugin has also been linked and enabled locally. Run `noctalia plugins lint /home/ashin/Projects/audio-hub` for the available offline manifest and settings check.

The service stores preferences in Noctalia's plugin data directory. It uses the `noctalia_audio_hub_group_` prefix for groups it owns, so it does not disband groups from Audio Switcher. Combining outputs may add latency and resampling cost. Users should check audio levels before using a new route.

## Keybind actions

The service supports `cycle-output`, `cycle-input`, `connect NUMBER` for the saved Bluetooth slot, and `refresh`. For example:

```sh
noctalia msg plugin ashin/audio-hub:service all cycle-output
noctalia msg plugin ashin/audio-hub:service all cycle-input
```
