import { prisma } from "./prisma";

export async function getTournaments() {
  return prisma.tournament.findMany({
    orderBy: {
      id: "asc"
    }
  });
}

export async function createTournament(
  title: string,
  location: string,
  date: Date
) {
  return prisma.tournament.create({
    data: {
      title,
      location,
      date
    }
  });
}

export async function updateTournament(
	id: number,
	title: string,
	location: string,
	date: Date
) {
	const tournament = await prisma.tournament.findUnique({
		where: { id },
		include: {
			matches: true
		}
	});

	if (!tournament) {
		throw new Error("Tournament not found");
	}

	if (
		tournament.status === "COMPLETED" ||
		tournament.matches.length > 0
	) {
		throw new Error(
			"Tournament cannot be edited after matches have been generated."
		);
	}

	return prisma.tournament.update({
		where: { id },
		data: {
			title,
			location,
			date
		}
	});
}

export async function deleteTournament(id: number) {
  return prisma.tournament.delete({
    where: {
      id
    }
  });
}