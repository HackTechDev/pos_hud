# pos_hud

A tiny Luanti (Minetest) mod that displays the player's position:

- In a **HUD** text element (top-left, updates every 0.2s by default).
- Optionally in **chat** at an interval you choose (off by default).

## Install

1. Download the ZIP and extract the folder **pos_hud** into your Luanti/Minetest `mods/` directory.
2. Enable the mod for your world.
3. (Optional) Tweak settings in `Settings → All Settings → Mods → pos_hud` or via `minetest.conf`.

## Settings (minetest.conf)

```
# Enable periodic chat messages with the player's position
pos_hud.enable_chat (Enable chat position) bool false

# Chat message interval (seconds)
pos_hud.chat_interval (Chat interval) float 1

# HUD update interval (seconds)
pos_hud.hud_interval (HUD update interval) float 0.2

# Decimal places shown in HUD
pos_hud.decimals (Decimals in HUD) int 1

# HUD anchor position (normalized 0..1)
# Example: 0.02,0.02 = top-left, a little inset
pos_hud.hud_position (HUD position x,y) string 0.02,0.02
```

## Notes

- No dependencies.
- Per-player HUD IDs are internally tracked and cleaned up on leave.
- Tested on Minetest/Luanti 5.x API.