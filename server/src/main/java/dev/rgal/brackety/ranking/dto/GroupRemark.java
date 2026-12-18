package dev.rgal.brackety.ranking.dto;

import java.time.Instant;
import java.util.UUID;

/**
 * A warning or a note on a group's competitor away from any match. {@code kind}: WARNING or NOTE. {@code by}: who put
 * it, as the staff list names them.
 */
public record GroupRemark(UUID id, UUID competitorId, String kind, String text, String by, Instant at) {}
