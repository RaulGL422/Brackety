package dev.rgal.brackety.ranking;

import java.util.Optional;
import java.util.UUID;
import org.springframework.data.jpa.repository.JpaRepository;

interface ExportPresetRepository extends JpaRepository<ExportPreset, UUID> {

    Optional<ExportPreset> findByEventIdAndAccountIdAndPreset(UUID eventId, UUID accountId, String preset);

    void deleteByEventIdAndAccountIdAndPreset(UUID eventId, UUID accountId, String preset);
}
