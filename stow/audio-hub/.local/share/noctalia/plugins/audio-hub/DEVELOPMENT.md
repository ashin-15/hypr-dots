# Audio Hub development

This document records changes and the planned development roadmap. Items marked as implemented describe code present in the plugin, not necessarily behavior verified in a live audio session.

## Changelog

### Unreleased

- Updated the bar glyph to reflect muted, zero, low, and high output volume.
- Added an experimental Noctalia v5 plugin based on Audio Switcher, with a device panel, bar widget, launcher entry, and background service.
- Added an Applications tab with controls intended to adjust playback and recording stream volume, mute, and device routing. Internal virtual streams are excluded from the mixer and bulk stream moves.
- Adapted output grouping to use an Audio Hub-specific ownership prefix, require available non-virtual outputs, and require an available member before disbanding an active group.
- Changed Bluetooth connection handling so it does not deliberately disconnect other connected devices.
- Changed the bar, panel, launcher, and plugin icons to the speaker glyph, retaining a muted-state glyph on the bar.
- Installed and enabled the local development plugin in Noctalia. Noctalia accepted a panel-open command; rendered UI and audio operations have not been verified end to end.

### Validation to date

- Noctalia's offline plugin lint passed with zero errors and warnings.
- The manifest and English translation JSON parsed, and declared entry files existed.
- PipeWire session metadata was inspected, including virtual streams created by an existing combined sink. This did not verify Audio Hub's routing or playback.

## Roadmap

### First release: reliable everyday audio

- Verify device selection, volume, mute, hardware ports, Bluetooth connection and disconnection, device preferences, widget actions, launcher, and IPC in a running Noctalia session.
- Verify the application mixer with playback and recording streams, device changes, unavailable destinations, failures, and external audio changes.
- Add named, editable, persistent output group definitions, clear member status, and safe fallback behavior when members disappear or groups are removed.
- Test group playback, device hotplug, plugin reload, and audio-server restart. Surface partial failures rather than reporting an operation as fully successful.
- Improve error and dependency feedback, keyboard access, and responsiveness under frequent audio events.
- Document verified behavior, known limitations, dependencies, and installation for release.

### Virtual devices and controlled routing

- Create named virtual playback endpoints and virtual microphones.
- Route selected playback streams or input sources to virtual destinations, and explicitly enable or disable source monitoring through an output.
- Show route ownership, source, destination, and active state; support editing and removal of plugin-owned routes.
- Prevent obvious feedback loops and make microphone monitoring visible.
- Save and restore named routing presets, reporting unavailable devices and partially restored configurations.
- Offer per-route gain and mute when supported by the chosen backend.

### Advanced control

- Add optional restoration after audio-server restarts and device reconnections.
- Add manageable per-application rules for future streams with clear priority and defaults.
- Expose supported device profiles, channel controls, and latency settings, with realistic explanations of synchronization and resampling limits.
- Evaluate a visual routing graph after controlled routing is dependable. Arbitrary port-level patching is not part of the initial release.

## Ongoing checks

Run offline lint after changes and exercise the relevant controls in the real Noctalia panel. Test failures, disconnects, rapid actions, and empty states as well as successful playback. Measure responsiveness and subprocess activity before making performance claims. Never present a planned or unverified feature as a verified result.
