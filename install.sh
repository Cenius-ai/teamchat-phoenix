#!/usr/bin/env bash
set -eu
cd "$(dirname "$0")"

echo "=== TeamChat Install ==="

# Ensure Hex and Rebar are available (non-interactive)
mix local.hex --force
mix local.rebar --force

# Install dependencies
echo "→ Installing dependencies..."
mix deps.get

# Compile
echo "→ Compiling..."
mix compile

# Setup database
echo "→ Setting up database..."
mix ecto.create 2>/dev/null || true
mix ecto.migrate

# Seed demo data
echo "→ Seeding demo data..."
mix run priv/repo/seeds.exs

echo ""
echo "=== Setup complete ==="
echo "Start the server: mix phx.server"
echo "Demo login: cenius@cenius.ai / cenius"
