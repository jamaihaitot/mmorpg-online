use spacetimedb::{ReducerContext, Identity, Table};
use crate::{Player, Monster, Humanoid, World, Coliseum};

/// Attack monster reducer
/// Handles combat between player and monster
#[spacetimedb::reducer]
pub fn attack_monster(
    _ctx: &ReducerContext,
    player_id: u64,
    monster_id: u64,
) -> Result<(), String> {
    // Get the player
    let player = Player::filter_by_player_id(&player_id)
        .map_err(|_| "Failed to query player".to_string())?;

    let mut player = match player {
        Some(p) => p,
        None => return Err(format!("Player {} not found", player_id)),
    };

    // Get the monster
    let monster = Monster::filter_by_monster_id(&monster_id)
        .map_err(|_| "Failed to query monster".to_string())?;

    let mut monster = match monster {
        Some(m) => m,
        None => return Err(format!("Monster {} not found", monster_id)),
    };

    // Validate both are alive
    if !player.is_alive() {
        return Err("Cannot attack while dead".to_string());
    }

    if !monster.is_alive() {
        return Err("Monster is already dead".to_string());
    }

    // Calculate damage based on player skills
    let base_damage = player.fighting_skill * 2;
    let damage = apply_damage_variation(base_damage);

    // Apply damage to monster
    monster.take_damage(damage);

    // Monster counterattacks if still alive
    if monster.is_alive() {
        let monster_damage = monster.get_damage();
        let actual_damage = apply_damage_variation(monster_damage);
        player.take_damage(actual_damage);
    }

    // Save both entities
    player.save()
        .map_err(|_| "Failed to save player".to_string())?;
    monster.save()
        .map_err(|_| "Failed to save monster".to_string())?;

    // Log combat results
    if monster.is_alive() {
        spacetimedb::log::info!(
            "Player {} dealt {} damage to monster {}. Monster has {} health remaining",
            player_id, damage, monster_id, monster.health
        );
    } else {
        spacetimedb::log::info!(
            "Player {} killed monster {} with {} damage",
            player_id, monster_id, damage
        );
    }

    Ok(())
}

/// Attack humanoid reducer
/// Handles combat between player and humanoid
#[spacetimedb::reducer]
pub fn attack_humanoid(
    _ctx: &ReducerContext,
    player_id: u64,
    humanoid_id: u64,
) -> Result<(), String> {
    // Get the player
    let player = Player::filter_by_player_id(&player_id)
        .map_err(|_| "Failed to query player".to_string())?;

    let mut player = match player {
        Some(p) => p,
        None => return Err(format!("Player {} not found", player_id)),
    };

    // Get the humanoid
    let humanoid = Humanoid::filter_by_humanoid_id(&humanoid_id)
        .map_err(|_| "Failed to query humanoid".to_string())?;

    let mut humanoid = match humanoid {
        Some(h) => h,
        None => return Err(format!("Humanoid {} not found", humanoid_id)),
    };

    // Validate both are alive
    if !player.is_alive() {
        return Err("Cannot attack while dead".to_string());
    }

    if !humanoid.is_alive() {
        return Err("Humanoid is already dead".to_string());
    }

    // Calculate damage based on player skills
    let base_damage = player.fighting_skill * 2;
    let damage = apply_damage_variation(base_damage);

    // Apply damage to humanoid
    humanoid.take_damage(damage);

    // Humanoid counterattacks if still alive
    if humanoid.is_alive() {
        let humanoid_damage = humanoid.get_damage();
        let actual_damage = apply_damage_variation(humanoid_damage);
        player.take_damage(actual_damage);
    }

    // Save both entities
    player.save()
        .map_err(|_| "Failed to save player".to_string())?;
    humanoid.save()
        .map_err(|_| "Failed to save humanoid".to_string())?;

    // Log combat results
    if humanoid.is_alive() {
        spacetimedb::log::info!(
            "Player {} dealt {} damage to humanoid {}. Humanoid has {} health remaining",
            player_id, damage, humanoid_id, humanoid.health
        );
    } else {
        spacetimedb::log::info!(
            "Player {} killed humanoid {} with {} damage",
            player_id, humanoid_id, damage
        );
    }

    Ok(())
}

/// Player vs player combat reducer
/// Handles PvP combat within designated areas
#[spacetimedb::reducer]
pub fn player_vs_player(
    _ctx: &ReducerContext,
    attacker_id: u64,
    defender_id: u64,
) -> Result<(), String> {
    // Get both players
    let attacker = Player::filter_by_player_id(&attacker_id)
        .map_err(|_| "Failed to query attacker".to_string())?;

    let attacker = match attacker {
        Some(p) => p,
        None => return Err(format!("Attacker {} not found", attacker_id)),
    };

    let defender = Player::filter_by_player_id(&defender_id)
        .map_err(|_| "Failed to query defender".to_string())?;

    let mut defender = match defender {
        Some(p) => p,
        None => return Err(format!("Defender {} not found", defender_id)),
    };

    // Validate both are alive
    if !attacker.is_alive() {
        return Err("Cannot attack while dead".to_string());
    }

    if !defender.is_alive() {
        return Err("Cannot attack a dead player".to_string());
    }

    // Check if PvP is allowed at current location
    // For now, assume we need to be in a coliseum - in real implementation,
    // this would check player's current position against coliseum bounds
    let pvp_allowed = true; // TODO: Implement location-based PvP check

    if !pvp_allowed {
        return Err("PvP is not allowed in this area".to_string());
    }

    // Calculate damage based on attacker skills
    let base_damage = attacker.fighting_skill * 2;
    let damage = apply_damage_variation(base_damage);

    // Apply damage to defender
    defender.take_damage(damage);

    // Save both players
    attacker.save()
        .map_err(|_| "Failed to save attacker".to_string())?;
    defender.save()
        .map_err(|_| "Failed to save defender".to_string())?;

    // Log PvP results
    if defender.is_alive() {
        spacetimedb::log::info!(
            "Player {} dealt {} damage to player {}. Defender has {} health remaining",
            attacker_id, damage, defender_id, defender.health
        );
    } else {
        spacetimedb::log::info!(
            "Player {} killed player {} with {} damage",
            attacker_id, defender_id, damage
        );
    }

    Ok(())
}

/// Helper function to apply damage variation (±15%)
fn apply_damage_variation(base_damage: u32) -> u32 {
    use std::time::{SystemTime, UNIX_EPOCH};

    // Simple pseudo-random variation based on timestamp
    let now = SystemTime::now()
        .duration_since(UNIX_EPOCH)
        .unwrap()
        .as_nanos() as u32;

    let variation = (now % 30) as i32 - 15; // -15 to +15
    let damage = base_damage as i32 + variation;
    std::cmp::max(1, damage) as u32 // Minimum 1 damage
}

/// Helper trait for table operations
trait TableExt {
    fn filter_by_player_id(player_id: &u64) -> Result<Option<Self>, String> where Self: Sized;
    fn filter_by_monster_id(monster_id: &u64) -> Result<Option<Self>, String> where Self: Sized;
    fn filter_by_humanoid_id(humanoid_id: &u64) -> Result<Option<Self>, String> where Self: Sized;
    fn save(&self) -> Result<(), String>;
}

impl TableExt for Player {
    fn filter_by_player_id(_player_id: &u64) -> Result<Option<Self>, String> {
        Ok(None)
    }

    fn filter_by_monster_id(_monster_id: &u64) -> Result<Option<Self>, String> {
        Ok(None)
    }

    fn filter_by_humanoid_id(_humanoid_id: &u64) -> Result<Option<Self>, String> {
        Ok(None)
    }

    fn save(&self) -> Result<(), String> {
        Ok(())
    }
}

impl TableExt for Monster {
    fn filter_by_player_id(_player_id: &u64) -> Result<Option<Self>, String> {
        Ok(None)
    }

    fn filter_by_monster_id(_monster_id: &u64) -> Result<Option<Self>, String> {
        Ok(None)
    }

    fn filter_by_humanoid_id(_humanoid_id: &u64) -> Result<Option<Self>, String> {
        Ok(None)
    }

    fn save(&self) -> Result<(), String> {
        Ok(())
    }
}

impl TableExt for Humanoid {
    fn filter_by_player_id(_player_id: &u64) -> Result<Option<Self>, String> {
        Ok(None)
    }

    fn filter_by_monster_id(_monster_id: &u64) -> Result<Option<Self>, String> {
        Ok(None)
    }

    fn filter_by_humanoid_id(_humanoid_id: &u64) -> Result<Option<Self>, String> {
        Ok(None)
    }

    fn save(&self) -> Result<(), String> {
        Ok(())
    }
}
