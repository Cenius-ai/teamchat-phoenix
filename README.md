# TeamChat — Elixir/Phoenix chat application reference implementation

This repository contains the complete source for **TeamChat**, an open-source chat application built with Elixir/Phoenix. Build a real-time team chat app with channels, instant messaging, and per-channel member lists using Phoenix LiveView. Everything TeamChat needs to run is here — code, seed data, install scripts. Apache-2.0-licensed — use TeamChat commercially, self-host it, or [remix TeamChat on cenius.ai](https://cenius.ai/marketplace/p/teamchat?ref=gh&utm_campaign=teamchat-phoenix) to make it yours.


[![License: Apache 2.0](https://img.shields.io/badge/License-Apache%202.0-blue.svg)](LICENSE) ![Stack](https://img.shields.io/badge/Stack-Elixir%2FPhoenix-3b82f6) [![Built with cenius.ai](https://img.shields.io/badge/Built%20with-cenius.ai-8b5cf6)](https://cenius.ai)

[![Open in cenius.ai](https://img.shields.io/badge/▶%20Open%20%26%20edit%20in-cenius.ai-8b5cf6?style=for-the-badge)](https://cenius.ai/marketplace/p/teamchat?ref=gh&utm_campaign=teamchat-phoenix)

> **▶ [Open & edit in cenius.ai](https://cenius.ai/marketplace/p/teamchat?ref=gh&utm_campaign=teamchat-phoenix)** — one click to an editable workspace: describe changes in plain English, get an instant preview, one-click deploy and host. Modifications made on the platform come with full rebrand & relicense rights.

_Local clone? See [Quick start](#quick-start) below. cenius.ai is the zero-setup path._

## Demo

![TeamChat — chat application](.github/media/poster.png)

![TeamChat demo — chat application built with Elixir/Phoenix](.github/media/hero_flagship.gif)

📽 **[Demo video on cenius.ai](https://cenius.ai/marketplace/p/teamchat?ref=gh&utm_campaign=teamchat-phoenix)** — the complete run-through · [MP4](.github/media/demo.mp4)

## Screenshots

<img src=".github/media/shot-1.png" width="32%" alt="TeamChat chat application screenshot 1"/> <img src=".github/media/shot-2.png" width="32%" alt="TeamChat chat application screenshot 2"/> <img src=".github/media/shot-3.png" width="32%" alt="TeamChat chat application screenshot 3"/>

## Quick start

```bash
./install.sh   # installs dependencies + seeds demo data
```

See [`INSTALL.md`](INSTALL.md) for full setup and usage instructions.

## Usage guide

### Overview

`team_chat` provides a REST API and real-time WebSocket channels for a team chat application:

- **Users & Authentication**: Register and log in (JWT tokens).
- **Channels**: Create and list chat channels.
- **Memberships**: Join/leave channels, view member lists.
- **Messages**: Send and receive messages in channels.

All REST endpoints are defined in `lib/team_chat_web/router.ex`. 
Real-time communication uses Phoenix Channels — see `lib/team_chat_web/channels/` for channel implementations.

### REST API

- **Base URL**: `http://localhost:4000` (when running with `mix phx.server`)
- **Authentication**: Endpoints that require a user send a JWT token in the `Authorization` header (Bearer scheme).
- **Example** (exact routes must be checked in `router.ex`):
```bash
## Health check or root page
curl http://localhost:4000/
```

Refer to the controller modules under `lib/team_chat_web/controllers/` for request/response formats:
- `AuthController` — handles login and registration
- `ChannelController` — CRUD for channels
- `MembershipController` — manage channel memberships
- `MessageController` — send and list messages

### WebSocket Channels

The application exposes the following Phoenix Channels (see `lib/team_chat_web/channels/user_socket.ex`):
- **AuthChannel** — authentication over WebSocket
- **RoomChannel** — join a chat room, send/receive messages, track presence

A typical client connects to `ws://localhost:4000/socket/websocket` and joins the `room:channel_id` topic after authenticating.

_Full guide: [`USAGE.md`](USAGE.md)_

## Features

- User Authentication
- Channel Management
- Real-time Messaging
- Member List

## Architecture

The repository contains 48 files of Elixir/Phoenix source, organised under `config/`, `lib/`, `priv/`, `test/`. Kick off `./install.sh` to pull packages and seed the database, then the app is up. Step-by-step setup guide: [`INSTALL.md`](INSTALL.md).

## FAQ

### Can I deploy TeamChat on my own infrastructure?

It runs entirely on your own machine. Clone, run `./install.sh`, and follow [`INSTALL.md`](INSTALL.md) — the whole stack is in this repo, no external dependencies required.

### Which technology stack does TeamChat use?

The app is built with Elixir/Phoenix. What you see in this repo is the full production source, demo data included. Highlights include channel Management.

### What license does TeamChat use?

Yes — Apache-2.0-licensed, so commercial use, modification, and distribution are all permitted. Read the full terms in [LICENSE](LICENSE).

### Is it possible to white-label TeamChat for a client?

Yes. You can edit the source directly under the MIT license, or [remix it on cenius.ai](https://cenius.ai/marketplace/p/teamchat?ref=gh&utm_campaign=teamchat-phoenix) — the platform route grants full rebrand and relicense rights over your derivative.

### Can non-developers customise TeamChat?

Open it on [cenius.ai](https://cenius.ai/marketplace/p/teamchat?ref=gh&utm_campaign=teamchat-phoenix) and describe the changes you want in plain English — the platform modifies the app and gives you a new, downloadable build.

## License & rebranding

Released under the [Apache License 2.0](LICENSE) (© 2026 Cenius AI) — free for personal and commercial use. The Cenius name/logo are trademarks (see NOTICE).

**Need a customized version?** [Remix this app on cenius.ai](https://cenius.ai/marketplace/p/teamchat?ref=gh&utm_campaign=teamchat-phoenix) — modifications made on the platform come with **full rebrand & relicense rights** over your derivative.

## Built with cenius.ai

This entire application — code, design, seeded demo data — was generated on **[cenius.ai](https://cenius.ai)** from a plain-English description.

- 🚀 [Build your own app on cenius.ai](https://cenius.ai)
- 🎛️ [Remix TeamChat on the marketplace](https://cenius.ai/marketplace/p/teamchat?ref=gh&utm_campaign=teamchat-phoenix) — open it in a workspace, prompt for changes, and ship your own version.

More open-source apps: [the Cenius-ai catalog](https://github.com/Cenius-ai) · [showcase index](https://github.com/Cenius-ai/showcase)
