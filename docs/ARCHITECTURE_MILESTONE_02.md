# Milestone 02 — Technical Foundation

## Locked decisions
- Godot 4.8 / GDScript.
- Firebase Authentication and Firebase Cloud Save for identity and persistent cloud data.
- Nakama for matchmaking, lobbies and presence.
- Dedicated authoritative Godot servers validate movement, combat, hit registration and loot.
- Android ARM64 and Windows x86_64.

## Core runtime
- `GameManager`: finite-state application lifecycle and platform/server detection.
- `SettingsManager`: validated local preferences in `user://settings.cfg`; secrets are never stored here.
- `SaveSystem`: versioned local JSON slots with temporary-file replacement. Cloud synchronization is deliberately an adapter boundary and is not represented as implemented.
- `EventBus`: typed cross-system signals.
- `QualityProfileManager`: LOW/MEDIUM/HIGH rendering presets and content budgets.

## Input contract
The existing prototype uses `move_forward`, `move_back`, `move_left`, `move_right`, `jump`, and `sprint`. Future gameplay actions must be added to the shared InputMap and mapped by platform-specific UI; mobile controls must not call gameplay methods directly.

## Backend boundaries
No Supabase integration is permitted. Firebase credentials must be injected at runtime through secure platform configuration. Nakama session tokens and Firebase credentials must never be committed.

## Verification
GUT tests are in `tests/gut`. The GitHub Actions workflow installs Godot 4.8 and GUT before running them. A green workflow is required before this milestone can be marked tested.
