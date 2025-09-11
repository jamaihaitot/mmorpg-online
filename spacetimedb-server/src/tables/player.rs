use spacetimedb::Identity;

/// Player table implementation
/// This extends the Player struct defined in lib.rs with additional functionality
use crate::Player as PlayerTable;

impl PlayerTable {
    pub fn new(
        player_id: u64,
        identity: Identity,
        name: String,
        position_x: f32,
        position_y: f32,
    ) -> Self {
        Self {
            player_id,
            identity,
            name,
            position_x,
            position_y,
            health: 100, // Default health
            max_health: 100,
            magic_skill: 1,
            fighting_skill: 1,
            voice_enabled: false,
            controller_connected: false,
        }
    }

    pub fn is_alive(&self) -> bool {
        self.health > 0
    }

    pub fn take_damage(&mut self, damage: u32) {
        if damage >= self.health {
            self.health = 0;
        } else {
            self.health -= damage;
        }
    }

    pub fn heal(&mut self, amount: u32) {
        self.health = std::cmp::min(self.health + amount, self.max_health);
    }

    pub fn update_position(&mut self, x: f32, y: f32) {
        self.position_x = x;
        self.position_y = y;
    }

    pub fn level_up_magic(&mut self) {
        self.magic_skill += 1;
    }

    pub fn level_up_fighting(&mut self) {
        self.fighting_skill += 1;
    }

    pub fn set_voice_enabled(&mut self, enabled: bool) {
        self.voice_enabled = enabled;
    }

    pub fn set_controller_connected(&mut self, connected: bool) {
        self.controller_connected = connected;
    }

    pub fn get_nearby_players(&self, _radius: f32) -> Vec<PlayerTable> {
        // This will be implemented when table query APIs are available
        // For now, return empty vec as placeholder
        vec![]
    }
}

// Note: SpacetimeDB modules are tested through integration tests
// using the SpacetimeDB CLI and client connections, not unit tests
