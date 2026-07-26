import { fail, redirect } from '@sveltejs/kit';
import type { Actions, PageServerLoad } from './$types';
import { env } from '$env/dynamic/private';
import { verifyPassword, createSessionToken } from '$lib/server/auth';
import { isRateLimited, recordAttempt, clearAttempts } from '$lib/server/rate-limit';

const SESSION_COOKIE_NAME = 'session';
const SESSION_MAX_AGE_SECONDS = 60 * 60 * 24 * 7; // 7 days

export const load: PageServerLoad = async ({ url }) => {
	return { redirectTo: url.searchParams.get('redirectTo') ?? '/' };
};

export const actions: Actions = {
	default: async ({ request, cookies, getClientAddress }) => {
		const formData = await request.formData();
		const password = formData.get('password');
		const redirectTo = (formData.get('redirectTo') as string) || '/';

		const clientKey = getClientAddress();
		if (isRateLimited(clientKey)) {
			return fail(429, { error: 'Too many attempts. Try again in a few minutes.' });
		}

		if (typeof password !== 'string' || password.length === 0) {
			return fail(400, { error: 'Enter a password.' });
		}

		const adminPasswordHash = env.ADMIN_PASSWORD_HASH;
		if (!adminPasswordHash || !env.AUTH_SECRET) {
			// misconfiguration, not a bad password — worth a distinct message
			// so this doesn't look like a normal wrong-password failure
			return fail(500, { error: 'Login is not configured on the server.' });
		}

		if (!verifyPassword(password, adminPasswordHash)) {
			recordAttempt(clientKey);
			return fail(401, { error: 'Incorrect password.' });
		}

		clearAttempts(clientKey);

		cookies.set(SESSION_COOKIE_NAME, createSessionToken(env.AUTH_SECRET), {
			path: '/',
			httpOnly: true,
			secure: process.env.NODE_ENV === 'production',
			sameSite: 'lax',
			maxAge: SESSION_MAX_AGE_SECONDS
		});

		redirect(303, redirectTo);
	}
};
