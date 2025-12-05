## High-level architecture

Key ideas:

* **Single Next.js app** serves:

  * Host console
  * Performer signup
  * Display screen
  * Simple public pages
* **Supabase** handles:

  * Auth
  * Postgres DB
  * Realtime lineup updates
* **Edge functions / worker** handle:

  * Notification scheduling (SMS / Telegram / email)
* **Notification providers**: pluggable (Twilio, Telegram bot, etc.)

---

## Mermaid diagram (copy/paste into README or docs)

```mermaid
flowchart LR
    subgraph Clients
        H["Host Device<br/>(phone/tablet/laptop)"]
        D["Stage Display<br/>(projector/TV/laptop)"]
        P["Performer Device<br/>(phone)"]
        A["Admin / Venue Owner<br/>(laptop)"]
    end

    subgraph WebApp["Next.js Web App"]
        HC["Host Console UI<br/>(/host/event)"]
        DV["Display View<br/>(/display/event)"]
        PS["Performer Signup UI<br/>(/signup/event)"]
        AD["Admin / Venue Settings UI<br/>(/admin)"]
    end

    subgraph Supabase["Supabase (Cloud or Self-hosted)"]
        DB[("(Postgres DB)")]
        RT["Realtime"]
        AUTH["Auth"]
        EF["Edge Functions<br/>(Notifications API)"]
    end

    subgraph Providers["External Services"]
        SMS["SMS Provider<br/>(e.g. Twilio)"]
        TG["Telegram Bot API"]
        EM["Email Provider<br/>(optional)"]
    end

    H <--> HC
    D <--> DV
    P <--> PS
    A <--> AD

    HC -->|"HTTPS / REST"| WebApp
    DV -->|"HTTPS"| WebApp
    PS -->|"HTTPS"| WebApp
    AD -->|"HTTPS"| WebApp

    WebApp -->|"queries & mutations"| DB
    WebApp -->|"auth flows"| AUTH
    WebApp <-->|"realtime subscriptions"| RT

    HC <-. "subscribe/update" .-> RT
    DV <-. "subscribe/update" .-> RT

    WebApp -->|"invoke"| EF
    EF -->|"writes/reads"| DB

    EF -->|"send SMS"| SMS
    EF -->|"send messages"| TG
    EF -->|"send email"| EM
```

---

## How it all fits together (short version)

* **Host** opens the **Host Console** on a phone/tablet → interacts with Next.js → reads/writes to Supabase Postgres.
* **Display screen** opens the **Display View** → subscribes to Supabase Realtime for lineup & timer state.
* **Performers** optionally use the **Signup UI** via QR code → creates `performers` + `signups` entries in DB.
* **Admins / venue owners** use the **Admin UI** to manage venues, events, host permissions, and notification settings.
* **Supabase Realtime** broadcasts lineup/timer updates to all connected clients.
* **Edge functions / worker** listen for state changes or scheduled times and send notifications through SMS/Telegram/email.
