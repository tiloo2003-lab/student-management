<?php

namespace App\Http\Middleware;

use App\Contracts\Repositories\ActivityRepositoryInterface;
use Closure;
use Illuminate\Http\Request;
use Symfony\Component\HttpFoundation\Response;
use Throwable;

class RecordActivity
{
    public function __construct(private ActivityRepositoryInterface $activity)
    {
    }

    public function handle(Request $request, Closure $next): Response
    {
        $response = $next($request);
        if (! $request->isMethodSafe() && $response->isSuccessful() && ! $request->is('api/teacher/courses/*/grades', 'api/teacher/courses/*/attendance')) {
            try {
                // Record resource identifiers only. Never include form fields or query strings.
                $this->activity->record($request->user(), $request->method().' /'.substr($request->path(), 0, 110));
            } catch (Throwable $error) {
                report($error);
            }
        }

        return $response;
    }
}
