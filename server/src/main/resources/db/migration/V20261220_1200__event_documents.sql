-- Documents of interest of an event (PDFs), seen only by the club and the staff the audience names.
create table event_document (
    id          uuid primary key,
    event_id    uuid          not null references event (id) on delete cascade,
    name        varchar(120)  not null,
    description varchar(300)  not null default '',
    -- 'ALL' (all the staff) or the event roles that see it, comma separated.
    audience    varchar(100)  not null default 'ALL',
    file_name   varchar(200)  not null,
    content     bytea         not null,
    uploaded_at timestamptz   not null
);
create index event_document_event_idx on event_document (event_id);
