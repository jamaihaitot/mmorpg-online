use crate::Humanoid as HumanoidTable;

/// Humanoid table implementation
/// This extends the Humanoid struct defined in lib.rs with additional functionality
impl HumanoidTable {
    pub fn new(
        humanoid_id: u64,
        humanoid_type: String,
        position_x: f32,
        position_y: f32,
        damage: u32,
        behavior: String,
        world_id: u64,
    ) -> Self {
        Self {
            humanoid_id,
            humanoid_type,
            position_x,
            position_y,
            health: 75, // Default health for humanoids (higher than monsters)
            damage,
            behavior,
            world_id,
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

    pub fn update_position(&mut self, x: f32, y: f32) {
        self.position_x = x;
        self.position_y = y;
    }

    pub fn get_damage(&self) -> u32 {
        self.damage
    }

    pub fn get_type(&self) -> &str {
        &self.humanoid_type
    }

    pub fn get_behavior(&self) -> &str {
        &self.behavior
    }

    pub fn is_in_world(&self, world_id: u64) -> bool {
        self.world_id == world_id
    }

    pub fn is_aggressive(&self) -> bool {
        matches!(self.behavior.as_str(), "aggressive" | "hostile")
    }

    pub fn is_passive(&self) -> bool {
        matches!(self.behavior.as_str(), "passive" | "neutral")
    }

    pub fn is_guard(&self) -> bool {
        self.humanoid_type == "guard"
    }

    pub fn is_bandit(&self) -> bool {
        self.humanoid_type == "bandit"
    }
}
