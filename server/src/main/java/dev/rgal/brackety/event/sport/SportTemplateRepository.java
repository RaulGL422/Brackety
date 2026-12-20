package dev.rgal.brackety.event.sport;

import java.util.UUID;
import org.springframework.data.jpa.repository.JpaRepository;

interface SportTemplateRepository extends JpaRepository<SportTemplate, UUID> {

    long countByOwnerAccountId(UUID ownerAccountId);
}
