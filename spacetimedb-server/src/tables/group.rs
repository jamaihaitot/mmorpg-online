use crate::Group as GroupTable;

/// Group table implementation
/// This extends the Group struct defined in lib.rs with additional functionality
impl GroupTable {
    pub fn new(
        group_id: u64,
        leader_id: u64,
        voice_channel: String,
    ) -> Self {
        Self {
            group_id,
            leader_id,
            member_count: 1, // Leader counts as first member
            voice_channel,
        }
    }

    pub fn get_leader_id(&self) -> u64 {
        self.leader_id
    }

    pub fn get_member_count(&self) -> u32 {
        self.member_count
    }

    pub fn get_voice_channel(&self) -> &str {
        &self.voice_channel
    }

    pub fn set_voice_channel(&mut self, channel: String) {
        self.voice_channel = channel;
    }

    pub fn is_leader(&self, player_id: u64) -> bool {
        self.leader_id == player_id
    }

    pub fn can_add_member(&self, max_members: u32) -> bool {
        self.member_count < max_members
    }

    pub fn add_member(&mut self) -> Result<(), String> {
        if self.member_count >= 10 { // Default max group size
            return Err("Group is full".to_string());
        }
        self.member_count += 1;
        Ok(())
    }

    pub fn remove_member(&mut self) -> Result<(), String> {
        if self.member_count <= 1 {
            return Err("Cannot remove last member from group".to_string());
        }
        self.member_count -= 1;
        Ok(())
    }

    pub fn is_empty(&self) -> bool {
        self.member_count == 0
    }

    pub fn is_full(&self, max_members: u32) -> bool {
        self.member_count >= max_members
    }

    pub fn get_available_slots(&self, max_members: u32) -> u32 {
        if self.member_count >= max_members {
            0
        } else {
            max_members - self.member_count
        }
    }

    pub fn change_leader(&mut self, new_leader_id: u64) {
        self.leader_id = new_leader_id;
    }

    pub fn disband(&mut self) {
        self.member_count = 0;
    }
}
