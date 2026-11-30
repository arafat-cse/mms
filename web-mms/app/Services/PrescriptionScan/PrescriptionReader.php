<?php

namespace App\Services\PrescriptionScan;

/**
 * Reads a photo of a doctor's prescription and returns the medicines on it.
 *
 * The result is only a suggestion for the review screen in the app: a person checks every line
 * before anything is saved. Implementations must not store the image or the text.
 */
interface PrescriptionReader
{
    /**
     * False when the reader cannot work at all (for example no API key): the app then lets people type.
     */
    public function configured(): bool;

    /**
     * @return array{is_prescription: bool, readable: bool, medicines: list<array<string, mixed>>}
     *
     * @throws PrescriptionScanFailed
     */
    public function read(string $imageBytes, string $mediaType): array;
}
