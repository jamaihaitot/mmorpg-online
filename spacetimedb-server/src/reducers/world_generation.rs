use spacetimedb::{ReducerContext, Identity, Table};
use crate::{World, Monster, Humanoid, Coliseum, Player};

/// Generate world reducer
/// Creates a new world with terrain and initial entities
#[spacetimedb::reducer]
pub fn generate_world(
    _ctx: &ReducerContext,
    world_id: u64,
    name: String,
    width: f32,
    height: f32,
    pvp_allowed: bool,
) -> Result<(), String> {
    // Create the world
    let world = World::new(
        world_id,
        name,
        0.0, 0.0, // bounds_x1, bounds_y1
        width, height, // bounds_x2, bounds_y2
        pvp_allowed,
    );

    // Generate terrain data (simplified - in real implementation this would be more complex)
    let terrain_data = generate_terrain_data(width as usize, height as usize);
    let mut world = world;
    world.update_terrain_data(terrain_data);

    // Save the world
    world.save()
        .map_err(|_| "Failed to save world".to_string())?;

    // Generate initial monsters and humanoids
    generate_initial_entities(world_id, width, height)?;

    // Log world creation
    spacetimedb::log::info!("Generated world {} with dimensions {}x{}", world_id, width, height);

    Ok(())
}

/// Scheduled reducer to regenerate world periodically
/// This runs automatically based on a schedule
#[spacetimedb::reducer]
pub fn regenerate_world(_ctx: &ReducerContext) -> Result<(), String> {
    // Find worlds that need regeneration
    let worlds_needing_regeneration = get_worlds_needing_regeneration()?;

    for world_id in worlds_needing_regeneration {
        let world = World::filter_by_world_id(&world_id)
            .map_err(|_| format!("Failed to query world {}", world_id))?
            .ok_or_else(|| format!("World {} not found", world_id))?;

        // Regenerate terrain
        let width = world.get_width() as usize;
        let height = world.get_height() as usize;
        let new_terrain = generate_terrain_data(width, height);

        let mut world = world;
        world.update_terrain_data(new_terrain);

        // Save updated world
        world.save()
            .map_err(|_| format!("Failed to save world {}", world_id))?;

        // Respawn entities
        respawn_entities(world_id)?;

        spacetimedb::log::info!("Regenerated world {}", world_id);
    }

    Ok(())
}

/// Enter coliseum reducer
/// Moves player into PvP area
#[spacetimedb::reducer]
pub fn enter_coliseum(
    _ctx: &ReducerContext,
    player_id: u64,
    coliseum_id: u64,
) -> Result<(), String> {
    // Get the player
    let player = Player::filter_by_player_id(&player_id)
        .map_err(|_| "Failed to query player".to_string())?;

    let mut player = match player {
        Some(p) => p,
        None => return Err(format!("Player {} not found", player_id)),
    };

    // Get the coliseum
    let coliseum = Coliseum::filter_by_coliseum_id(&coliseum_id)
        .map_err(|_| "Failed to query coliseum".to_string())?;

    let mut coliseum = match coliseum {
        Some(c) => c,
        None => return Err(format!("Coliseum {} not found", coliseum_id)),
    };

    // Check if coliseum can host another match
    const MAX_MATCHES: u32 = 5;
    if !coliseum.can_host_match(MAX_MATCHES) {
        return Err("Coliseum is at maximum capacity".to_string());
    }

    // Move player to coliseum center
    let center_x = coliseum.get_center_x();
    let center_y = coliseum.get_center_y();
    player.update_position(center_x, center_y);

    // Increment match count
    coliseum.increment_match_count();

    // Save both entities
    player.save()
        .map_err(|_| "Failed to save player".to_string())?;
    coliseum.save()
        .map_err(|_| "Failed to save coliseum".to_string())?;

    // Log entry
    spacetimedb::log::info!("Player {} entered coliseum {}", player_id, coliseum_id);

    Ok(())
}

/// Helper function to generate terrain data
fn generate_terrain_data(width: usize, height: usize) -> Vec<u8> {
    use std::time::{SystemTime, UNIX_EPOCH};

    // Simple pseudo-random terrain generation
    let mut terrain = Vec::with_capacity(width * height);
    let seed = SystemTime::now()
        .duration_since(UNIX_EPOCH)
        .unwrap()
        .as_nanos() as u32;

    for y in 0..height {
        for x in 0..width {
            // Simple noise-like pattern
            let value = ((x as u32 * 17 + y as u32 * 23 + seed) % 256) as u8;
            terrain.push(value);
        }
    }

    terrain
}

/// Generate initial entities for a new world
fn generate_initial_entities(world_id: u64, width: f32, height: f32) -> Result<(), String> {
    // Generate some monsters
    for i in 0..10 {
        let monster_id = world_id * 1000 + i as u64;
        let monster = Monster::new(
            monster_id,
            "Goblin".to_string(),
            (i as f32 * 50.0) % width,
            (i as f32 * 30.0) % height,
            15, // damage
            world_id,
        );

        monster.save()
            .map_err(|_| format!("Failed to save monster {}", monster_id))?;
    }

    // Generate some humanoids
    for i in 0..5 {
        let humanoid_id = world_id * 1000 + 100 + i as u64;
        let humanoid = Humanoid::new(
            humanoid_id,
            "Bandit".to_string(),
            (i as f32 * 80.0) % width,
            (i as f32 * 60.0) % height,
            20, // damage
            "aggressive".to_string(),
            world_id,
        );

        humanoid.save()
            .map_err(|_| format!("Failed to save humanoid {}", humanoid_id))?;
    }

    Ok(())
}

/// Get worlds that need regeneration
fn get_worlds_needing_regeneration() -> Result<Vec<u64>, String> {
    // This is a placeholder - in real implementation would query all worlds
    // and check their last_generated timestamp
    Ok(vec![1]) // Return world 1 as example
}

/// Respawn entities in a world
fn respawn_entities(world_id: u64) -> Result<(), String> {
    // This is a placeholder - in real implementation would:
    // 1. Remove old entities that should despawn
    // 2. Spawn new entities based on world state
    spacetimedb::log::info!("Respawning entities in world {}", world_id);
    Ok(())
}

/// Helper trait for table operations
trait TableExt {
    fn filter_by_world_id(world_id: &u64) -> Result<Option<Self>, String> where Self: Sized;
    fn filter_by_coliseum_id(coliseum_id: &u64) -> Result<Option<Self>, String> where Self: Sized;
    fn filter_by_player_id(player_id: &u64) -> Result<Option<Self>, String> where Self: Sized;
    fn save(&self) -> Result<(), String>;
}

impl TableExt for World {
    fn filter_by_world_id(_world_id: &u64) -> Result<Option<Self>, String> {
        Ok(None)
    }

    fn filter_by_coliseum_id(_coliseum_id: &u64) -> Result<Option<Self>, String> {
        Ok(None)
    }

    fn filter_by_player_id(_player_id: &u64) -> Result<Option<Self>, String> {
        Ok(None)
    }

    fn save(&self) -> Result<(), String> {
        Ok(())
    }
}

impl TableExt for Coliseum {
    fn filter_by_world_id(_world_id: &u64) -> Result<Option<Self>, String> {
        Ok(None)
    }

    fn filter_by_coliseum_id(_coliseum_id: &u64) -> Result<Option<Self>, String> {
        Ok(None)
    }

    fn filter_by_player_id(_player_id: &u64) -> Result<Option<Self>, String> {
        Ok(None)
    }

    fn save(&self) -> Result<(), String> {
        Ok(())
    }
}

impl TableExt for Player {
    fn filter_by_world_id(_world_id: &u64) -> Result<Option<Self>, String> {
        Ok(None)
    }

    fn filter_by_coliseum_id(_coliseum_id: &u64) -> Result<Option<Self>, String> {
        Ok(None)
    }

    fn filter_by_player_id(_player_id: &u64) -> Result<Option<Self>, String> {
        Ok(None)
    }

    fn save(&self) -> Result<(), String> {
        Ok(())
    }
}

impl TableExt for Monster {
    fn filter_by_world_id(_world_id: &u64) -> Result<Option<Self>, String> {
        Ok(None)
    }

    fn filter_by_coliseum_id(_coliseum_id: &u64) -> Result<Option<Self>, String> {
        Ok(None)
    }

    fn filter_by_player_id(_player_id: &u64) -> Result<Option<Self>, String> {
        Ok(None)
    }

    fn save(&self) -> Result<(), String> {
        Ok(())
    }
}

impl TableExt for Humanoid {
    fn filter_by_world_id(_world_id: &u64) -> Result<Option<Self>, String> {
        Ok(None)
    }

    fn filter_by_coliseum_id(_coliseum_id: &u64) -> Result<Option<Self>, String> {
        Ok(None)
    }

    fn filter_by_player_id(_player_id: &u64) -> Result<Option<Self>, String> {
        Ok(None)
    }

    fn save(&self) -> Result<(), String> {
        Ok(())
    }
}
