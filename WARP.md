# WARP.md

This file provides guidance to WARP (warp.dev) when working with code in this repository.

## Project Overview

OpenMicOps is an open-source web application for managing open mic nights. It helps hosts manage performer lineups, run timers, send notifications, and display "Now Performing" screens.

## Tech Stack (Planned)

- **Next.js** (App Router) — frontend, host console, display mode
- **Supabase** — auth, database, realtime syncing
- **PostgreSQL** — relational data model
- **TailwindCSS** — styling

## Development Commands

```bash
npm install       # Install dependencies
npm run dev       # Start development server
```

## Environment Setup

Requires a Supabase instance (local or hosted). Copy `.env.example` to `.env.local` and configure credentials.

## Data Model

Core entities: `users`, `venues`, `events`, `performers`, `signups`, `notifications`, `roles`

Supports multi-venue, multi-host operations with real-time lineup updates.

## Key Features to Implement

1. **Host Console** — Mobile-friendly control panel with drag-and-drop lineup management
2. **Timer** — Stage timer with presets and color warnings
3. **Notifications** — SMS (Twilio) and Telegram for "on deck" / "up next" alerts
4. **Display Mode** — Projector-friendly screen showing current performer and timer
