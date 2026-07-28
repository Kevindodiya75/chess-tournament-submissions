import {
  createTournament,
  deleteTournament,
  getTournaments,
  updateTournament
} from "$lib/server/tournament.service";

export async function load() {
  return {
    tournaments: await getTournaments()
  };
}

export const actions = {
  create: async ({ request }: { request: Request }) => {
    const data = await request.formData();

    await createTournament(
      String(data.get("title")),
      String(data.get("location")),
      new Date(String(data.get("date")))
    );

    return { success: true };
  },

  update: async ({ request }: { request: Request }) => {
    const data = await request.formData();

    await updateTournament(
      Number(data.get("id")),
      String(data.get("title")),
      String(data.get("location")),
      new Date(String(data.get("date")))
    );

    return { success: true };
  },

  delete: async ({ request }: { request: Request }) => {
    const data = await request.formData();

    await deleteTournament(
      Number(data.get("id"))
    );

    return { success: true };
  }
};