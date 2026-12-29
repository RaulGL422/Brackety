package dev.rgal.brackety.event;

import java.time.Instant;
import java.util.Optional;
import java.util.UUID;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Modifying;
import org.springframework.data.jpa.repository.Query;

public interface OrganizationRepository extends JpaRepository<Organization, UUID> {

    Optional<Organization> findByOwnerAccountIdAndNameIgnoreCase(UUID ownerAccountId, String name);

    /** The clubs of someone left without events: nobody uses them, and they would keep the account from going. */
    @Modifying
    @Query(
            value = "delete from organization o where o.owner_account_id = :owner"
                    + " and not exists (select 1 from event e where e.owner_account_id = :owner)"
                    + " and not exists (select 1 from event_organization eo where eo.organization_id = o.id)",
            nativeQuery = true)
    void deleteOfOwnerWithoutEvents(UUID owner);

    /** The owner's club with that name (case aside), or a new one: the same club is never stored twice. */
    default Organization named(UUID ownerAccountId, String name, String shortName, Instant now) {
        return findByOwnerAccountIdAndNameIgnoreCase(ownerAccountId, name)
                .orElseGet(() -> save(new Organization(ownerAccountId, name, shortName, now)));
    }
}
