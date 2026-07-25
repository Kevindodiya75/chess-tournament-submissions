import { redirect } from "@sveltejs/kit";

export async function GET({ cookies }) {
	cookies.delete("userId", {
		path: "/"
	});

	throw redirect(303, "/login");
}