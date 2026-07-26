import type { PageServerLoad } from './$types';
import { getDashboardStats, getRecentTournaments } from '$lib/server/services/dashboard.service';

export const load: PageServerLoad = async () => {
	const [stats, recentTournaments] = await Promise.all([
		getDashboardStats(),
		getRecentTournaments()
	]);

	return { stats, recentTournaments };
};
