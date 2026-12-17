# Mafia Online C# server

This folder contains the .NET 8 server-side game domain foundation.

- Room capacity is limited to 20 players.
- Room membership and game phases are controlled by server code.
- Role assignment uses server-side cryptographic randomness.
- Roles are stored separately from public player data.
- Votes are accepted and resolved on the server, not trusted from the Unity client.

This is a domain foundation, not a production-ready deployed service. Before public launch it still needs authenticated API/SignalR transport, database persistence, authorization checks on every endpoint, rate limiting, audit logs, integration tests, and deployment configuration. Do not expose private role lookup without verifying the requesting player's identity.