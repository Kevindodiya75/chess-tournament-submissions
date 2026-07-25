import { json } from '@sveltejs/kit';
import { prisma } from '$lib/server/prisma';

export async function GET() {
	try {
		await prisma.$queryRaw`SELECT 1`;

		return json({
			success: true,
			message: 'Database connected successfully!'
		});
	} catch (error) {
		console.error(error);

		return json({
			success: false,
			message: 'Database connection failed!'
		}, { status: 500 });
	}
}