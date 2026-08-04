<?php

use Illuminate\Foundation\Application;
use Illuminate\Foundation\Configuration\Exceptions;
use Illuminate\Foundation\Configuration\Middleware;

return Application::configure(basePath: dirname(__DIR__))
    ->withRouting(
        web: __DIR__.'/../routes/web.php',
        // Rute untuk aplikasi mobile (Flutter). Laravel memberinya awalan `/api`
        // dan grup middleware `api` (stateless, tanpa sesi/CSRF) secara otomatis.
        api: __DIR__.'/../routes/api.php',
        commands: __DIR__.'/../routes/console.php',
        health: '/up',
    )
    ->withMiddleware(function (Middleware $middleware): void {
        // `active` menghadang akun yang belum disetujui (pending/rejected) dan
        // mengarahkannya ke halaman tunggu — dipasang pada grup rute terautentikasi.
        $middleware->alias([
            'active' => \App\Http\Middleware\EnsureUserIsActive::class,
        ]);
    })
    ->withExceptions(function (Exceptions $exceptions): void {
        //
    })->create();
