import { prisma } from '$lib/server/db';
import { generatePairings, decideMatchResult, pairKey } from './match-engine.service';
import type { MatchResult } from './match-engine.service';

export class TournamentNotReadyError extends Error {}

const POINTS_BY_RESULT: Record<MatchResult, { white: number; black: number }> = {
	WHITE_WIN: { white: 1, black: 0 },
	BLACK_WIN: { white: 0, black: 1 },
	DRAW: { white: 0.5, black: 0.5 }
};
const BYE_POINTS = 1;

export async function generateRound(tournamentId: string) {
	const tournament = await prisma.tournament.findUnique({
		where: { id: tournamentId },
		include: { participants: true }
	});

	if (!tournament) {
		throw new TournamentNotReadyError('Tournament not found');
	}
	if (tournament.status === 'COMPLETED') {
		throw new TournamentNotReadyError('This tournament has already finished');
	}
	if (tournament.currentRound >= tournament.totalRounds) {
		throw new TournamentNotReadyError('All rounds have already been played');
	}
	if (tournament.participants.length < 2) {
		throw new TournamentNotReadyError('At least 2 players are needed to generate a round');
	}

	const pastMatches = await prisma.match.findMany({ where: { tournamentId } });

	const playedPairs = new Set(
		pastMatches
			.filter((m) => m.blackPlayerId !== null)
			.map((m) => pairKey(m.whitePlayerId, m.blackPlayerId as string))
	);
	const playersWithPastBye = new Set(
		pastMatches.filter((m) => m.blackPlayerId === null).map((m) => m.whitePlayerId)
	);

	const candidates = tournament.participants.map((p) => ({
		playerId: p.playerId,
		rating: 0, // filled in below from Player rows
		points: p.points
	}));

	// participants don't carry rating directly (TournamentPlayer only stores
	// points), so pull ratings in one batch query rather than N+1-ing it
	const players = await prisma.player.findMany({
		where: { id: { in: candidates.map((c) => c.playerId) } }
	});
	const ratingByPlayerId = new Map(players.map((p) => [p.id, p.rating]));
	for (const candidate of candidates) {
		candidate.rating = ratingByPlayerId.get(candidate.playerId) ?? 0;
	}

	const { pairings, byePlayerId } = generatePairings(candidates, playedPairs, playersWithPastBye);
	const nextRound = tournament.currentRound + 1;
	const isLastRound = nextRound >= tournament.totalRounds;

	await prisma.$transaction(async (tx) => {
		for (const pairing of pairings) {
			const result = decideMatchResult(pairing.whiteRating, pairing.blackRating);
			const points = POINTS_BY_RESULT[result];

			// match creation and both point updates are independent writes —
			// running them concurrently instead of one-at-a-time keeps a large
			// tournament's round generation from taking N sequential round trips
			await Promise.all([
				tx.match.create({
					data: {
						tournamentId,
						round: nextRound,
						whitePlayerId: pairing.whitePlayerId,
						blackPlayerId: pairing.blackPlayerId,
						result
					}
				}),
				tx.tournamentPlayer.update({
					where: { tournamentId_playerId: { tournamentId, playerId: pairing.whitePlayerId } },
					data: { points: { increment: points.white } }
				}),
				tx.tournamentPlayer.update({
					where: { tournamentId_playerId: { tournamentId, playerId: pairing.blackPlayerId } },
					data: { points: { increment: points.black } }
				})
			]);
		}

		if (byePlayerId) {
			await tx.match.create({
				data: {
					tournamentId,
					round: nextRound,
					whitePlayerId: byePlayerId,
					blackPlayerId: null,
					result: 'BYE'
				}
			});
			await tx.tournamentPlayer.update({
				where: { tournamentId_playerId: { tournamentId, playerId: byePlayerId } },
				data: { points: { increment: BYE_POINTS } }
			});
		}

		await tx.tournament.update({
			where: { id: tournamentId },
			data: {
				currentRound: nextRound,
				status: isLastRound ? 'COMPLETED' : 'IN_PROGRESS'
			}
		});
	});

	return { round: nextRound, matchesPlayed: pairings.length, hadBye: byePlayerId !== null };
}
