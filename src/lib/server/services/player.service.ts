import { prisma } from '$lib/server/db';
import type { PlayerFormData } from '$lib/validation/player.schema';

/**
 * Thrown when a player can't be deleted because they already have
 * tournament history. The Match/TournamentPlayer relations use
 * onDelete: Restrict, so Prisma throws P2003 (foreign key constraint)
 * — we catch that here and turn it into something a route can show
 * the user directly instead of a raw database error.
 */
export class PlayerHasHistoryError extends Error {
	constructor(playerName: string) {
		super(`${playerName} has existing tournament history and can't be deleted.`);
		this.name = 'PlayerHasHistoryError';
	}
}

export async function listPlayers() {
	return prisma.player.findMany({
		orderBy: { createdAt: 'desc' }
	});
}

export async function getPlayerById(id: string) {
	return prisma.player.findUnique({ where: { id } });
}

export async function createPlayer(data: PlayerFormData) {
	return prisma.player.create({
		data: {
			name: data.name,
			email: data.email || null,
			rating: data.rating
		}
	});
}

export async function updatePlayer(id: string, data: PlayerFormData) {
	return prisma.player.update({
		where: { id },
		data: {
			name: data.name,
			email: data.email || null,
			rating: data.rating
		}
	});
}

export async function deletePlayer(id: string) {
	const player = await prisma.player.findUnique({ where: { id } });
	if (!player) return;

	try {
		await prisma.player.delete({ where: { id } });
	} catch (err) {
		// P2003 = foreign key constraint failure
		if (isForeignKeyError(err)) {
			throw new PlayerHasHistoryError(player.name);
		}
		throw err;
	}
}

function isForeignKeyError(err: unknown): boolean {
	return typeof err === 'object' && err !== null && 'code' in err && err.code === 'P2003';
}
