-- The superadmin's hold on an event (docs/modulos/superadmin-reportes.md). Blocked: its staff only looks at it.
-- Deleted: nobody but the superadmin sees it, and it goes for good 30 days after deleted_at.
alter table event
    add column blocked_at timestamptz,
    add column deleted_at timestamptz;
create index event_deleted_idx on event (deleted_at) where deleted_at is not null;

-- A deleted phase leaves its number free for the one the club makes instead.
alter table event drop constraint event_league_phase_uk;
create unique index event_league_phase_uk on event (league_id, phase_number) where deleted_at is null;
create index event_league_idx on event (league_id);

-- What changed goes before the reason (EVENT_CHANGED).
alter table admin_audit alter column reason type varchar(500);
alter table admin_audit drop constraint admin_audit_action_check;
alter table admin_audit
    add constraint admin_audit_action_check check (action in ('ADMIN_LOGIN', 'LOCK_REVOKED', 'ORGANIZER_VALIDATED',
                                                              'MATCH_RESET', 'GROUP_DISSOLVED', 'COMPETITION_CLEARED',
                                                              'USER_SUSPENDED', 'USER_UNSUSPENDED', 'USER_DELETED',
                                                              'CONTROL_CHANGE', 'DEBUG_CHANGE', 'SUPPORT_CHANGED',
                                                              'REPORT_REVIEWED', 'EVENT_BLOCKED', 'EVENT_UNBLOCKED',
                                                              'EVENT_DELETED', 'EVENT_RESTORED', 'EVENT_CHANGED'));
