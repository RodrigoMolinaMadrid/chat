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

Two GenServer-based services manage all state:

- **`Chat.Lobby.Server`** — singleton named process. Maintains the global list of rooms and a set of subscriber PIDs. Broadcasts `:new_room` messages when rooms are created. Started in `Chat.Application`.
- **`Chat.Rooms.Server`** — one process per room, registered globally by room name. Maintains subscriber `{username, pid}` pairs and message history. Broadcasts `:message` and `:users` messages.

`Chat.Lobby` and `Chat.Rooms` are thin context modules (facades) providing the public API over these GenServers.

Process liveness is tracked via `Process.monitor/1` — dead subscribers are cleaned up in `handle_info({:DOWN, ...})`.

### Web Layer (`lib/chat_web/`)

- **Auth**: Session-based (no database). `ChatWeb.Plugs.Auth` checks for `:user` in session; `AuthController` handles login/logout.
- **Router**: Protected routes live under the `:auth` pipeline. Two LiveViews: `Live.Lobby` (room list + create) and `Live.Room` (individual room — currently a skeleton).
- **LiveViews** subscribe to GenServer broadcasts via `send/2` and receive them in `handle_info/2`.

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
