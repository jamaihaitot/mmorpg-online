# Implementation Plan: MMORPG Online Game

**Branch**: `001-the-goal-is` | **Date**: September 9, 2025 | **Spec**: c:\Users\jamai\Documents\vscode\spec-it\mmorpg-online\specs\001-the-goal-is\spec.md
**Input**: Feature specification from `/specs/001-the-goal-is/spec.md`

## Execution Flow (/plan command scope)

```
1. Load feature spec from Input path
   → If not found: ERROR "No feature spec at {path}"
2. Fill Technical Context (scan for NEEDS CLARIFICATION)
   → Detect Project Type from context (web=frontend+backend, mobile=app+api)
   → Set Structure Decision based on project type
3. Evaluate Constitution Check section below
   → If violations exist: Document in Complexity Tracking
   → If no justification possible: ERROR "Simplify approach first"
   → Update Progress Tracking: Initial Constitution Check
4. Execute Phase 0 → research.md
   → If NEEDS CLARIFICATION remain: ERROR "Resolve unknowns"
5. Execute Phase 1 → contracts, data-model.md, quickstart.md, agent-specific template file (e.g., `CLAUDE.md` for Claude Code, `.github/copilot-instructions.md` for GitHub Copilot, or `GEMINI.md` for Gemini CLI).
6. Re-evaluate Constitution Check section
   → If new violations: Refactor design, return to Phase 1
   → Update Progress Tracking: Post-Design Constitution Check
7. Plan Phase 2 → Describe task generation approach (DO NOT create tasks.md)
8. STOP - Ready for /tasks command
```

**IMPORTANT**: The /plan command STOPS at step 7. Phases 2-4 are executed by other commands:

- Phase 2: /tasks command creates tasks.md
- Phase 3-4: Implementation execution (manual or via tools)

## Summary

Create a fun online MMORPG with controller support, voice chat, procedurally generated worlds, flexible magic and fighting systems, and cooperative gameplay against monsters/humanoids, disallowing pvp except in designated areas like Colloseums. Use Godot Engine for the client-side game development and Spacetimedb for the real-time multiplayer backend database.

## Technical Context

**Language/Version**: GDScript (Godot), Rust (Spacetimedb)  
**Primary Dependencies**: Godot Engine, Spacetimedb  
**Storage**: Spacetimedb (real-time database)  
**Testing**: Godot's GUT testing framework, Spacetimedb unit tests  
**Target Platform**: Desktop (Windows, macOS, Linux), Web (HTML5), Mobile (Android, iOS)  
**Project Type**: Game (client-server architecture)  
**Performance Goals**: 60 FPS, <100ms latency for multiplayer actions  
**Constraints**: Real-time multiplayer, procedural world generation, voice chat, controller support  
**Scale/Scope**: MMORPG with cooperative gameplay, up to 1000+ concurrent players

## Constitution Check

_GATE: Must pass before Phase 0 research. Re-check after Phase 1 design._

**Simplicity**:

- Projects: 2 (Godot client, Spacetimedb server)
- Using framework directly? Yes, Godot and Spacetimedb are used directly
- Single data model? Yes, unified in Spacetimedb
- Avoiding patterns? Yes, no unnecessary wrappers

**Architecture**:

- EVERY feature as library? N/A for game development
- Libraries listed: Godot Engine, Spacetimedb
- CLI per library: spacetime CLI for Spacetimedb
- Library docs: Available for both

**Testing (NON-NEGOTIABLE)**:

- RED-GREEN-Refactor cycle enforced? Yes
- Git commits show tests before implementation? Yes
- Order: Contract→Integration→E2E→Unit strictly followed? Yes
- Real dependencies used? Yes
- Integration tests for: new modules, contract changes, shared schemas? Yes
- FORBIDDEN: Implementation before test, skipping RED phase

**Observability**:

- Structured logging included? Yes, in Spacetimedb
- Frontend logs → backend? Unified via Spacetimedb
- Error context sufficient? Yes

**Versioning**:

- Version number assigned? Yes, for both Godot and Spacetimedb
- BUILD increments on every change? Yes
- Breaking changes handled? Yes, with migrations

## Project Structure

### Documentation (this feature)

```
specs/001-the-goal-is/
├── plan.md              # This file (/plan command output)
├── research.md          # Phase 0 output (/plan command)
├── data-model.md        # Phase 1 output (/plan command)
├── quickstart.md        # Phase 1 output (/plan command)
├── contracts/           # Phase 1 output (/plan command)
└── tasks.md             # Phase 2 output (/tasks command - NOT created by /plan)
```

### Source Code (repository root)

```
godot-client/
├── scenes/
├── scripts/
├── assets/
└── tests/

spacetimedb-server/
├── src/
├── Cargo.toml
└── tests/
```

## Project Structure

### Documentation (this feature)

```
specs/[###-feature]/
├── plan.md              # This file (/plan command output)
├── research.md          # Phase 0 output (/plan command)
├── data-model.md        # Phase 1 output (/plan command)
├── quickstart.md        # Phase 1 output (/plan command)
├── contracts/           # Phase 1 output (/plan command)
└── tasks.md             # Phase 2 output (/tasks command - NOT created by /plan)
```

### Source Code (repository root)

```
# Option 1: Single project (DEFAULT)
src/
├── models/
├── services/
├── cli/
└── lib/

tests/
├── contract/
├── integration/
└── unit/

# Option 2: Web application (when "frontend" + "backend" detected)
backend/
├── src/
│   ├── models/
│   ├── services/
│   └── api/
└── tests/

frontend/
├── src/
│   ├── components/
│   ├── pages/
│   └── services/
└── tests/

# Option 3: Mobile + API (when "iOS/Android" detected)
api/
└── [same as backend above]

ios/ or android/
└── [platform-specific structure]
```

**Structure Decision**: [DEFAULT to Option 1 unless Technical Context indicates web/mobile app]

## Phase 0: Outline & Research

1. **Extract unknowns from Technical Context** above:

   - For each NEEDS CLARIFICATION → research task
   - For each dependency → best practices task
   - For each integration → patterns task

2. **Generate and dispatch research agents**:

   ```
   For each unknown in Technical Context:
     Task: "Research {unknown} for {feature context}"
   For each technology choice:
     Task: "Find best practices for {tech} in {domain}"
   ```

3. **Consolidate findings** in `research.md` using format:
   - Decision: [what was chosen]
   - Rationale: [why chosen]
   - Alternatives considered: [what else evaluated]

**Output**: research.md with all NEEDS CLARIFICATION resolved

## Phase 1: Design & Contracts

_Prerequisites: research.md complete_

1. **Extract entities from feature spec** → `data-model.md`:

   - Entity name, fields, relationships
   - Validation rules from requirements
   - State transitions if applicable

2. **Generate API contracts** from functional requirements:

   - For each user action → endpoint
   - Use standard REST/GraphQL patterns
   - Output OpenAPI/GraphQL schema to `/contracts/`

3. **Generate contract tests** from contracts:

   - One test file per endpoint
   - Assert request/response schemas
   - Tests must fail (no implementation yet)

4. **Extract test scenarios** from user stories:

   - Each story → integration test scenario
   - Quickstart test = story validation steps

5. **Update agent file incrementally** (O(1) operation):
   - Run `/scripts/update-agent-context.sh [claude|gemini|copilot]` for your AI assistant
   - If exists: Add only NEW tech from current plan
   - Preserve manual additions between markers
   - Update recent changes (keep last 3)
   - Keep under 150 lines for token efficiency
   - Output to repository root

**Output**: data-model.md, /contracts/\*, failing tests, quickstart.md, agent-specific file

## Phase 2: Task Planning Approach

_This section describes what the /tasks command will do - DO NOT execute during /plan_

**Task Generation Strategy**:

- Load `/templates/tasks-template.md` as base
- Generate tasks from Phase 1 design docs (contracts, data model, quickstart)
- Each Spacetimedb reducer → contract test task [P]
- Each entity (Player, Monster, etc.) → table creation task [P]
- Each user story → integration test task
- Godot scene/script → implementation task
- Voice chat integration → specialized task
- Controller support → input handling task

**Ordering Strategy**:

- TDD order: Tests before implementation
- Dependency order: Spacetimedb tables → Reducers → Godot client → Integration
- Mark [P] for parallel execution (independent tables/scenes)
- Sequential for interconnected systems (combat, networking)

**Estimated Output**: 30-40 numbered, ordered tasks in tasks.md

**Task Categories**:

- Spacetimedb module setup and tables
- Reducer implementation for game logic
- Godot project structure and scenes
- Player movement and controller input
- Combat system (magic/fighting)
- World generation and procedural content
- Voice chat integration
- Cooperative gameplay mechanics
- PvP area management
- Testing and validation

**IMPORTANT**: This phase is executed by the /tasks command, NOT by /plan

## Phase 3+: Future Implementation

_These phases are beyond the scope of the /plan command_

**Phase 3**: Task execution (/tasks command creates tasks.md)  
**Phase 4**: Implementation (execute tasks.md following constitutional principles)  
**Phase 5**: Validation (run tests, execute quickstart.md, performance validation)

## Complexity Tracking

_Fill ONLY if Constitution Check has violations that must be justified_

| Violation                  | Why Needed         | Simpler Alternative Rejected Because |
| -------------------------- | ------------------ | ------------------------------------ |
| [e.g., 4th project]        | [current need]     | [why 3 projects insufficient]        |
| [e.g., Repository pattern] | [specific problem] | [why direct DB access insufficient]  |

## Progress Tracking

_This checklist is updated during execution flow_

**Phase Status**:

- [x] Phase 0: Research complete (/plan command)
- [x] Phase 1: Design complete (/plan command)
- [x] Phase 2: Task planning complete (/plan command - describe approach only)
- [x] Phase 3: Tasks generated (/tasks command)
- [ ] Phase 4: Implementation complete
- [ ] Phase 5: Validation passed

**Gate Status**:

- [x] Initial Constitution Check: PASS
- [x] Post-Design Constitution Check: PASS
- [x] All NEEDS CLARIFICATION resolved
- [x] Complexity deviations documented

---

_Based on Constitution v2.1.1 - See `/memory/constitution.md`_
