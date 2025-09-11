use spacetimedb::{ReducerContext, Identity, Table};
use crate::{Player, World};

/// Move player reducer
/// Validates and updates player position within world bounds
#[spacetimedb::reducer]
pub fn move_player(
    _ctx: &ReducerContext,
    player_id: u64,
    target_x: f32,
    target_y: f32,
) -> Result<(), String> {
    // Get the player
    let player = Player::filter_by_player_id(&player_id)
        .map_err(|_| "Failed to query player".to_string())?;

    let mut player = match player {
        Some(p) => p,
        None => return Err(format!("Player {} not found", player_id)),
    };

    // Validate player is alive
    if !player.is_alive() {
        return Err("Cannot move while dead".to_string());
    }

    // Get the world to validate bounds
    // For now, assume world_id 1 exists - in a real implementation,
    // you'd get this from player data or current context
    let world_id = 1; // TODO: Get from player or context
    let world = World::filter_by_world_id(&world_id)
        .map_err(|_| "Failed to query world".to_string())?;

    if let Some(world) = world {
        // Validate target position is within world bounds
        if !world.contains_point(target_x, target_y) {
            return Err(format!(
                "Position ({}, {}) is outside world bounds",
                target_x, target_y
            ));
        }
    }

    // Update player position
    player.position_x = target_x;
    player.position_y = target_y;

    // Save the updated player
    player.save()
        .map_err(|_| "Failed to save player position".to_string())?;

    // Log the movement for debugging
    spacetimedb::log::info!("Player {} moved to ({}, {})", player_id, target_x, target_y);

    Ok(())
}

/// Helper trait for table operations
trait TableExt {
    fn filter_by_player_id(player_id: &u64) -> Result<Option<Self>, String> where Self: Sized;
    fn filter_by_world_id(world_id: &u64) -> Result<Option<Self>, String> where Self: Sized;
    fn save(&self) -> Result<(), String>;
}

impl TableExt for Player {
    fn filter_by_player_id(_player_id: &u64) -> Result<Option<Self>, String> {
        // This is a placeholder - actual implementation would use Spacetimedb query API
        // For now, return None to indicate player not found
        Ok(None)
    }

    fn filter_by_world_id(_world_id: &u64) -> Result<Option<Self>, String> {
        // This is a placeholder - actual implementation would use Spacetimedb query API
        Ok(None)
    }

    fn save(&self) -> Result<(), String> {
        // This is a placeholder - actual implementation would use Spacetimedb update API
        Ok(())
    }
}

impl TableExt for World {
    fn filter_by_player_id(_player_id: &u64) -> Result<Option<Self>, String> {
        // This is a placeholder - actual implementation would use Spacetimedb query API
        Ok(None)
    }

    fn filter_by_world_id(_world_id: &u64) -> Result<Option<Self>, String> {
        // This is a placeholder - actual implementation would use Spacetimedb query API
        Ok(None)
    }

    fn save(&self) -> Result<(), String> {
        // This is a placeholder - actual implementation would use Spacetimedb update API
        Ok(())
    }
}
