import {
  createPlayer,
  deletePlayer,
  getPlayers,
  updatePlayer
} from "$lib/server/player.service";

export async function load() {
  return {
    players: await getPlayers()
  };
}

export const actions = {
  create: async ({ request }: { request: Request }) => {
    const data = await request.formData();

    await createPlayer(
      String(data.get("name")),
      Number(data.get("age")),
      Number(data.get("rating"))
    );

    return { success: true };
  },

  update: async ({ request }: { request: Request }) => {
    const data = await request.formData();

    await updatePlayer(
      Number(data.get("id")),
      String(data.get("name")),
      Number(data.get("age")),
      Number(data.get("rating"))
    );

    return { success: true };
  },

  delete: async ({ request }: { request: Request }) => {
    try {
      const data = await request.formData();

      await deletePlayer(Number(data.get("id")));

      return {
        success: true
      };
    } catch (err: any) {
      return {
        success: false,
        error: err.message
      };
    }
  }
};