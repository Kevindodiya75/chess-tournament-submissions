/**
 * SvelteKit's ActionResult failure `data` is typed as unknown at the call
 * site — this checks the shape at runtime instead of asserting it with `as`,
 * so a malformed failure payload falls back to the default message instead
 * of silently rendering "undefined" or throwing.
 */
export function getFailureMessage(data: unknown, fallback: string): string {
	if (data && typeof data === 'object' && 'message' in data && typeof data.message === 'string') {
		return data.message;
	}
	return fallback;
}
