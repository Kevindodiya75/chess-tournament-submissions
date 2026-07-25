import { PrismaClient, Role } from "@prisma/client";
import bcrypt from "bcrypt";

const prisma = new PrismaClient();

async function main() {
	const adminPassword = await bcrypt.hash("Admin123@", 10);
	const organizerPassword = await bcrypt.hash("Org123@", 10);

	// Create Admin
	await prisma.user.upsert({
		where: {
			email: "admin@gmail.com"
		},
		update: {},
		create: {
			name: "Admin",
			email: "admin@gmail.com",
			password: adminPassword,
			role: Role.ADMIN
		}
	});

	// Create Organizer
	await prisma.user.upsert({
		where: {
			email: "organizer@gmail.com"
		},
		update: {},
		create: {
			name: "Organizer",
			email: "organizer@gmail.com",
			password: organizerPassword,
			role: Role.ORGANIZER
		}
	});

	console.log("✅ Default users created successfully.");
}

main()
	.catch((e) => {
		console.error(e);
		process.exit(1);
	})
	.finally(async () => {
		await prisma.$disconnect();
	});