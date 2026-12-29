package dev.rgal.brackety.grouping.dto;

import jakarta.validation.constraints.NotEmpty;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;
import java.util.List;
import java.util.UUID;

/** {@code matId}: where they all go; null: each one to the mat that will be free first when its turn comes. */
public record SendGroupsRequest(@NotEmpty @Size(max = 200) List<@NotNull UUID> groupIds, UUID matId) {}
