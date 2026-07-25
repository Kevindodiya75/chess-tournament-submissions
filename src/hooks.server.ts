import prisma from "$lib/server/prisma";
import type { Handle } from "@sveltejs/kit";

export const handle: Handle = async ({ event, resolve }) => {
	const userId = event.cookies.get("userId");

	if (userId) {
		const user = await prisma.user.findUnique({
			where: {
				id: userId
			}
		});

		event.locals.user = user;
	} else {
		event.locals.user = null;
	}

	return resolve(event);
};