-- What each person adjusted in each download of an event (docs/producto/exportaciones-descargas.md): the custom
-- export's settings as JSON, to start from them next time. It goes with the event and with the account.
create table export_preset (
    id         uuid primary key,
    event_id   uuid        not null references event (id) on delete cascade,
    account_id uuid        not null references account (id) on delete cascade,
    preset     varchar(40) not null,
    config     text        not null,
    updated_at timestamptz not null,
    unique (event_id, account_id, preset)
);
create index export_preset_account_idx on export_preset (account_id);
