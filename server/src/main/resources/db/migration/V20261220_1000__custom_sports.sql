-- «Crear deporte» (docs/producto/ajustes-rediseno.md, sesión 1): a sport made by a club is only that account's.
-- Official sports have no owner. The picker no longer lists «Otro deporte»; events that have it keep it.
alter table sport_template add column owner_account_id uuid;
create index sport_template_owner_idx on sport_template (owner_account_id);
