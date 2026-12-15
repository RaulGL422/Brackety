-- Step-by-step event creation (docs/producto/asistente-eventos.md).

alter table event add column place varchar(120);

-- The creation assistant's work saved to go on later, on any device: nothing is created until the club finishes it.
create table event_draft (
    id         uuid primary key,
    account_id uuid         not null references account (id) on delete cascade,
    -- Preparing the next phase of the league this event is a phase of; null: a new event.
    event_id   uuid references event (id) on delete cascade,
    title      varchar(120) not null,
    content    jsonb        not null check (octet_length(content::text) <= 262144),
    updated_at timestamp with time zone not null
);
create index event_draft_account_idx on event_draft (account_id);
create index event_draft_event_idx on event_draft (event_id);

-- How many phases the league will have (null: not said, the app asks) and when the club closed it.
alter table league add column planned_phases integer check (planned_phases between 1 and 20);
alter table league add column closed_at timestamp with time zone;

-- The phases still to prepare: what the club already knows of each.
create table league_phase_plan (
    league_id  uuid         not null references league (id) on delete cascade,
    number     integer      not null check (number between 2 and 20),
    name       varchar(120) not null,
    event_date date,
    place      varchar(120),
    discipline varchar(40),
    mats       integer check (mats between 1 and 20),
    primary key (league_id, number)
);

-- A category's own version of a test: its length, limit and actions.
alter table modality add column variant_of uuid references modality (id) on delete cascade;
alter table modality add column category_id uuid references event_category (id) on delete cascade;
alter table modality add constraint modality_variant_ck check ((variant_of is null) = (category_id is null));
create unique index modality_variant_uk on modality (variant_of, category_id);
create index modality_category_idx on modality (category_id);

-- Staff for this phase only: a new phase does not bring them.
alter table event_staff add column this_phase_only boolean not null default false;

-- An invitation says what the person may do and whether only for this phase (no role: everyone is a helper).
alter table staff_invitation add column permissions varchar(400);
alter table staff_invitation add column this_phase_only boolean not null default false;
