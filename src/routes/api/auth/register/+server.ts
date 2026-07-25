import { json } from '@sveltejs/kit';
import bcrypt from 'bcrypt';
import prisma from '$lib/server/prisma';

export async function POST({ request }) {
	try {
		const { name, email, password } = await request.json();

		// Validate input
		if (!name || !email || !password) {
			return json(
				{ message: 'All fields are required.' },
				{ status: 400 }
			);
		}

		// Check if user already exists
		const existingUser = await prisma.user.findUnique({
			where: { email }
		});

		if (existingUser) {
			return json(
				{ message: 'Email is already registered.' },
				{ status: 409 }
			);
		}

		// Hash password
		const hashedPassword = await bcrypt.hash(password, 10);

		// Create user
		await prisma.user.create({
			data: {
				name,
				email,
				password: hashedPassword
			}
		});

		return json(
			{ message: 'Registration successful!' },
			{ status: 201 }
		);
	} catch (error) {
		console.error(error);

		return json(
			{ message: 'Internal server error.' },
			{ status: 500 }
		);
	}
}