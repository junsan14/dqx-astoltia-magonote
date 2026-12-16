<?php

namespace App\Http\Middleware;

use Closure;
use Illuminate\Http\Request;

class RequireEditor
{
    public function handle(Request $request, Closure $next)
    {
        $route = $request->route()->uri();
        $publicSubmission = in_array($route, ['api/contact', 'api/content-reports'], true)
            || str_starts_with($route, 'api/kishoju/');
        if (str_starts_with($route, 'api/admin/') || (!$request->isMethodSafe() && !$publicSubmission)) {
            $user = $request->user('sanctum');
            abort_unless($user, 401);
            abort_unless($user->is_admin, 403);
        }

        return $next($request);
    }
}
