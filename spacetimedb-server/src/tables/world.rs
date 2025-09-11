use crate::World as WorldTable;

/// World table implementation
/// This extends the World struct defined in lib.rs with additional functionality
impl WorldTable {
    pub fn new(
        world_id: u64,
        name: String,
        bounds_x1: f32,
        bounds_y1: f32,
        bounds_x2: f32,
        bounds_y2: f32,
        pvp_allowed: bool,
    ) -> Self {
        Self {
            world_id,
            name,
            bounds_x1,
            bounds_y1,
            bounds_x2,
            bounds_y2,
            terrain_data: Vec::new(), // Will be populated during generation
            last_generated: std::time::SystemTime::now()
                .duration_since(std::time::UNIX_EPOCH)
                .unwrap()
                .as_secs(),
            pvp_allowed,
        }
    }

    pub fn get_width(&self) -> f32 {
        self.bounds_x2 - self.bounds_x1
    }

    pub fn get_height(&self) -> f32 {
        self.bounds_y2 - self.bounds_y1
    }

    pub fn contains_point(&self, x: f32, y: f32) -> bool {
        x >= self.bounds_x1 && x <= self.bounds_x2 && y >= self.bounds_y1 && y <= self.bounds_y2
    }

    pub fn get_center_x(&self) -> f32 {
        (self.bounds_x1 + self.bounds_x2) / 2.0
    }

    pub fn get_center_y(&self) -> f32 {
        (self.bounds_y1 + self.bounds_y2) / 2.0
    }

    pub fn update_terrain_data(&mut self, data: Vec<u8>) {
        self.terrain_data = data;
        self.last_generated = std::time::SystemTime::now()
            .duration_since(std::time::UNIX_EPOCH)
            .unwrap()
            .as_secs();
    }

    pub fn get_terrain_data(&self) -> &[u8] {
        &self.terrain_data
    }

    pub fn is_pvp_allowed(&self) -> bool {
        self.pvp_allowed
    }

    pub fn set_pvp_allowed(&mut self, allowed: bool) {
        self.pvp_allowed = allowed;
    }

    pub fn get_age_seconds(&self) -> u64 {
        let now = std::time::SystemTime::now()
            .duration_since(std::time::UNIX_EPOCH)
            .unwrap()
            .as_secs();
        now.saturating_sub(self.last_generated)
    }

    pub fn needs_regeneration(&self, max_age_seconds: u64) -> bool {
        self.get_age_seconds() > max_age_seconds
    }

    pub fn get_bounds_rect(&self) -> (f32, f32, f32, f32) {
        (
            self.bounds_x1,
            self.bounds_y1,
            self.bounds_x2,
            self.bounds_y2,
        )
    }
}
