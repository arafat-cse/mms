<?php

namespace App\Services\PrescriptionScan;

/**
 * Test / demo reader: returns a fixed Bangladeshi-style prescription without calling any service.
 * Used by the tests and by PRESCRIPTION_SCAN_DRIVER=fake for trying the app without an API key.
 */
class FakePrescriptionReader implements PrescriptionReader
{
    /** @var array{is_prescription: bool, readable: bool, medicines: list<array<string, mixed>>} */
    public array $result;

    public int $calls = 0;

    public function __construct(public bool $isConfigured = true, ?array $result = null)
    {
        $this->result = $result ?? self::sample();
    }

    public function configured(): bool
    {
        return $this->isConfigured;
    }

    public function read(string $imageBytes, string $mediaType): array
    {
        $this->calls++;

        return $this->result;
    }

    /**
     * Three lines as they often appear: a tablet 1+0+1 after food for 7 days, one at night ongoing,
     * and a mixed insulin 10-0-8 units before food.
     */
    public static function sample(): array
    {
        return [
            'is_prescription' => true,
            'readable' => true,
            'medicines' => [
                [
                    'name' => 'Napa', 'strength' => '500 mg', 'form' => 'tablet', 'insulin_type' => 'not_insulin',
                    'doses' => [
                        ['time' => 'morning', 'amount' => '1', 'unit' => 'tablet'],
                        ['time' => 'night', 'amount' => '1', 'unit' => 'tablet'],
                    ],
                    'meal' => 'after_meal', 'duration_days' => 7, 'ongoing' => false, 'confidence' => 'high',
                    'raw_text' => 'Tab. Napa 500mg 1+0+1 খাবার পরে ৭ দিন', 'note' => '',
                ],
                [
                    'name' => 'Rosuva', 'strength' => '10 mg', 'form' => 'tablet', 'insulin_type' => 'not_insulin',
                    'doses' => [['time' => 'night', 'amount' => '½', 'unit' => 'tablet']],
                    'meal' => 'any', 'duration_days' => 0, 'ongoing' => true, 'confidence' => 'medium',
                    'raw_text' => 'Tab. Rosuva 10 0+0+½ চলবে', 'note' => 'Last letter of the name is unclear.',
                ],
                [
                    'name' => 'Mixtard 30', 'strength' => '', 'form' => 'insulin', 'insulin_type' => 'mixed',
                    'doses' => [
                        ['time' => 'morning', 'amount' => '10', 'unit' => 'units'],
                        ['time' => 'night', 'amount' => '8', 'unit' => 'units'],
                    ],
                    'meal' => 'before_meal', 'duration_days' => 0, 'ongoing' => true, 'confidence' => 'high',
                    'raw_text' => 'Inj. Mixtard 30 10-0-8 units খাবার আগে', 'note' => '',
                ],
            ],
        ];
    }
}
