package dev.rgal.brackety.ranking.dto;

import java.util.List;

/**
 * An export as it will come out, to draw it before downloading: the file's name, and for a PDF its {@code title},
 * {@code heading} (event and date), {@code footer} and orientation; then each of its tables (one per value when split:
 * a page, a worksheet or a CSV of the .zip) with its name, its first rows as the file writes them and how many it has.
 */
public record ExportPreview(
        String fileName, String title, String heading, String footer, boolean landscape, List<Part> tables) {

    public record Part(String name, List<String> headers, List<List<String>> rows, int totalRows) {}
}
