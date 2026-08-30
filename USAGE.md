# Usage

## Overview

`team_chat` provides a REST API and real-time WebSocket channels for a team chat application:

- **Users & Authentication**: Register and log in (JWT tokens).
- **Channels**: Create and list chat channels.
- **Memberships**: Join/leave channels, view member lists.
- **Messages**: Send and receive messages in channels.

All REST endpoints are defined in `lib/team_chat_web/router.ex`. 
Real-time communication uses Phoenix Channels — see `lib/team_chat_web/channels/` for channel implementations.

## REST API

- **Base URL**: `http://localhost:4000` (when running with `mix phx.server`)
- **Authentication**: Endpoints that require a user send a JWT token in the `Authorization` header (Bearer scheme).
- **Example** (exact routes must be checked in `router.ex`):
```bash
# Health check or root page
curl http://localhost:4000/
```

Refer to the controller modules under `lib/team_chat_web/controllers/` for request/response formats:
- `AuthController` — handles login and registration
- `ChannelController` — CRUD for channels
- `MembershipController` — manage channel memberships
- `MessageController` — send and list messages

## WebSocket Channels

The application exposes the following Phoenix Channels (see `lib/team_chat_web/channels/user_socket.ex`):
- **AuthChannel** — authentication over WebSocket
- **RoomChannel** — join a chat room, send/receive messages, track presence

A typical client connects to `ws://localhost:4000/socket/websocket` and joins the `room:channel_id` topic after authenticating.

For presence tracking (online members), the `TeamChatWeb.Presence` module handles join/leave events.

## Example Flow

1. Register a new user via the auth endpoint.
2. Log in to obtain a JWT token.
3. Create or join a channel.
4. Send messages via REST or WebSocket.
5. Receive real-time messages through the WebSocket channel.

For complete API documentation, consult the router file and controller modules directly.