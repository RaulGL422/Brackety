package dev.rgal.brackety.ranking.dto;

/** One of the event's downloads as this person starts it: what they adjusted ({@code saved}) or the built-in one. */
public record ExportPresetView(String preset, boolean saved, ExportRequest request) {}
