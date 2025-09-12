# MMORPG Online Game

A multiplayer RPG game built with Godot 4.4.1 and SpacetimeDB backend.

## Project Structure

```
├── godot-client/           # Godot 4.4.1 client
│   ├── scenes/            # Game scenes
│   ├── scripts/           # GDScript files
│   └── tests/             # Test files
├── spacetimedb-server/    # SpacetimeDB Rust server
│   └── src/               # Rust source code
└── specs/                 # Project specifications
```

## Current Status

**Phase 3.4 - Integration** ✅ Complete

- Client-server sync path implemented
- WebSocket connection with configurable URL
- Subscription parsing for real-time updates
- Movement reconciliation with server authority
- Debug seeding for offline testing
- Basic integration tests

## Quick Start

### Client (Godot)

1. Navigate to the client directory:

   ```bash
   cd godot-client
   ```

2. Run headless (for testing):

   ```bash
   godot --headless --path . --quit-after 10
   ```

3. Run with debug seed (offline testing):

   ```bash
   # Windows PowerShell
   $env:SPACETIMEDB_URL='ws://localhost:3000'
   $env:SPACETIMEDB_DEBUG_SEED='1'
   godot --headless --path . --quit-after 12

   # Linux/Mac
   SPACETIMEDB_URL='ws://localhost:3000' SPACETIMEDB_DEBUG_SEED='1' godot --headless --path . --quit-after 12
   ```

4. Run the Godot editor:
   ```bash
   godot
   ```

### Server (SpacetimeDB)

1. Navigate to the server directory:

   ```bash
   cd spacetimedb-server
   ```

2. Build the server:

   ```bash
   cargo build
   ```

3. Run tests (note: currently requires SpacetimeDB runtime):
   ```bash
   cargo test
   ```

## Deployment

### SpacetimeDB Module Deployment

1. **Install SpacetimeDB CLI** (if not already installed):

   ```bash
   cargo install spacetimedb-cli
   ```

2. **Build the module**:

   ```bash
   cd spacetimedb-server
   spacetimedb-cli build
   ```

   This creates a WASM module ready for deployment.

3. **Deploy to SpacetimeDB Cloud** (recommended):

   ```bash
   # Login to SpacetimeDB (first time only)
   spacetimedb-cli login

   # Publish the module
   spacetimedb-cli publish mmorpg-online
   ```

   This will provide you with a database URL like `wss://mmorpg-online.spacetimedb.com`

4. **Deploy to Local SpacetimeDB** (for development):

   ```bash
   # Start local SpacetimeDB instance
   spacetimedb-cli start

   # Publish to local instance
   spacetimedb-cli publish --server local mmorpg-online
   ```

### Client Configuration for Live Server

1. **Update environment variables**:

   ```bash
   # Windows PowerShell
   $env:SPACETIMEDB_URL='wss://mmorpg-online.spacetimedb.com'
   $env:SPACETIMEDB_DB='mmorpg-online'
   # Remove debug seed for live connection
   $env:SPACETIMEDB_DEBUG_SEED=''

   # Linux/macOS
   export SPACETIMEDB_URL='wss://mmorpg-online.spacetimedb.com'
   export SPACETIMEDB_DB='mmorpg-online'
   unset SPACETIMEDB_DEBUG_SEED
   ```

2. **Run the client**:
   ```bash
   godot --path ./godot-client
   ```

### Validation

1. **Check server deployment**:

   ```bash
   cd spacetimedb-server
   spacetimedb-cli logs mmorpg-online
   ```

2. **Test client connection**:
   ```bash
   # Run headless validation against live server
   SPACETIMEDB_URL='wss://your-database.spacetimedb.com' godot --headless --path ./godot-client --quit-after 10
   ```

## Configuration

### Environment Variables

- `SPACETIMEDB_URL`: WebSocket URL for SpacetimeDB server (default: `ws://localhost:3000`)
- `SPACETIMEDB_DB`: Database name (default: `mmorpg_server`)
- `SPACETIMEDB_DEBUG_SEED`: Set to `1` to enable offline player data seeding for testing

### Key Features

- **Real-time multiplayer**: WebSocket-based communication with SpacetimeDB
- **Controller support**: Full gamepad input mapping
- **Voice chat**: Integrated voice communication system
- **PvP coliseum**: Dedicated PvP combat areas
- **Cooperative combat**: Group-based monster fighting
- **Dynamic world generation**: Procedural world creation

## Development

### Running Tests

```bash
cd godot-client
# Run all tests
godot --headless --script res://scripts/test_runner.gd --quit-after 30

# With debug seeding enabled
SPACETIMEDB_DEBUG_SEED=1 godot --headless --script res://scripts/test_runner.gd --quit-after 30
```

### Project Validation

```bash
cd godot-client
# Check for parse errors
godot --headless --check-only project.godot --quit-after 60
```

## Architecture

### Client (Godot)

- **SpacetimedbClient**: WebSocket connection and message handling
- **StateSyncManager**: Local state caching and signal emission
- **PlayerMovement**: Input handling with server reconciliation
- **Main**: Coordination and logging

### Server (SpacetimeDB/Rust)

- **Tables**: Player, Monster, Humanoid, World, Coliseum, Item, Group
- **Reducers**: Movement, combat, group management, world generation

### Communication Protocol

- WebSocket JSON messages
- Subscription-based real-time updates
- Reducer calls for server actions
- Client-side prediction with server reconciliation

## Next Steps

1. Connect to live SpacetimeDB backend
2. Implement full combat system
3. Add voice chat integration
4. Expand world generation features
5. Performance optimization

## Contributing

1. Follow the existing code structure
2. Run tests before committing
3. Use headless validation for CI/CD
4. Update documentation for new features
