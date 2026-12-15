# Game domain

The Dart engine currently contains local rules for room creation, joining, ready status, role assignment, phase transitions, voting and winner detection.

This is a client-side rules foundation for development and tests only. A real multiplayer release must move authoritative actions, hidden-role assignment, vote validation, timers and winner calculation to a trusted server. Clients must never be allowed to decide or overwrite authoritative match state.
