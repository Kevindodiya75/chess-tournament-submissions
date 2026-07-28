import { prisma } from "./prisma";

export async function getPlayers() {
  return prisma.player.findMany({
    orderBy: {
      id: "asc"
    }
  });
}

export async function createPlayer(
  name: string,
  age: number,
  rating: number
) {
  return prisma.player.create({
    data: {
      name,
      age,
      rating
    }
  });
}

export async function updatePlayer(
  id: number,
  name: string,
  age: number,
  rating: number
) {
  return prisma.player.update({
    where: { id },
    data: {
      name,
      age,
      rating
    }
  });
}

export async function deletePlayer(id: number) {
	try {
		return await prisma.player.delete({
			where: { id }
		});
	} catch (err: any) {
		throw new Error(
			"This player is registered in one or more tournaments and cannot be deleted."
		);
	}
}