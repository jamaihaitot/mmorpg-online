use crate::Coliseum as ColiseumTable;

/// Coliseum table implementation
/// This extends the Coliseum struct defined in lib.rs with additional functionality
impl ColiseumTable {
    pub fn new(
        coliseum_id: u64,
        world_id: u64,
        bounds_x1: f32,
        bounds_y1: f32,
        bounds_x2: f32,
        bounds_y2: f32,
    ) -> Self {
        Self {
            coliseum_id,
            world_id,
            bounds_x1,
            bounds_y1,
            bounds_x2,
            bounds_y2,
            active_match_count: 0,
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

    pub fn get_world_id(&self) -> u64 {
        self.world_id
    }

    pub fn has_active_matches(&self) -> bool {
        self.active_match_count > 0
    }

    pub fn increment_match_count(&mut self) {
        self.active_match_count += 1;
    }

    pub fn decrement_match_count(&mut self) {
        if self.active_match_count > 0 {
            self.active_match_count -= 1;
        }
    }

    pub fn get_active_match_count(&self) -> u32 {
        self.active_match_count
    }

    pub fn is_full(&self, max_matches: u32) -> bool {
        self.active_match_count >= max_matches
    }

    pub fn can_host_match(&self, max_matches: u32) -> bool {
        !self.is_full(max_matches)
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
