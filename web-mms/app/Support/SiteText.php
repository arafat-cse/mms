<?php

namespace App\Support;

/**
 * Small helpers for the public website texts.
 */
class SiteText
{
    /**
     * Numbers and times in the page language: "08:00" stays "08:00" in English, "০৮:০০" in Bangla.
     */
    public static function n(int|string|null $value): string
    {
        $text = (string) $value;

        return app()->getLocale() === 'bn' ? Bangla::digits($text) : $text;
    }
}
