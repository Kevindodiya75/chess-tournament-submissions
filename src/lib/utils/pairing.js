// Fisher-Yates — way better than sort(() => Math.random() - 0.5)
function shuffle(arr) {
	const a = [...arr];
	for (let i = a.length - 1; i > 0; i--) {
		const j = Math.floor(Math.random() * (i + 1));
		[a[i], a[j]] = [a[j], a[i]];
	}
	return a;
}

export function generatePairings(playerIds) {
	if (playerIds.length < 2) throw new Error('Need at least 2 players');

	const pool = shuffle(playerIds);
	const bye = pool.length % 2 !== 0 ? pool.pop() : null;

	const pairs = [];
	for (let i = 0; i < pool.length; i += 2) {
		pairs.push([pool[i], pool[i + 1]]);
	}

	return { pairs, bye };
}

export function randomWinner(p1, p2) {
	return Math.random() < 0.5 ? p1 : p2;
}
