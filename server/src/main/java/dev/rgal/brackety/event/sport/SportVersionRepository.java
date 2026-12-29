package dev.rgal.brackety.event.sport;

import java.util.List;
import java.util.Set;
import java.util.UUID;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;

interface SportVersionRepository extends JpaRepository<SportVersion, UUID> {

    /** The latest version of each sport, in the order they are listed. */
    @Query("""
            select v from SportVersion v join fetch v.template t
            where v.version = (select max(o.version) from SportVersion o where o.template = t)
            order by t.position""")
    List<SportVersion> findLatest();

    /** The sports of the account's events: one handed over keeps the sport its last club made. */
    @Query(value = """
            select t.code from event e
            join sport_template_version v on v.id = e.sport_version_id
            join sport_template t on t.id = v.template_id
            where e.owner_account_id = :accountId
            union
            select m.sport_code from event e join modality m on m.event_id = e.id
            where e.owner_account_id = :accountId and m.sport_code is not null""", nativeQuery = true)
    Set<String> findCodesInUseBy(UUID accountId);
}
