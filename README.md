# 🎤 OpenMicOps (working title)

**The open-source platform for running open mics smoothly, fairly, and stress-free.**
Multi-venue. Host-first. Mobile-ready. Real-time. Built for musicians, comedians, poets, storytellers, and the people who host them.

---

## ✨ What is OpenMicOps?

OpenMicOps is a free, open-source web application designed to help **hosts and venues run open mic nights more effectively**. It replaces messy paper lists, endless text messages, and chaotic lineup changes with a clean, simple, real-time tool.

The project focuses first on **making hosts’ lives easier**:

* Manage the performer lineup
* Keep a clear “on stage / up next / on deck” flow
* Run a built-in timer for each set
* Notify performers when their turn is coming up
* Display a projector-friendly “Now Performing” screen
* Support multiple venues, hosts, and recurring events

Self-host it, deploy it to the cloud, or run it locally — it’s yours.

---

## 🚀 Features (MVP)

### 🧑‍🎤 Host Console

A fast, mobile-friendly control panel for running the night:

* Add performers manually or via QR sign-ups
* Drag-and-drop reorder
* Mark performers as: **waiting**, **on deck**, **up next**, **on stage**, **done**, **no show**
* Quick actions: move to top, bump down, swap with current

### ⏱️ Built-in Timer

A clean, legible stage timer:

* Auto-start when a performer goes “on stage” (optional)
* Presets (3 / 5 / 7+ minutes)
* Color transitions for warnings and overtime
* Visible to hosts and optionally to the audience

### 📣 Performer Notifications

Keep performers nearby without yelling into the room:

* “You’re on deck”
* “You’re up next”
  Supports:
* SMS (Twilio or compatible provider)
* Telegram bot (free alternative)

### 🎬 Display Mode

A projector-friendly screen that shows:

* Now performing
* Up next
* Timer
* Venue logo (optional)

### 🏠 Multi-Venue Support

Each venue gets:

* Its own events
* Its own hosts
* Its own notification preferences
* Its own branding on the display screen

Great for collectives, comedy clubs, bars, maker spaces, and community centers.

---

## 🛠️ Tech Stack

* **Next.js** (App Router) — frontend + host console + display mode
* **Supabase** — auth, database, realtime syncing
* **PostgreSQL** — relational data model
* **Supabase Realtime** — instant updates across host & display
* **Supabase Edge Functions / Node worker** — sends scheduled notifications
* **TailwindCSS** — clean, minimal UI

This stack keeps the project:

* simple to deploy
* easy to fork
* fully open source
* friendly to contributors

---

## 📦 Deployment

OpenMicOps is designed to be easy to run in many environments:

### **One-click Recommended**

* Supabase (DB + auth + realtime + storage)
* Vercel or Netlify (Next.js hosting)

### **Self-host**

* Docker Compose (app + Postgres + pgweb)
* Optional NGINX for TLS termination

### **Local Development**

```bash
git clone https://github.com/yourname/openmicops
cd openmicops
npm install
npm run dev
```

You’ll need a local or hosted Supabase instance; an `.env.example` file is included.

---

## 🗃️ High-Level Data Model

```text
users
venues
events
performers
signups
notifications
roles (venue-level)
```

This model supports:

* multi-host, multi-venue operations
* real-time lineup changes
* scheduled performer notifications
* future integrations (ticketing, analytics, etc.)

---

## 🗺️ Roadmap

### **Milestone 1 — Host MVP**

* Host console
* Drag-and-drop lineup
* Timer
* Display mode
* Local-only instance
* Basic multi-venue support

### **Milestone 2 — Notifications**

* SMS + Telegram support
* “On deck” and “Up next” rules
* Venue-level notification settings

### **Milestone 3 — Performer Signups**

* QR code signups
* Optional online sign-up form
* Pre-show check-in
* Export to CSV

### **Milestone 4 — Advanced Features**

* Recurring events
* Analytics (avg set length, no-show rate, etc.)
* Custom themes / branding
* API + Webhooks
* Moderation tools

---

## 🤝 Contributing

We welcome contributions from musicians, comedians, developers, designers, and anyone who loves live performance.

Ways to contribute:

* Report bugs
* Suggest features
* Improve documentation
* Submit pull requests
* Build integrations (OBS, Discord, venue calendars, etc.)

See `CONTRIBUTING.md` for setup instructions and coding conventions.

---

## 📜 License

**MIT License** — do whatever you want, just don’t blame us if you blow the speakers.

---

## ❤️ Why this project exists

Open mics are where artists grow.
They’re where communities form.
They’re where nervous first-timers become confident performers.

The goal of OpenMicOps is simple:

> **Help hosts create smoother, fairer, more professional open mics — without needing expensive or proprietary tools.**

If you’re running an open mic, we hope this makes your night easier.
