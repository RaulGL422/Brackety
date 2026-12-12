package dev.rgal.brackety.setup;

import java.util.List;
import java.util.Optional;
import java.util.UUID;
import org.springframework.data.jpa.repository.JpaRepository;

interface EventDraftRepository extends JpaRepository<EventDraft, UUID> {

    List<EventDraft> findByAccountIdOrderByUpdatedAtDesc(UUID accountId);

    Optional<EventDraft> findByIdAndAccountId(UUID id, UUID accountId);

    long countByAccountId(UUID accountId);
}
