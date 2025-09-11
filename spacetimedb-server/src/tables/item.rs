use crate::Item as ItemTable;

/// Item table implementation
/// This extends the Item struct defined in lib.rs with additional functionality
impl ItemTable {
    pub fn new(
        item_id: u64,
        name: String,
        item_type: String,
        rarity: String,
        damage_stat: u32,
        defense_stat: u32,
        magic_stat: u32,
    ) -> Self {
        Self {
            item_id,
            name,
            item_type,
            rarity,
            damage_stat,
            defense_stat,
            magic_stat,
        }
    }

    pub fn get_total_power(&self) -> u32 {
        self.damage_stat + self.defense_stat + self.magic_stat
    }

    pub fn is_weapon(&self) -> bool {
        self.item_type == "weapon"
    }

    pub fn is_armor(&self) -> bool {
        self.item_type == "armor"
    }

    pub fn is_consumable(&self) -> bool {
        self.item_type == "consumable"
    }

    pub fn is_common(&self) -> bool {
        self.rarity == "common"
    }

    pub fn is_rare(&self) -> bool {
        self.rarity == "rare"
    }

    pub fn is_epic(&self) -> bool {
        self.rarity == "epic"
    }

    pub fn is_legendary(&self) -> bool {
        self.rarity == "legendary"
    }

    pub fn get_rarity_multiplier(&self) -> f32 {
        match self.rarity.as_str() {
            "common" => 1.0,
            "rare" => 1.5,
            "epic" => 2.0,
            "legendary" => 3.0,
            _ => 1.0,
        }
    }

    pub fn get_effective_damage(&self) -> u32 {
        (self.damage_stat as f32 * self.get_rarity_multiplier()) as u32
    }

    pub fn get_effective_defense(&self) -> u32 {
        (self.defense_stat as f32 * self.get_rarity_multiplier()) as u32
    }

    pub fn get_effective_magic(&self) -> u32 {
        (self.magic_stat as f32 * self.get_rarity_multiplier()) as u32
    }

    pub fn get_display_name(&self) -> String {
        format!("{} [{}]", self.name, self.rarity)
    }

    pub fn can_equip(&self, player_level: u32) -> bool {
        // Simple level requirement based on item power
        let required_level = self.get_total_power() / 10;
        player_level >= required_level
    }
}
