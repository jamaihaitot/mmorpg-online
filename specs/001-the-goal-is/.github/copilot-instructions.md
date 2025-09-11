# GitHub Copilot Instructions for MMORPG Online Game

**Project**: MMORPG Online Game  
**Tech Stack**: Godot Engine (GDScript), Spacetimedb (Rust)  
**Last Updated**: September 9, 2025

## Project Overview

This is an online multiplayer RPG game featuring:

- Controller support for all platforms
- Voice chat for group communication
- Procedurally generated worlds
- Flexible magic and fighting systems
- Cooperative gameplay against monsters/humanoids
- PvP restricted to designated areas (coliseums)

## Architecture

- **Client**: Godot Engine with GDScript
- **Server**: Spacetimedb for real-time database and game logic
- **Networking**: Spacetimedb's automatic state mirroring
- **Storage**: Spacetimedb tables for all game state

## Key Components

- Player movement and combat systems
- World generation and management
- Group/cooperative mechanics
- Voice chat integration
- Controller input handling
- PvP area management

## Development Guidelines

- Use GDScript for client-side game logic
- Use Rust for Spacetimedb modules and reducers
- Implement combat calculations server-side for security
- Validate all client inputs on server
- Maintain 60 FPS target performance
- Keep latency under 100ms for actions

## Common Patterns

- Reducers for server-side game logic
- Signals for Godot event handling
- State mirroring for real-time updates
- Scheduled reducers for world generation
- Group-based permissions for voice chat

## Testing Approach

- Unit tests for individual functions
- Integration tests for reducer logic
- End-to-end tests via quickstart scenarios
- Performance tests for 60 FPS target
- Multiplayer stress testing

## Recent Changes

- Initial implementation planning completed
- Research phase finished with Godot + Spacetimedb selection
- Data model and contracts defined
- Quickstart scenarios documented

## TODO

- Implement basic player movement
- Set up Spacetimedb connection
- Create world generation system
- Add combat mechanics
- Integrate voice chat
- Add controller support</content>
  <parameter name="filePath">c:\Users\jamai\Documents\vscode\spec-it\mmorpg-online\.github\copilot-instructions.md
