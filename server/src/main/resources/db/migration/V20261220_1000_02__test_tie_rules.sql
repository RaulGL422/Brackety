-- «Empates dentro de la prueba» (docs/producto/ajustes-rediseno.md, sesión 1): how a tie in the group of a test is
-- broken; null follows the event's. A category's own rules still come first.
alter table modality add column tie_rules jsonb;
