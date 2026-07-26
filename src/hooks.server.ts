import { redirect, type Handle } from '@sveltejs/kit';
import { env } from '$env/dynamic/private';
import { verifySessionToken } from '$lib/server/auth';

const SESSION_COOKIE_NAME = 'session';
const PUBLIC_PATHS = ['/login'];

// Runs once at server startup (module scope), not per-request — an
// unconfigured deployment should refuse to boot rather than silently accept
// sessions signed with an empty/predictable secret.
if (!env.AUTH_SECRET) {
	throw new Error(
		'AUTH_SECRET environment variable is not set. Generate one (e.g. `openssl rand -hex 32`) and set it before starting the server.'
	);
}
const authSecret = env.AUTH_SECRET;

export const handle: Handle = async ({ event, resolve }) => {
	const token = event.cookies.get(SESSION_COOKIE_NAME);
	event.locals.isAuthenticated = verifySessionToken(token, authSecret);

	const isPublicPath = PUBLIC_PATHS.some((path) => event.url.pathname.startsWith(path));

	if (!event.locals.isAuthenticated && !isPublicPath) {
		const redirectTo = event.url.pathname + event.url.search;
		redirect(303, `/login?redirectTo=${encodeURIComponent(redirectTo)}`);
	}

	// already-logged-in users hitting /login just get sent home instead of
	// seeing the form again
	if (event.locals.isAuthenticated && event.url.pathname === '/login') {
		redirect(303, '/');
	}

	return resolve(event);
};
