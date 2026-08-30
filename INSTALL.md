# Installation

## 1. Prerequisites

- **Elixir** `~> 1.17`
- **Erlang/OTP** (included with Elixir installation)
- Verify with:
  ```bash
  elixir --version
  ```
- No external database server is required — the application uses SQLite embedded via `ecto_sqlite3`.

## 2. Obtaining the Code

Download or clone the project repository to your local machine.

## 3. Installing Dependencies

Run the following command to fetch Elixir dependencies:
```bash
mix deps.get
```

## 4. Database Setup

Set up the database (create, migrate, and seed):
```bash
mix ecto.setup
```
This command runs:
- `mix ecto.create` — creates the SQLite database file
- `mix ecto.migrate` — runs all migrations from `priv/repo/migrations/`
- `run priv/repo/seeds.exs` — seeds initial data if provided

## 5. Environment Variables

No environment variables are configured by default. The file `.env.example` exists but is empty. If environment‑specific settings are needed, edit `config/runtime.exs` accordingly.

## 6. Development Server

Start the Phoenix development server:
```bash
mix phx.server
```
The server runs at [http://localhost:4000](http://localhost:4000) by default.

## 7. Running Tests

Run the test suite (automatically sets up the test database):
```bash
mix test
```

## 8. Production Build

To build a production release:
```bash
MIX_ENV=prod mix release
```
Follow the output for deployment instructions.

## Troubleshooting

- **Mixed dependency versions**: Run `mix deps.clean --all` followed by `mix deps.get` to reset dependencies.
- **Database issues**: Use `mix ecto.reset` to drop and recreate the database (this will delete all data).
- **Elixir version mismatch**: Ensure your installed Elixir satisfies `~> 1.17` by running `elixir --version`.