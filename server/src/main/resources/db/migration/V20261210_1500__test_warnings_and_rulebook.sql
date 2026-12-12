-- Each test may have its own warning reasons (null: the event's list) and its own rulebook PDF.
alter table modality add column warning_reasons jsonb;

create table test_rulebook (
    modality_id uuid primary key references modality (id) on delete cascade,
    event_id    uuid         not null references event (id) on delete cascade,
    file_name   varchar(200) not null,
    content     bytea        not null,
    uploaded_at timestamptz  not null
);
create index test_rulebook_event_idx on test_rulebook (event_id);
