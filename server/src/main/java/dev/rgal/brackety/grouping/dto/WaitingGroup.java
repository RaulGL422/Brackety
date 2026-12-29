package dev.rgal.brackety.grouping.dto;

import dev.rgal.brackety.grouping.dto.MatGroups.Member;
import java.util.List;
import java.util.UUID;

/**
 * A group made and not sent to a mat yet. {@code members}: in group order, wildcards marked. {@code sharesMats}: its
 * matches will go to the free mats, so no mat can be chosen for it.
 */
public record WaitingGroup(
        UUID id, int number, String categoryName, List<Member> members, boolean sharesMats, String createdBy) {}
