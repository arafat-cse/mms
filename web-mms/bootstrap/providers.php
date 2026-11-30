<?php

use App\Providers\AppServiceProvider;
use App\Providers\PrescriptionScanServiceProvider;
use App\Providers\PushServiceProvider;

return [
    AppServiceProvider::class,
    PushServiceProvider::class,
    PrescriptionScanServiceProvider::class,
];
