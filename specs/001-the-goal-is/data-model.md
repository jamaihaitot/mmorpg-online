# Data Model: MMORPG Online Game

**Date**: September 9, 2025  
**Based on**: spec.md

## Core Entities

### Player

**Purpose**: Represents a user in the game world  
**Attributes**:

- `player_id` (u64, Primary Key): Unique identifier
- `identity` (Identity): Spacetimedb identity for authentication
- `name` (String): Player display name
- `position` (Vector2): Current world position
- `health` (u32): Current health points
- `max_health` (u32): Maximum health points
- `magic_skill` (u32): Magic proficiency level
- `fighting_skill` (u32): Fighting proficiency level
- `inventory` (Vec<Item>): Player's items
- `voice_enabled` (bool): Voice chat preference
- `controller_connected` (bool): Controller status

**Relationships**:

- Belongs to World (via position)
- Can be in Group for cooperative play

### Monster

**Purpose**: Enemy entities for combat  
**Attributes**:

- `monster_id` (u64, Primary Key): Unique identifier
- `type` (String): Monster species/type
- `position` (Vector2): Current position
- `health` (u32): Current health
- `damage` (u32): Attack damage
- `spawn_time` (u64): When spawned
- `world_id` (u64): Which world area

**Relationships**:

- Belongs to World
- Targeted by Players in combat

### Humanoid

**Purpose**: Humanoid enemy entities  
**Attributes**:

- `humanoid_id` (u64, Primary Key): Unique identifier
- `type` (String): Humanoid type (e.g., bandit, guard)
- `position` (Vector2): Current position
- `health` (u32): Current health
- `damage` (u32): Attack damage
- `behavior` (String): AI behavior pattern
- `world_id` (u64): World area

**Relationships**:

- Similar to Monster, but different AI

### World

**Purpose**: Game world areas and terrain  
**Attributes**:

- `world_id` (u64, Primary Key): Unique identifier
- `name` (String): World area name
- `bounds` (Rect2): World boundaries
- `terrain_data` (Vec<u8>): Procedural terrain data
- `last_generated` (u64): Timestamp of last generation
- `pvp_allowed` (bool): Whether PvP is allowed here

**Relationships**:

- Contains Players, Monsters, Humanoids
- Has special areas like Colloseum

### Colloseum

**Purpose**: Designated PvP area  
**Attributes**:

- `Colloseum_id` (u64, Primary Key): Unique identifier
- `world_id` (u64): Parent world
- `bounds` (Rect2): Colloseum boundaries
- `active_matches` (Vec<Match>): Current PvP matches

**Relationships**:

- Part of World
- Allows PvP combat

### Item

**Purpose**: Game items and equipment  
**Attributes**:

- `item_id` (u64, Primary Key): Unique identifier
- `name` (String): Item name
- `type` (String): Weapon, armor, consumable, etc.
- `rarity` (String): Common, rare, epic, legendary
- `stats` (HashMap<String, u32>): Item stat modifiers

### Group

**Purpose**: Cooperative play groups  
**Attributes**:

- `group_id` (u64, Primary Key): Unique identifier
- `leader_id` (u64): Group leader player ID
- `members` (Vec<u64>): Player IDs in group
- `voice_channel` (String): Voice chat channel ID

## Data Flow

### Player Movement

1. Client sends move request with target position
2. Server validates position is within world bounds
3. Server updates player position
4. Server broadcasts position update to nearby players

### Combat System

1. Player initiates attack on monster/humanoid
2. Server calculates damage based on player skills
3. Server applies damage with reliability factor
4. Server checks for death/victory conditions
5. Server updates all affected entities

### Procedural Generation

1. Scheduled reducer triggers world regeneration
2. Server generates new terrain data
3. Server spawns new monsters/humanoids
4. Server notifies clients of world changes

### Voice Chat

1. Player enables voice chat
2. Server creates/updates voice channel
3. Server routes audio data between group members
4. Server handles mute/deafen controls

## Validation Rules

- Player health cannot exceed max_health
- Player position must be within world bounds
- Combat can only occur between players in PvP areas or vs monsters/humanoids
- Items can only be equipped by their owner
- Groups cannot exceed maximum size (configurable)

## State Transitions

### Player States

- Idle → Moving (position change)
- Moving → Idle (stop command)
- Any → Combat (attack initiated)
- Combat → Idle (combat ends)

### World States

- Stable → Regenerating (scheduled/command trigger)
- Regenerating → Stable (generation complete)

### Monster States

- Spawning → Active (spawn complete)
- Active → Dead (health <= 0)
- Dead → Despawned (cleanup timer)</content>
  <parameter name="filePath">c:\Users\jamai\Documents\vscode\spec-it\mmorpg-online\specs\001-the-goal-is\data-model.md
