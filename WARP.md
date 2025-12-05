# WARP.md

This file provides guidance to WARP (warp.dev) when working with code in this repository.

## Project Overview

OpenMicOps is an open-source web application for managing open mic nights. It helps hosts manage performer lineups, run timers, send notifications, and display "Now Performing" screens.

## Tech Stack

- **Next.js 16** (App Router) — frontend, host console, display mode
- **Supabase** — auth, database, realtime syncing
- **PostgreSQL** — relational data model
- **TailwindCSS** — styling
- **TypeScript** — type safety

## Development Commands

```bash
npm install       # Install dependencies
npm run dev       # Start development server (http://localhost:3000)
npm run build     # Production build
npm run lint      # Run ESLint
```

## Supabase Commands

```bash
supabase start    # Start local Supabase (requires Docker)
supabase db push  # Push migrations to remote
supabase db reset # Reset local DB and reapply migrations
```

## Environment Setup

Copy `.env.example` to `.env.local` and configure:
- `NEXT_PUBLIC_SUPABASE_URL` — Supabase project URL
- `NEXT_PUBLIC_SUPABASE_PUBLISHABLE_KEY` — Client-safe publishable key
- `SUPABASE_SECRET_KEY` — Server-only secret key (optional)

## Project Structure

```
src/
├── app/                  # Next.js App Router pages
├── lib/
│   └── supabase/
│       ├── client.ts     # Browser client
│       └── server.ts     # Server client
├── middleware.ts         # Auth session refresh
supabase/
└── migrations/           # Database migrations
```

## Data Model

Core tables: `users`, `venues`, `venue_members`, `events`, `performers`, `signups`, `event_state`

- `venue_members` maps users to venues with roles (`owner`, `host`)
- `signups` tracks lineup with status (`waiting`, `on_deck`, `up_next`, `on_stage`, `done`, `no_show`)
- `event_state` holds live timer state for realtime sync

## Key Features (Milestone 1 — Host MVP)

1. **Host Console** — Mobile-friendly control panel with drag-and-drop lineup management
2. **Timer** — Stage timer with presets and color warnings
3. **Display Mode** — Projector-friendly screen showing current performer and timer
4. **Multi-Venue Support** — Each venue has its own events and hosts
