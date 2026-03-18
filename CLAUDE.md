# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Commands

```bash
# Install deps and build assets
mix setup

# Start development server (http://localhost:4000)
mix phx.server

# Run all tests
mix test

# Run a specific test file
mix test test/chat_web/controllers/page_controller_test.exs

# Run previously failed tests
mix test --failed

# Format, compile, and test (run before finishing changes)
mix precommit
```

## Architecture

This is a **Phoenix 1.8 + LiveView** chat application with no database — state lives entirely in GenServer processes.

### Business Logic Layer (`lib/chat/`)

Three context modules back the application:

- **`Chat.Lobby`** — uses two `Registry` processes (`Chat.RoomRegistry` for room discovery, `Chat.PubSubRegistry` for lobby subscriptions). `join/0` registers the caller; `create_room/1` starts a `Rooms.Server` and broadcasts `{:new_room, name}` to all registered PIDs.
- **`Chat.Rooms`** — facade over `Chat.Rooms.Server`. One `Rooms.Server` GenServer per room, started under `Chat.RoomSupervisor` (a `DynamicSupervisor`). Maintains subscriber `{username, pid}` pairs and message history. Broadcasts `{:message, msg}` and `{:users, list}`.
- **`Chat.PrivateChat`** — reuses `Rooms.Server` for 1:1 chats. The server name is derived deterministically from sorted usernames joined with `":"` (e.g. `"alice:bob"`). `join!/2` enforces that only the two participants can subscribe.

Process liveness is tracked via `Process.monitor/1` — dead subscribers are cleaned up in `handle_info({:DOWN, ...})`.

### Web Layer (`lib/chat_web/`)

- **Auth**: Session-based (no database). `ChatWeb.Plugs.Auth` checks for `:user` in session; `AuthController` handles login/logout.
- **Router**: Protected routes live under the `:auth` pipeline. Three LiveViews: `Live.Lobby` (room list + create), `Live.Room` (`/rooms/:room_name`), and `Live.PrivateChat` (`/chat/:user_with`).
- **LiveViews** subscribe to context broadcasts via `send/2` and receive them in `handle_info/2`.
- **`ChatWeb.ChatComponents`** (`lib/chat_web/components/chat_components.ex`) — reusable UI components: `<.message_list>`, `<.message_input>`, `<.users_sidebar>`. Import these for any chat-like view.

### Key Patterns

- All LiveView templates must begin with `<Layouts.app flash={@flash} ...>` (already aliased in `chat_web.ex`).
- Use `stream/3` for all collections in LiveView (messages, user lists) to avoid memory issues — never assign plain lists for growing collections.
- Forms must use `to_form/2` assigned in the LiveView and `<.form for={@form}>` / `<.input field={@form[:field]}>` in templates.

## Phoenix v1.8 / Elixir Rules (from AGENTS.md)

- Use `<.icon name="hero-x-mark">` for icons — never `Heroicons` modules directly.
- Use `:req` (`Req`) for HTTP requests — never `:httpoison`, `:tesla`, or `:httpc`.
- Never use `<.flash_group>` outside `layouts.ex`.
- Use `{...}` for attribute interpolation, `<%= ... %>` for block constructs in tag bodies.
- Use `<.link navigate={href}>` and `push_navigate/2` — never `live_redirect`.
- Never nest multiple modules in the same file.
- Never use `String.to_atom/1` on user input.
- Elixir has no `else if` — use `cond` or `case` for multiple branches.
- Block expression results must be bound: `socket = if connected?(socket) do ... end`.
- Use `Enum.at/2` for index-based list access — not `list[i]`.
- LiveView streams are not enumerable; to filter, refetch data and `stream(..., reset: true)`.
