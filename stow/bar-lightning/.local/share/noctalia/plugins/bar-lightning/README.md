# Bar Lightning

A click-through Noctalia 5.6 layer that draws a steady glowing rail in the two empty stretches of the laptop bar. Two sets of beads glide left to right at different speeds on a shared grid, appearing to pass behind the widgets. The rail and halos follow the active theme's primary color. Redraws are capped at 30 per second. The layer is 35 logical pixels tall, targets eDP-1, and sits below fullscreen windows.

Install the Stow package from `~/Repos/hypr-dots` with `stow -d stow -t ~ bar-lightning`. Add `~/.local/share/noctalia/plugins` as a local plugin source if it is not already configured, then enable `ashin/bar-lightning` in Noctalia's plugin settings. Disable it there to remove the effect.

Noctalia saves the enabled state and starts the effect automatically when Hyprland launches Noctalia at login.

This effect assumes the current 1920-pixel top bar layout. Noctalia's plugin API does not expose widget bounds, so the gaps in `lightning.luau` are conservative fixed proportions rather than dynamically detected. Adjust them if widgets are added, resized, or rearranged. If the bar position or thickness changes, adjust the layer manifest.
