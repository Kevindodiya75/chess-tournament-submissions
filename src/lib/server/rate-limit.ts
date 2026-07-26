/**
 * In-memory, per-instance rate limiting. Fine for this app's actual
 * deployment shape (single container, single Postgres) — if this ever runs
 * as multiple replicas behind a load balancer, this needs to move to a
 * shared store (Redis) since each instance would otherwise track its own
 * separate attempt counts.
 */

const MAX_ATTEMPTS = 5;
const WINDOW_MS = 15 * 60 * 1000; // 15 minutes

type AttemptRecord = { count: number; windowStart: number };

const attempts = new Map<string, AttemptRecord>();

export function isRateLimited(key: string): boolean {
	const record = attempts.get(key);
	if (!record) return false;

	const windowExpired = Date.now() - record.windowStart > WINDOW_MS;
	if (windowExpired) {
		attempts.delete(key);
		return false;
	}

	return record.count >= MAX_ATTEMPTS;
}

export function recordAttempt(key: string): void {
	const record = attempts.get(key);
	const windowExpired = !record || Date.now() - record.windowStart > WINDOW_MS;

	if (windowExpired) {
		attempts.set(key, { count: 1, windowStart: Date.now() });
	} else {
		record.count++;
	}
}

export function clearAttempts(key: string): void {
	attempts.delete(key);
}
