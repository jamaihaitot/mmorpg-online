# Tasks: MMORPG Online Game

**Input**: Design documents from `/specs/001-the-goal-is/`
**Prerequisites**: plan.md (required), research.md, data-model.md, contracts/

## Execution Flow (main)

```
1. Load plan.md from feature directory
   → If not found: ERROR "No implementation plan found"
   → Extract: tech stack, libraries, structure
2. Load optional design documents:
   → data-model.md: Extract entities → model tasks
   → contracts/: Each file → contract test task
   → research.md: Extract decisions → setup tasks
3. Generate tasks by category:
   → Setup: project init, dependencies, linting
   → Tests: contract tests, integration tests
   → Core: models, services, CLI commands
   → Integration: DB, middleware, logging
   → Polish: unit tests, performance, docs
4. Apply task rules:
   → Different files = mark [P] for parallel
   → Same file = sequential (no [P])
   → Tests before implementation (TDD)
5. Number tasks sequentially (T001, T002...)
6. Generate dependency graph
7. Create parallel execution examples
8. Validate task completeness:
   → All contracts have tests?
   → All entities have models?
   → All endpoints implemented?
9. Return: SUCCESS (tasks ready for execution)
```

## Format: `[ID] [P?] Description`

- **[P]**: Can run in parallel (different files, no dependencies)
- Include exact file paths in descriptions

## Path Conventions

- **Godot Client**: `godot-client/`
- **Spacetimedb Server**: `spacetimedb-server/`
- Paths shown below follow the implementation plan structure

## Phase 3.1: Setup

- [x] T001 Create Godot project structure in godot-client/
- [x] T002 Create Spacetimedb module structure in spacetimedb-server/
- [x] T003 [P] Configure Godot project settings and export templates
- [x] T004 [P] Initialize Rust project with Spacetimedb dependencies
- [x] T005 [P] Set up testing frameworks (GUT for Godot, cargo test for Rust)

## Phase 3.2: Tests First (TDD) ⚠️ MUST COMPLETE BEFORE 3.3

**CRITICAL: These tests MUST be written and MUST FAIL before ANY implementation**

- [x] T006 [P] Contract test for player movement reducers in spacetimedb-server/tests/test_player_movement.rs
- [x] T007 [P] Contract test for group management reducers in spacetimedb-server/tests/test_group_management.rs
- [x] T008 [P] Contract test for combat system reducers in spacetimedb-server/tests/test_combat_system.rs
- [x] T009 [P] Contract test for world generation reducers in spacetimedb-server/tests/test_world_generation.rs
- [x] T010 [P] Integration test for basic player setup and movement in godot-client/tests/test_player_setup.gd
- [x] T011 [P] Integration test for cooperative combat in godot-client/tests/test_cooperative_combat.gd
- [x] T012 [P] Integration test for voice chat communication in godot-client/tests/test_voice_chat.gd
- [x] T013 [P] Integration test for procedural world generation in godot-client/tests/test_world_generation.gd
- [x] T014 [P] Integration test for PvP in coliseum in godot-client/tests/test_pvp_coliseum.gd
- [x] T015 [P] Integration test for skill balance in godot-client/tests/test_skill_balance.gd

## Phase 3.3: Core Implementation (ONLY after tests are failing)

- [x] T016 [P] Player table in spacetimedb-server/src/tables/player.rs
- [ ] T017 [P] Monster table in spacetimedb-server/src/tables/monster.rs
- [ ] T018 [P] Humanoid table in spacetimedb-server/src/tables/humanoid.rs
- [ ] T019 [P] World table in spacetimedb-server/src/tables/world.rs
- [ ] T020 [P] Coliseum table in spacetimedb-server/src/tables/coliseum.rs
- [ ] T021 [P] Item table in spacetimedb-server/src/tables/item.rs
- [ ] T022 [P] Group table in spacetimedb-server/src/tables/group.rs
- [ ] T023 move_player reducer implementation in spacetimedb-server/src/reducers/player_movement.rs
- [ ] T024 join_group reducer implementation in spacetimedb-server/src/reducers/group_management.rs
- [ ] T025 leave_group reducer implementation in spacetimedb-server/src/reducers/group_management.rs
- [ ] T026 attack_monster reducer implementation in spacetimedb-server/src/reducers/combat.rs
- [ ] T027 attack_humanoid reducer implementation in spacetimedb-server/src/reducers/combat.rs
- [ ] T028 player_vs_player reducer implementation in spacetimedb-server/src/reducers/combat.rs
- [ ] T029 generate_world reducer implementation in spacetimedb-server/src/reducers/world_generation.rs
- [ ] T030 regenerate_world scheduled reducer in spacetimedb-server/src/reducers/world_generation.rs
- [ ] T031 enter_coliseum reducer implementation in spacetimedb-server/src/reducers/world_generation.rs
- [ ] T032 Godot player movement scene in godot-client/scenes/player_movement.tscn
- [ ] T033 Godot player movement script in godot-client/scripts/player_movement.gd
- [ ] T034 Godot controller input handler in godot-client/scripts/controller_input.gd
- [ ] T035 Godot combat system script in godot-client/scripts/combat_system.gd
- [ ] T036 Godot world generation script in godot-client/scripts/world_generation.gd
- [ ] T037 Godot voice chat integration in godot-client/scripts/voice_chat.gd
- [ ] T038 Godot UI for group management in godot-client/scenes/group_ui.tscn
- [ ] T039 Godot UI for combat in godot-client/scenes/combat_ui.tscn

## Phase 3.4: Integration

- [ ] T040 Connect Godot client to Spacetimedb server
- [ ] T041 Implement real-time state synchronization
- [ ] T042 Add network error handling and reconnection
- [ ] T043 Integrate controller support across platforms
- [ ] T044 Implement voice chat audio routing
- [ ] T045 Add procedural generation scheduling
- [ ] T046 PvP area detection and enforcement

## Phase 3.5: Polish

- [ ] T047 [P] Unit tests for Godot scripts in godot-client/tests/unit/
- [ ] T048 [P] Unit tests for Rust modules in spacetimedb-server/tests/unit/
- [ ] T049 Performance optimization for 60 FPS target
- [ ] T050 Network latency optimization (<100ms)
- [ ] T051 Cross-platform testing (Windows, macOS, Linux)
- [ ] T052 [P] Update documentation in docs/
- [ ] T053 Remove code duplication
- [ ] T054 Run quickstart validation scenarios
- [ ] T055 Final security review and hardening

## Dependencies

- Setup tasks (T001-T005) before all others
- Tests (T006-T015) before implementation (T016-T046)
- Tables (T016-T022) before reducers (T023-T031)
- Spacetimedb implementation before Godot integration (T032-T046)
- Core implementation before polish (T047-T055)

## Parallel Example

```
# Launch T006-T009 together (contract tests):
Task: "Contract test for player movement reducers in spacetimedb-server/tests/test_player_movement.rs"
Task: "Contract test for group management reducers in spacetimedb-server/tests/test_group_management.rs"
Task: "Contract test for combat system reducers in spacetimedb-server/tests/test_combat_system.rs"
Task: "Contract test for world generation reducers in spacetimedb-server/tests/test_world_generation.rs"

# Launch T010-T015 together (integration tests):
Task: "Integration test for basic player setup and movement in godot-client/tests/test_player_setup.gd"
Task: "Integration test for cooperative combat in godot-client/tests/test_cooperative_combat.gd"
Task: "Integration test for voice chat communication in godot-client/tests/test_voice_chat.gd"
Task: "Integration test for procedural world generation in godot-client/tests/test_world_generation.gd"
Task: "Integration test for PvP in coliseum in godot-client/tests/test_pvp_coliseum.gd"
Task: "Integration test for skill balance in godot-client/tests/test_skill_balance.gd"
```

## Notes

- [P] tasks = different files, no dependencies
- Verify tests fail before implementing
- Commit after each task
- Avoid: vague tasks, same file conflicts
- Total tasks: 55
- Estimated completion: 4-6 weeks with 2 developers

## Task Generation Rules

_Applied during main() execution_

1. **From Contracts**:

   - Each contract file → contract test task [P]
   - Each reducer → implementation task

2. **From Data Model**:

   - Each entity → table creation task [P]
   - Relationships → reducer logic

3. **From User Stories**:

   - Each scenario → integration test [P]
   - Quickstart scenarios → validation tasks

4. **Ordering**:
   - Setup → Tests → Tables → Reducers → Godot → Integration → Polish
   - Dependencies block parallel execution

## Validation Checklist

_GATE: Checked by main() before returning_

- [x] All contracts have corresponding tests (4 contract tests)
- [x] All entities have table tasks (7 table tasks)
- [x] All tests come before implementation
- [x] Parallel tasks truly independent
- [x] Each task specifies exact file path
- [x] No task modifies same file as another [P] task</content>
      <parameter name="filePath">c:\Users\jamai\Documents\vscode\spec-it\mmorpg-online\specs\001-the-goal-is\tasks.md
