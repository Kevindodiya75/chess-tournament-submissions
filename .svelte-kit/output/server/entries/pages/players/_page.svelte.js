import { a as store_get, b as escape_html, o as unsubscribe_stores, r as ensure_array_like, y as attr } from "../../../chunks/server.js";
import { n as players } from "../../../chunks/store.js";
//#region src/routes/players/+page.svelte
function _page($$renderer, $$props) {
	$$renderer.component(($$renderer) => {
		var $$store_subs;
		$$renderer.push(`<div class="page-heading svelte-wtkzqx"><div><h2 class="svelte-wtkzqx">♟️ Players</h2> <p class="svelte-wtkzqx">Manage all registered chess players</p></div></div> <div class="form-card svelte-wtkzqx"><input type="text" placeholder="Player Name"${attr("value", "")} class="svelte-wtkzqx"/> <input type="email" placeholder="Email"${attr("value", "")} class="svelte-wtkzqx"/> <input type="number" placeholder="Rating"${attr("value", "")} class="svelte-wtkzqx"/> <button class="primary-btn svelte-wtkzqx">${escape_html("Add Player")}</button></div> <div class="players-grid svelte-wtkzqx">`);
		if (store_get($$store_subs ??= {}, "$players", players).length === 0) {
			$$renderer.push("<!--[0-->");
			$$renderer.push(`<div class="empty-state svelte-wtkzqx">♟️ <h3>No players yet</h3> <p>Add your first chess player</p></div>`);
		} else {
			$$renderer.push("<!--[-1-->");
			$$renderer.push(`<!--[-->`);
			const each_array = ensure_array_like(store_get($$store_subs ??= {}, "$players", players));
			for (let $$index = 0, $$length = each_array.length; $$index < $$length; $$index++) {
				let player = each_array[$$index];
				$$renderer.push(`<div class="player-card svelte-wtkzqx"><div class="player-avatar svelte-wtkzqx">${escape_html(player.name.charAt(0).toUpperCase())}</div> <h3>${escape_html(player.name)}</h3> <p class="svelte-wtkzqx">${escape_html(player.email)}</p> <span class="rating svelte-wtkzqx">Rating: ${escape_html(player.rating)}</span> <div class="actions svelte-wtkzqx"><button class="edit-btn svelte-wtkzqx">✏️ Edit</button> <button class="delete-btn svelte-wtkzqx">🗑️ Delete</button></div></div>`);
			}
			$$renderer.push(`<!--]-->`);
		}
		$$renderer.push(`<!--]--></div>`);
		if ($$store_subs) unsubscribe_stores($$store_subs);
	});
}
//#endregion
export { _page as default };
