use spacetimedb::{ReducerContext, Identity, Table};
use crate::{Player, Group};

/// Join group reducer
/// Allows a player to join an existing group
#[spacetimedb::reducer]
pub fn join_group(
    _ctx: &ReducerContext,
    player_id: u64,
    group_id: u64,
) -> Result<(), String> {
    // Get the player
    let player = Player::filter_by_player_id(&player_id)
        .map_err(|_| "Failed to query player".to_string())?;

    let _player = match player {
        Some(p) => p,
        None => return Err(format!("Player {} not found", player_id)),
    };

    // Get the group
    let group = Group::filter_by_group_id(&group_id)
        .map_err(|_| "Failed to query group".to_string())?;

    let mut group = match group {
        Some(g) => g,
        None => return Err(format!("Group {} not found", group_id)),
    };

    // Check if group is full
    const MAX_GROUP_SIZE: u32 = 10;
    if group.is_full(MAX_GROUP_SIZE) {
        return Err("Group is full".to_string());
    }

    // Add player to group
    group.add_member()
        .map_err(|e| format!("Failed to add member: {}", e))?;

    // Save the updated group
    group.save()
        .map_err(|_| "Failed to save group".to_string())?;

    // Log the join
    spacetimedb::log::info!("Player {} joined group {}", player_id, group_id);

    Ok(())
}

/// Leave group reducer
/// Allows a player to leave their current group
#[spacetimedb::reducer]
pub fn leave_group(
    _ctx: &ReducerContext,
    player_id: u64,
    group_id: u64,
) -> Result<(), String> {
    // Get the group
    let group = Group::filter_by_group_id(&group_id)
        .map_err(|_| "Failed to query group".to_string())?;

    let mut group = match group {
        Some(g) => g,
        None => return Err(format!("Group {} not found", group_id)),
    };

    // Check if player is the leader
    if group.is_leader(player_id) {
        // If leader is leaving and there are other members,
        // we need to assign a new leader (simplified - just disband for now)
        if group.get_member_count() > 1 {
            return Err("Leader cannot leave group with members. Transfer leadership first.".to_string());
        }
    }

    // Remove player from group
    group.remove_member()
        .map_err(|e| format!("Failed to remove member: {}", e))?;

    // If group is now empty, it will be cleaned up by scheduled reducer
    let should_disband = group.get_member_count() == 0;

    // Save the updated group
    group.save()
        .map_err(|_| "Failed to save group".to_string())?;

    // Log the leave
    spacetimedb::log::info!("Player {} left group {}", player_id, group_id);

    if should_disband {
        spacetimedb::log::info!("Group {} is now empty and will be disbanded", group_id);
    }

    Ok(())
}

/// Helper trait for table operations
trait TableExt {
    fn filter_by_player_id(player_id: &u64) -> Result<Option<Self>, String> where Self: Sized;
    fn filter_by_group_id(group_id: &u64) -> Result<Option<Self>, String> where Self: Sized;
    fn save(&self) -> Result<(), String>;
}

impl TableExt for Player {
    fn filter_by_player_id(_player_id: &u64) -> Result<Option<Self>, String> {
        // This is a placeholder - actual implementation would use Spacetimedb query API
        Ok(None)
    }

    fn filter_by_group_id(_group_id: &u64) -> Result<Option<Self>, String> {
        // This is a placeholder - actual implementation would use Spacetimedb query API
        Ok(None)
    }

    fn save(&self) -> Result<(), String> {
        // This is a placeholder - actual implementation would use Spacetimedb update API
        Ok(())
    }
}

impl TableExt for Group {
    fn filter_by_player_id(_player_id: &u64) -> Result<Option<Self>, String> {
        // This is a placeholder - actual implementation would use Spacetimedb query API
        Ok(None)
    }

    fn filter_by_group_id(_group_id: &u64) -> Result<Option<Self>, String> {
        // This is a placeholder - actual implementation would use Spacetimedb query API
        Ok(None)
    }

    fn save(&self) -> Result<(), String> {
        // This is a placeholder - actual implementation would use Spacetimedb update API
        Ok(())
    }
}
