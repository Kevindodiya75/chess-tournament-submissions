import { prisma } from '$lib/server/db';
import type { TournamentFormData, TournamentUpdateFormData } from '$lib/validation/tournament.schema';

export class TournamentPlayerHasMatchesError extends Error {
	constructor(playerName: string) {
		super(`${playerName} already has recorded matches in this tournament and can't be removed.`);
		this.name = 'TournamentPlayerHasMatchesError';
	}
}

export async function listTournaments() {
	return prisma.tournament.findMany({
		orderBy: { createdAt: 'desc' },
		include: { _count: { select: { participants: true } } }
	});
}

export async function getTournamentDetail(id: string) {
	return prisma.tournament.findUnique({
		where: { id },
		include: {
			participants: {
				include: { player: true },
				orderBy: { points: 'desc' }
			},
			matches: {
				include: {
					whitePlayer: { select: { name: true } },
					blackPlayer: { select: { name: true } }
				},
				orderBy: [{ round: 'asc' }, { playedAt: 'asc' }]
			}
		}
	});
}

export async function createTournament(data: TournamentFormData) {
	return prisma.tournament.create({
		data: {
			name: data.name,
			description: data.description || null,
			totalRounds: data.totalRounds
		}
	});
}

export async function updateTournament(id: string, data: TournamentUpdateFormData) {
	return prisma.tournament.update({
		where: { id },
		data: {
			name: data.name,
			description: data.description || null
		}
	});
}

export async function deleteTournament(id: string) {
	// Match/TournamentPlayer rows cascade — a tournament "owns" its rounds and
	// participation records the way a player never owns their own match history.
	await prisma.tournament.delete({ where: { id } });
}

/** Players not already entered into this tournament — feeds the "add player" list. */
export async function getAvailablePlayers(tournamentId: string) {
	return prisma.player.findMany({
		where: { participations: { none: { tournamentId } } },
		orderBy: { name: 'asc' }
	});
}

export async function addPlayerToTournament(tournamentId: string, playerId: string) {
	const alreadyIn = await prisma.tournamentPlayer.findUnique({
		where: { tournamentId_playerId: { tournamentId, playerId } }
	});
	if (alreadyIn) return alreadyIn;

	return prisma.tournamentPlayer.create({
		data: { tournamentId, playerId }
	});
}

export async function removePlayerFromTournament(tournamentId: string, playerId: string) {
	const matchCount = await prisma.match.count({
		where: {
			tournamentId,
			OR: [{ whitePlayerId: playerId }, { blackPlayerId: playerId }]
		}
	});

	if (matchCount > 0) {
		const player = await prisma.player.findUnique({ where: { id: playerId } });
		throw new TournamentPlayerHasMatchesError(player?.name ?? 'This player');
	}

	await prisma.tournamentPlayer.delete({
		where: { tournamentId_playerId: { tournamentId, playerId } }
	});
}
