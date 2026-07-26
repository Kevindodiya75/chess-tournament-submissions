import { test, describe } from 'node:test';
import assert from 'node:assert/strict';
import { hashPassword, verifyPassword, createSessionToken, verifySessionToken } from './auth.ts';

describe('hashPassword / verifyPassword', () => {
	test('accepts the correct password', () => {
		const hash = hashPassword('correct-horse-battery-staple');
		assert.equal(verifyPassword('correct-horse-battery-staple', hash), true);
	});

	test('rejects a wrong password', () => {
		const hash = hashPassword('correct-horse-battery-staple');
		assert.equal(verifyPassword('wrong-password', hash), false);
	});

	test('rejects a malformed stored hash instead of throwing', () => {
		assert.equal(verifyPassword('anything', 'not-a-valid-hash-format'), false);
	});

	test('two hashes of the same password are different (random salt)', () => {
		const first = hashPassword('same-password');
		const second = hashPassword('same-password');
		assert.notEqual(first, second);
	});
});

describe('createSessionToken / verifySessionToken', () => {
	test('a freshly created token verifies with the same secret', () => {
		const token = createSessionToken('my-secret');
		assert.equal(verifySessionToken(token, 'my-secret'), true);
	});

	test('rejects a token signed with a different secret', () => {
		const token = createSessionToken('my-secret');
		assert.equal(verifySessionToken(token, 'wrong-secret'), false);
	});

	test('rejects a tampered token', () => {
		const token = createSessionToken('my-secret');
		const tampered = token.slice(0, -2) + 'zz';
		assert.equal(verifySessionToken(tampered, 'my-secret'), false);
	});

	test('rejects an empty/undefined token', () => {
		assert.equal(verifySessionToken(undefined, 'my-secret'), false);
		assert.equal(verifySessionToken('', 'my-secret'), false);
	});

	test('rejects a malformed token missing the signature part', () => {
		assert.equal(verifySessionToken('12345', 'my-secret'), false);
	});
});
