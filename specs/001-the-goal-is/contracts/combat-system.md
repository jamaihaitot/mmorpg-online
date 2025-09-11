# Combat System Contract

## Reducer: attack_monster

**Purpose**: Handle player attacking a monster  
**Parameters**:

- `monster_id` (u64): Target monster ID
- `attack_type` (String): "magic" or "fighting"

**Returns**: Result<(), String>

**Logic**:

1. Validate monster exists and is in range
2. Calculate damage based on player skill and attack type
3. Apply reliability factor to damage
4. Update monster health
5. Check for monster death
6. Award experience if killed

**Preconditions**:

- Player and monster exist
- Player is not in cooldown
- Monster is alive

## Reducer: attack_humanoid

**Purpose**: Handle player attacking a humanoid  
**Parameters**:

- `humanoid_id` (u64): Target humanoid ID
- `attack_type` (String): "magic" or "fighting"

**Returns**: Result<(), String>

**Logic**: Similar to attack_monster but for humanoids

## Reducer: player_vs_player

**Purpose**: Handle PvP combat in designated areas  
**Parameters**:

- `target_player_id` (u64): Target player ID
- `attack_type` (String): "magic" or "fighting"

**Returns**: Result<(), String>

**Logic**:

1. Validate both players are in PvP area (Colloseum)
2. Calculate damage with skill factors
3. Apply damage and check for defeat
4. Update PvP statistics

**Preconditions**:

- Both players in Colloseum
- PvP enabled for both players</content>
  <parameter name="filePath">c:\Users\jamai\Documents\vscode\spec-it\mmorpg-online\specs\001-the-goal-is\contracts\combat-system.md
