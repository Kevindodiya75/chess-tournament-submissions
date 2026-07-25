import { json } from '@sveltejs/kit';
import bcrypt from 'bcrypt';
import prisma from '$lib/server/prisma';

export async function POST({ request, cookies }) {
	try {
		const { email, password } = await request.json();

		if (!email || !password) {
			return json({ message: 'Email and password are required.' }, { status: 400 });
		}

		const user = await prisma.user.findUnique({
			where: { email }
		});

		if (!user) {
			return json({ message: 'Invalid email or password.' }, { status: 401 });
		}

		const validPassword = await bcrypt.compare(password, user.password);

		if (!validPassword) {
			return json({ message: 'Invalid email or password.' }, { status: 401 });
		}

		// Store user information in cookies
		cookies.set('userId', user.id, {
			path: '/',
			httpOnly: true,
			sameSite: 'strict',
			secure: false, // Change to true when deploying with HTTPS
			maxAge: 60 * 60 * 24 // 1 day
		});

		return json({
			message: 'Login successful!',
			user: {
				id: user.id,
				name: user.name,
				role: user.role
			}
		});
	} catch (error) {
		console.error(error);
		return json({ message: 'Internal server error.' }, { status: 500 });
	}
}