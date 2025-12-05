-- Milestone 1: Host MVP Schema
-- Supports: Host console, drag-and-drop lineup, timer, display mode, basic multi-venue

-- Users (leverages Supabase Auth)
CREATE TABLE public.users (
    id UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
    display_name TEXT NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Venues
CREATE TABLE public.venues (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name TEXT NOT NULL,
    slug TEXT NOT NULL UNIQUE,
    timezone TEXT NOT NULL,
    created_by UUID NOT NULL REFERENCES public.users(id),
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Venue members (maps users to venues with roles)
CREATE TABLE public.venue_members (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    venue_id UUID NOT NULL REFERENCES public.venues(id) ON DELETE CASCADE,
    user_id UUID NOT NULL REFERENCES public.users(id) ON DELETE CASCADE,
    role TEXT NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    UNIQUE (venue_id, user_id)
);

-- Events (a single open mic night)
CREATE TABLE public.events (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    venue_id UUID NOT NULL REFERENCES public.venues(id) ON DELETE CASCADE,
    name TEXT NOT NULL,
    slug TEXT NOT NULL,
    starts_at TIMESTAMPTZ NOT NULL,
    status TEXT NOT NULL DEFAULT 'draft',
    max_slots INT,
    default_slot_minutes INT NOT NULL DEFAULT 5,
    created_by UUID NOT NULL REFERENCES public.users(id),
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    UNIQUE (venue_id, slug)
);

-- Performers (global, reusable across venues; owned by creator)
CREATE TABLE public.performers (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name TEXT NOT NULL,
    email TEXT,
    phone TEXT,
    preferred_contact TEXT,
    created_by UUID NOT NULL REFERENCES public.users(id),
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Signups (a performer's slot in an event lineup)
CREATE TABLE public.signups (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    event_id UUID NOT NULL REFERENCES public.events(id) ON DELETE CASCADE,
    performer_id UUID NOT NULL REFERENCES public.performers(id),
    position INT NOT NULL,
    status TEXT NOT NULL DEFAULT 'waiting',
    notes TEXT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    UNIQUE (event_id, performer_id)
);

-- Event state (live timer and current performer tracking)
CREATE TABLE public.event_state (
    event_id UUID PRIMARY KEY REFERENCES public.events(id) ON DELETE CASCADE,
    current_signup_id UUID REFERENCES public.signups(id),
    timer_started_at TIMESTAMPTZ,
    timer_duration_seconds INT,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Indexes for common queries
CREATE INDEX events_venue_starts_at_idx ON public.events (venue_id, starts_at);
CREATE INDEX signups_event_position_idx ON public.signups (event_id, position);
CREATE INDEX signups_event_status_idx ON public.signups (event_id, status);
CREATE INDEX venue_members_user_idx ON public.venue_members (user_id);
CREATE INDEX performers_created_by_idx ON public.performers (created_by);

-- CHECK constraints for valid enum-like values
ALTER TABLE public.events
    ADD CONSTRAINT events_status_check
    CHECK (status IN ('draft', 'active', 'completed'));

ALTER TABLE public.signups
    ADD CONSTRAINT signups_status_check
    CHECK (status IN ('waiting', 'on_deck', 'up_next', 'on_stage', 'done', 'no_show'));

ALTER TABLE public.venue_members
    ADD CONSTRAINT venue_members_role_check
    CHECK (role IN ('owner', 'host'));

-- Enforce kebab-case slugs for clean URLs
ALTER TABLE public.venues
    ADD CONSTRAINT venues_slug_format_check
    CHECK (slug ~ '^[a-z0-9]+(-[a-z0-9]+)*$');

ALTER TABLE public.events
    ADD CONSTRAINT events_slug_format_check
    CHECK (slug ~ '^[a-z0-9]+(-[a-z0-9]+)*$');

-- Updated_at trigger function
CREATE OR REPLACE FUNCTION update_updated_at()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Apply updated_at triggers
CREATE TRIGGER users_updated_at BEFORE UPDATE ON public.users
    FOR EACH ROW EXECUTE FUNCTION update_updated_at();

CREATE TRIGGER venues_updated_at BEFORE UPDATE ON public.venues
    FOR EACH ROW EXECUTE FUNCTION update_updated_at();

CREATE TRIGGER events_updated_at BEFORE UPDATE ON public.events
    FOR EACH ROW EXECUTE FUNCTION update_updated_at();

CREATE TRIGGER signups_updated_at BEFORE UPDATE ON public.signups
    FOR EACH ROW EXECUTE FUNCTION update_updated_at();

CREATE TRIGGER event_state_updated_at BEFORE UPDATE ON public.event_state
    FOR EACH ROW EXECUTE FUNCTION update_updated_at();

-- Enable Row Level Security
ALTER TABLE public.users ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.venues ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.venue_members ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.events ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.performers ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.signups ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.event_state ENABLE ROW LEVEL SECURITY;

-- RLS Policies

-- Users can insert/read/update their own profile
CREATE POLICY users_insert_own ON public.users
    FOR INSERT
    WITH CHECK (auth.uid() = id);

CREATE POLICY users_select_own ON public.users
    FOR SELECT
    USING (auth.uid() = id);

CREATE POLICY users_update_own ON public.users
    FOR UPDATE
    USING (auth.uid() = id);

-- Venues are readable by members, writable by owners
CREATE POLICY venues_select ON public.venues
    FOR SELECT
    USING (
        EXISTS (
            SELECT 1
            FROM public.venue_members
            WHERE venue_id = venues.id AND user_id = auth.uid()
        )
    );

CREATE POLICY venues_update ON public.venues
    FOR UPDATE
    USING (
        EXISTS (
            SELECT 1
            FROM public.venue_members
            WHERE venue_id = venues.id AND user_id = auth.uid() AND role = 'owner'
        )
    );

CREATE POLICY venues_insert ON public.venues
    FOR INSERT
    WITH CHECK (auth.uid() = created_by);

-- Venue members readable by venue members, manageable by owners
CREATE POLICY venue_members_select ON public.venue_members
    FOR SELECT
    USING (
        EXISTS (
            SELECT 1
            FROM public.venue_members vm
            WHERE vm.venue_id = venue_members.venue_id
              AND vm.user_id = auth.uid()
        )
    );

CREATE POLICY venue_members_insert ON public.venue_members
    FOR INSERT
    WITH CHECK (
        -- Existing owner adding members
        EXISTS (
            SELECT 1
            FROM public.venue_members
            WHERE venue_id = venue_members.venue_id
              AND user_id = auth.uid()
              AND role = 'owner'
        )
        -- Bootstrap: first owner for a venue
        OR (
            venue_members.user_id = auth.uid()
            AND venue_members.role = 'owner'
            AND NOT EXISTS (
                SELECT 1
                FROM public.venue_members
                WHERE venue_id = venue_members.venue_id
            )
        )
    );

CREATE POLICY venue_members_delete ON public.venue_members
    FOR DELETE
    USING (
        EXISTS (
            SELECT 1
            FROM public.venue_members vm
            WHERE vm.venue_id = venue_members.venue_id
              AND vm.user_id = auth.uid()
              AND vm.role = 'owner'
        )
    );

-- Events readable/writable by venue members
CREATE POLICY events_select ON public.events
    FOR SELECT
    USING (
        EXISTS (
            SELECT 1
            FROM public.venue_members
            WHERE venue_id = events.venue_id AND user_id = auth.uid()
        )
    );

CREATE POLICY events_insert ON public.events
    FOR INSERT
    WITH CHECK (
        EXISTS (
            SELECT 1
            FROM public.venue_members
            WHERE venue_id = events.venue_id AND user_id = auth.uid()
        )
    );

CREATE POLICY events_update ON public.events
    FOR UPDATE
    USING (
        EXISTS (
            SELECT 1
            FROM public.venue_members
            WHERE venue_id = events.venue_id AND user_id = auth.uid()
        )
    );

-- Performers: globally readable by authenticated users,
-- but only creator can insert/update their rows
CREATE POLICY performers_select ON public.performers
    FOR SELECT
    USING (auth.uid() IS NOT NULL);

CREATE POLICY performers_insert ON public.performers
    FOR INSERT
    WITH CHECK (
        auth.uid() IS NOT NULL
        AND created_by = auth.uid()
    );

CREATE POLICY performers_update ON public.performers
    FOR UPDATE
    USING (created_by = auth.uid());

-- Signups readable/writable by event's venue members
CREATE POLICY signups_select ON public.signups
    FOR SELECT
    USING (
        EXISTS (
            SELECT 1
            FROM public.events e
            JOIN public.venue_members vm ON vm.venue_id = e.venue_id
            WHERE e.id = signups.event_id
              AND vm.user_id = auth.uid()
        )
    );

CREATE POLICY signups_insert ON public.signups
    FOR INSERT
    WITH CHECK (
        EXISTS (
            SELECT 1
            FROM public.events e
            JOIN public.venue_members vm ON vm.venue_id = e.venue_id
            WHERE e.id = signups.event_id
              AND vm.user_id = auth.uid()
        )
    );

CREATE POLICY signups_update ON public.signups
    FOR UPDATE
    USING (
        EXISTS (
            SELECT 1
            FROM public.events e
            JOIN public.venue_members vm ON vm.venue_id = e.venue_id
            WHERE e.id = signups.event_id
              AND vm.user_id = auth.uid()
        )
    );

CREATE POLICY signups_delete ON public.signups
    FOR DELETE
    USING (
        EXISTS (
            SELECT 1
            FROM public.events e
            JOIN public.venue_members vm ON vm.venue_id = e.venue_id
            WHERE e.id = signups.event_id
              AND vm.user_id = auth.uid()
        )
    );

-- Event state readable/writable by event's venue members
CREATE POLICY event_state_select ON public.event_state
    FOR SELECT
    USING (
        EXISTS (
            SELECT 1
            FROM public.events e
            JOIN public.venue_members vm ON vm.venue_id = e.venue_id
            WHERE e.id = event_state.event_id
              AND vm.user_id = auth.uid()
        )
    );

CREATE POLICY event_state_insert ON public.event_state
    FOR INSERT
    WITH CHECK (
        EXISTS (
            SELECT 1
            FROM public.events e
            JOIN public.venue_members vm ON vm.venue_id = e.venue_id
            WHERE e.id = event_state.event_id
              AND vm.user_id = auth.uid()
        )
    );

CREATE POLICY event_state_update ON public.event_state
    FOR UPDATE
    USING (
        EXISTS (
            SELECT 1
            FROM public.events e
            JOIN public.venue_members vm ON vm.venue_id = e.venue_id
            WHERE e.id = event_state.event_id
              AND vm.user_id = auth.uid()
        )
    );

-- Enable Realtime for live updates
ALTER PUBLICATION supabase_realtime ADD TABLE public.signups;
ALTER PUBLICATION supabase_realtime ADD TABLE public.events;
ALTER PUBLICATION supabase_realtime ADD TABLE public.event_state;
