# STRIKECORE — Beta 0.2

A small Godot 4 starter for a cross-platform online arena game.

## What's included
- Main menu with Host / Join controls.
- ENet multiplayer connection setup.
- First-person character movement and mouse-look.
- Simple generated test arena.
- Basic network spawning for connected players.
- Keyboard and mouse controls; touch controls are a later milestone.

## Open the project
1. Install Godot 4.x.
2. Clone or download this repository.
3. In Godot Project Manager choose **Import** and select this folder's `project.godot`.
4. Press F6/F5 to run.

## Test multiplayer
- Run one instance and press **Host**.
- Run a second instance and press **Join**, using the host computer's LAN IP.
- Both devices must be on a network that allows local connections.

## Controls
- WASD: move
- Mouse: look
- Esc: release mouse

## Current limitations
This is an early foundation, not a finished game. Internet matchmaking, accounts, server hosting, mobile touch controls, anti-cheat, and production-grade replication are not implemented. The project uses Godot's Compatibility renderer as a starting point for PC + Android; visual quality can be upgraded after performance testing on target devices.
