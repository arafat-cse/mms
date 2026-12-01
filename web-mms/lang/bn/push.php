<?php

// মোবাইল অ্যাপে পুশ সতর্কতা (Services\PushAlerts)। সংখ্যাগুলো আগে থেকেই বাংলা অঙ্কে বসানো হয়।

return [
    'due_title' => ':name: ওষুধ খাওয়ার সময়',
    'due_one' => ':time-এর :medicine',
    'due_slot' => 'খোপ :slot',

    'missed_title' => 'ওষুধ খাওয়া হয়নি',
    'missed_one' => ':name :time-এর :medicine খাননি (খোপ :slot)।',
    'missed_one_no_slot' => ':name :time-এর :medicine খাননি।',
    'missed_many' => ':name :countটি ডোজ খাননি: :list।',
    'missed_item' => ':medicine (:time)',
    'list_separator' => ', ',

    'temperature_title' => 'তাপমাত্রা সতর্কতা',
    'temperature_body' => ':box: :temp °C, নিরাপদ সীমা :min–:max °C।',
    'temperature_body_no_reading' => ':box তাপমাত্রা সতর্কতা দিচ্ছে। ওষুধটি দেখে নিন।',

    'offline_title' => 'বক্স অফলাইন',
    'offline_body' => ':box :duration ধরে সংযুক্ত হয়নি। রিমাইন্ডার বক্সে না-ও পৌঁছাতে পারে।',
    'hours' => ':count ঘণ্টা|:count ঘণ্টা',

    'box_of' => ':name-এর বক্স',
    'box_serial' => 'বক্স :serial',
];
