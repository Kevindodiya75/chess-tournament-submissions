import { scryptSync, randomBytes, timingSafeEqual, createHmac } from 'node:crypto';

const SESSION_DURATION_MS = 7 * 24 * 60 * 60 * 1000; // 7 days

/**
 * Single-admin password gate, not a multi-user auth system — this app has
 * exactly one operator (the tournament organizer), so a full User table,
 * registration flow, and per-user sessions would be solving a problem this
 * app doesn't have. If this ever needs multiple organizers with distinct
 * permissions, that's the point to introduce a real User model.
 *
 * This module takes its secret as a parameter rather than reading
 * $env/dynamic/private itself — that keeps it a plain, dependency-free
 * module that can be unit tested directly, the same reasoning that kept
 * match-engine.service.ts free of framework imports.
 */

export function hashPassword(password: string): string {
	const salt = randomBytes(16).toString('hex');
	const hash = scryptSync(password, salt, 64).toString('hex');
	return `${salt}:${hash}`;
}

export function verifyPassword(password: string, storedHash: string): boolean {
	const [salt, hash] = storedHash.split(':');
	if (!salt || !hash) return false;

	const candidateHash = scryptSync(password, salt, 64);
	const storedHashBuffer = Buffer.from(hash, 'hex');

	// lengths must match before timingSafeEqual will accept the buffers
	if (candidateHash.length !== storedHashBuffer.length) return false;
	return timingSafeEqual(candidateHash, storedHashBuffer);
}

/** Stateless signed session token — no session table, verified via HMAC instead. */
export function createSessionToken(secret: string): string {
	const expiresAt = Date.now() + SESSION_DURATION_MS;
	const signature = createHmac('sha256', secret).update(String(expiresAt)).digest('hex');
	return `${expiresAt}.${signature}`;
}

export function verifySessionToken(token: string | undefined, secret: string): boolean {
	if (!token) return false;

	const [expiresAtRaw, signature] = token.split('.');
	if (!expiresAtRaw || !signature) return false;

	const expectedSignature = createHmac('sha256', secret).update(expiresAtRaw).digest('hex');

	const signatureBuffer = Buffer.from(signature, 'hex');
	const expectedBuffer = Buffer.from(expectedSignature, 'hex');
	if (signatureBuffer.length !== expectedBuffer.length) return false;
	if (!timingSafeEqual(signatureBuffer, expectedBuffer)) return false;

	return Date.now() < Number(expiresAtRaw);
}
