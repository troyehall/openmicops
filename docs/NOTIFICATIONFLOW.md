### Notification flow (host → performer)

```mermaid
sequenceDiagram
    participant H as Host
    participant WA as Web App (Next.js)
    participant DB as Supabase DB
    participant EF as Edge Function
    participant SMS as SMS Provider
    participant TG as Telegram Bot
    participant P as Performer

    H->>WA: Mark performer as "On Deck" or "Up Next"
    WA->>DB: Update signup status (on_deck / up_next)

    Note over DB: Row-level change event<br/>triggers notification check

    DB-->>EF: Realtime event / function trigger

    EF->>DB: Fetch signup + performer + venue settings
    EF->>EF: Decide channel(s): SMS, Telegram, Email

    alt Venue uses SMS
        EF->>SMS: Send SMS "You're on deck / up next..."
        SMS-->>P: Deliver text message
    end

    alt Venue uses Telegram
        EF->>TG: Send Telegram message to performer
        TG-->>P: Deliver Telegram notification
    end
```

### How this maps to your system

* **Trigger:** Host changes a performer’s status in the Host Console.
* **State change:** Next.js writes that to **Supabase Postgres** (`signups.status`).
* **Event:** A DB or Realtime trigger invokes an **Edge Function**.
* **Logic:** Edge Function:

  * Looks up performer contact + venue notification settings.
  * Chooses SMS or Telegram (or both).
  * Sends the appropriate message.
* **Delivery:** Provider (Twilio/Telegram) delivers to the performer.
