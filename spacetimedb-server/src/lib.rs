#![allow(unused_imports)]

use spacetimedb::{Identity, ReducerContext, Table};

mod reducers;
mod tables;

#[spacetimedb::table(name = players, public)]
pub struct Player {
    #[primary_key]
    player_id: u64,
    identity: Identity,
    name: String,
    position_x: f32,
    position_y: f32,
    health: u32,
    max_health: u32,
    magic_skill: u32,
    fighting_skill: u32,
    voice_enabled: bool,
    controller_connected: bool,
}

#[spacetimedb::table(name = monsters, public)]
pub struct Monster {
    #[primary_key]
    monster_id: u64,
    monster_type: String,
    position_x: f32,
    position_y: f32,
    health: u32,
    damage: u32,
    spawn_time: u64,
    world_id: u64,
}

#[spacetimedb::table(name = humanoids, public)]
pub struct Humanoid {
    #[primary_key]
    humanoid_id: u64,
    humanoid_type: String,
    position_x: f32,
    position_y: f32,
    health: u32,
    damage: u32,
    behavior: String,
    world_id: u64,
}

#[spacetimedb::table(name = worlds, public)]
pub struct World {
    #[primary_key]
    world_id: u64,
    name: String,
    bounds_x1: f32,
    bounds_y1: f32,
    bounds_x2: f32,
    bounds_y2: f32,
    terrain_data: Vec<u8>,
    last_generated: u64,
    pvp_allowed: bool,
}

#[spacetimedb::table(name = coliseums, public)]
pub struct Coliseum {
    #[primary_key]
    coliseum_id: u64,
    world_id: u64,
    bounds_x1: f32,
    bounds_y1: f32,
    bounds_x2: f32,
    bounds_y2: f32,
    active_match_count: u32,
}

#[spacetimedb::table(name = items, public)]
pub struct Item {
    #[primary_key]
    item_id: u64,
    name: String,
    item_type: String,
    rarity: String,
    damage_stat: u32,
    defense_stat: u32,
    magic_stat: u32,
}

#[spacetimedb::table(name = groups, public)]
pub struct Group {
    #[primary_key]
    group_id: u64,
    leader_id: u64,
    member_count: u32,
    voice_channel: String,
}

#[spacetimedb::reducer]
pub fn init(_ctx: &ReducerContext) -> Result<(), String> {
    // Initialize the game world
    Ok(())
}
