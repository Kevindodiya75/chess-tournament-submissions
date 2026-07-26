import { prisma } from '$lib/server/db';

export async function getDashboardStats() {
	const [totalPlayers, totalTournaments, activeTournaments, completedTournaments] =
		await Promise.all([
			prisma.player.count(),
			prisma.tournament.count(),
			prisma.tournament.count({ where: { status: 'IN_PROGRESS' } }),
			prisma.tournament.count({ where: { status: 'COMPLETED' } })
		]);

	return { totalPlayers, totalTournaments, activeTournaments, completedTournaments };
}

const RECENT_TOURNAMENTS_LIMIT = 5;

export async function getRecentTournaments() {
	return prisma.tournament.findMany({
		orderBy: { createdAt: 'desc' },
		take: RECENT_TOURNAMENTS_LIMIT,
		include: { _count: { select: { participants: true } } }
	});
}
