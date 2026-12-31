# Scripts

- `main.gd`: builds the test arena and menu, manages ENet sessions and player spawning.
- `player.gd`: local first-person movement and camera.
- `input_setup.gd`: keyboard input actions.

The prototype is intentionally small. The next engineering step is authoritative transform replication (MultiplayerSynchronizer or custom snapshot interpolation), followed by Android touch controls and dedicated server testing.
