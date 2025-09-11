use crate::Monster as MonsterTable;

/// Monster table implementation
/// This extends the Monster struct defined in lib.rs with additional functionality
impl MonsterTable {
    pub fn new(
        monster_id: u64,
        monster_type: String,
        position_x: f32,
        position_y: f32,
        damage: u32,
        world_id: u64,
    ) -> Self {
        Self {
            monster_id,
            monster_type,
            position_x,
            position_y,
            health: 50, // Default health for monsters
            damage,
            spawn_time: std::time::SystemTime::now()
                .duration_since(std::time::UNIX_EPOCH)
                .unwrap()
                .as_secs(),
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
        &self.monster_type
    }

    pub fn is_in_world(&self, world_id: u64) -> bool {
        self.world_id == world_id
    }

    pub fn get_age_seconds(&self) -> u64 {
        let now = std::time::SystemTime::now()
            .duration_since(std::time::UNIX_EPOCH)
            .unwrap()
            .as_secs();
        now.saturating_sub(self.spawn_time)
    }

    pub fn should_despawn(&self, max_age_seconds: u64) -> bool {
        self.get_age_seconds() > max_age_seconds
    }
}
