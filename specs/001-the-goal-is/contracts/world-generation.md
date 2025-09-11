# World Generation Contract

## Reducer: generate_world

**Purpose**: Procedurally generate world content  
**Parameters**:

- `world_id` (u64): Target world ID
- `seed` (u64): Random seed for generation

**Returns**: Result<(), String>

**Logic**:

1. Generate terrain data using seed
2. Spawn monsters and humanoids
3. Place resources and items
4. Ensure gameplay balance
5. Update world metadata

## Scheduled Reducer: regenerate_world

**Purpose**: Automatic world regeneration  
**Schedule**: Every 24 hours or on command

**Logic**:

1. Check if regeneration needed
2. Generate new seed
3. Call generate_world
4. Notify all players of changes

## Reducer: enter_Colloseum

**Purpose**: Move player to PvP area  
**Parameters**:

- `Colloseum_id` (u64): Target Colloseum

**Returns**: Result<(), String>

**Logic**:

1. Validate Colloseum exists
2. Move player to Colloseum position
3. Enable PvP for player
4. Notify other Colloseum occupants</content>
   <parameter name="filePath">c:\Users\jamai\Documents\vscode\spec-it\mmorpg-online\specs\001-the-goal-is\contracts\world-generation.md
