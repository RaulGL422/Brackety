-- Reports to the superadmin (docs/modulos/superadmin-reportes.md). They outlive their author and their event, without
-- naming them, and go a year after being closed, or two after being sent if they never are.
create table report (
    id          uuid primary key,
    type        varchar(20)   not null,
    reason      varchar(120)  not null,
    description varchar(2000) not null,
    account_id  uuid references account (id) on delete set null,
    event_id    uuid references event (id) on delete set null,
    status      varchar(20)   not null,
    -- The superadmin's own; the author never sees them.
    notes       varchar(1000) not null default '',
    created_at  timestamptz   not null,
    updated_at  timestamptz   not null,
    closed_at   timestamptz
);
create index report_account_idx on report (account_id);
create index report_event_idx on report (event_id);
create index report_status_idx on report (status, created_at);

alter table admin_audit drop constraint admin_audit_action_check;
alter table admin_audit
    add constraint admin_audit_action_check check (action in ('ADMIN_LOGIN', 'LOCK_REVOKED', 'ORGANIZER_VALIDATED',
                                                              'MATCH_RESET', 'GROUP_DISSOLVED', 'COMPETITION_CLEARED',
                                                              'USER_SUSPENDED', 'USER_UNSUSPENDED', 'USER_DELETED',
                                                              'CONTROL_CHANGE', 'DEBUG_CHANGE', 'SUPPORT_CHANGED',
                                                              'REPORT_REVIEWED'));
