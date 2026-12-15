-- Run by support-account.sh, which passes :'email', :'hash' (empty: keep the password) and :'org', and commits only
-- after you confirm. The superadmin can take support away later in Usuarios (audited there, not here).
select set_config('support.email', :'email', true),
       set_config('support.hash', :'hash', true),
       set_config('support.org', :'org', true);

do $$
declare
    new_email text := lower(trim(current_setting('support.email')));
    hash      text := current_setting('support.hash');
    org       text := nullif(trim(current_setting('support.org')), '');
    acc_id    uuid;
begin
    if new_email !~ '^[^@\s]+@[^@\s]+\.[^@\s]+$' then
        raise exception 'Not an email: %', new_email;
    end if;
    if hash <> '' and hash !~ '^\$argon2id\$' then
        raise exception 'The password hash must come from --superadmin-hash';
    end if;
    select a.id into acc_id from account a where lower(a.email) = new_email;
    if acc_id is null then
        if hash = '' then
            raise exception 'A new account needs a password';
        end if;
        acc_id := gen_random_uuid();
        insert into account (id, email, password_hash, email_verified, locale, status, support, created_at, updated_at)
        values (acc_id, new_email, hash, true, 'es', 'ACTIVE', true, now(), now());
        raise notice 'New account %', new_email;
    else
        if exists (select 1 from account where account.id = acc_id and (status <> 'ACTIVE' or suspended_at is not null)) then
            raise exception '% is deleted or suspended: lift that in the superadmin first', new_email;
        end if;
        update account
        set support = true, email_verified = true, updated_at = now(),
            password_hash = case when hash = '' then password_hash else hash end,
            sessions_revoked_at = case when hash = '' then sessions_revoked_at else now() end
        where account.id = acc_id;
        raise notice 'Existing account %: support on', new_email;
    end if;
    insert into profile (id, account_id, type, validated, organization_name, created_at)
    values (gen_random_uuid(), acc_id, 'CLUB', true, org, now())
    on conflict (account_id, type) do update set validated = true;
end
$$;

select a.email, a.email_verified, a.support, string_agg(p.type || case when p.validated then ' validated' else '' end, ', ') profiles
from account a join profile p on p.account_id = a.id
where lower(a.email) = lower(trim(current_setting('support.email')))
group by a.email, a.email_verified, a.support;
