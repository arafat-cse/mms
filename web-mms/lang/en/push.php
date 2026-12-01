<?php

// Push alerts to the mobile app (Services\PushAlerts). Bangla: lang/bn/push.php.

return [
    'due_title' => ':name: time for medicine',
    'due_one' => ':medicine at :time',
    'due_slot' => 'compartment :slot',

    'missed_title' => 'Missed dose',
    'missed_one' => ':name did not take :medicine at :time (compartment :slot).',
    'missed_one_no_slot' => ':name did not take :medicine at :time.',
    'missed_many' => ':name did not take :count doses: :list.',
    'missed_item' => ':medicine (:time)',
    'list_separator' => ', ',

    'temperature_title' => 'Storage temperature alarm',
    'temperature_body' => ':box: :temp °C, safe range :min–:max °C.',
    'temperature_body_no_reading' => ':box reports a storage temperature alarm. Check the medicine.',

    'offline_title' => 'Box is offline',
    'offline_body' => ':box has not connected for :duration. Reminders may not reach it.',
    'hours' => '1 hour|:count hours',

    'box_of' => ":name's box",
    'box_serial' => 'Box :serial',
];
