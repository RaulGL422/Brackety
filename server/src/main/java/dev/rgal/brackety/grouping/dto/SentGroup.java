package dev.rgal.brackety.grouping.dto;

import java.util.UUID;

/** {@code matNumber}: null if its matches go to the free mats. */
public record SentGroup(UUID id, int number, Integer matNumber) {}
