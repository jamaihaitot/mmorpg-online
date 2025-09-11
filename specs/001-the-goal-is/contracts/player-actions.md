# Player Movement Contract

## Reducer: move_player
**Purpose**: Handle player movement requests  
**Parameters**:
- `target_position` (Vector2): Desired position
- `timestamp` (u64): Client timestamp

**Returns**: Result<(), String>

**Logic**:
1. Validate target position is within world bounds
2. Check for collision with terrain/obstacles
3. Update player position
4. Broadcast position update to nearby players

**Preconditions**:
- Player exists and is authenticated
- Target position is reachable

**Postconditions**:
- Player position updated
- Nearby players notified

## Reducer: join_group
**Purpose**: Add player to cooperative group  
**Parameters**:
- `group_id` (u64): Target group ID

**Returns**: Result<(), String>

**Logic**:
1. Validate group exists and has space
2. Add player to group members
3. Update voice channel if needed
4. Notify group members

## Reducer: leave_group
**Purpose**: Remove player from group  
**Parameters**: None

**Returns**: Result<(), String>

**Logic**:
1. Remove player from current group
2. Update group leadership if necessary
3. Close voice channel if group empty</content>
<parameter name="filePath">c:\Users\jamai\Documents\vscode\spec-it\mmorpg-online\specs\001-the-goal-is\contracts\player-actions.json
