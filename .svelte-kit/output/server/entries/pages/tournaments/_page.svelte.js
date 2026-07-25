import { a as store_get, b as escape_html, o as unsubscribe_stores, r as ensure_array_like, y as attr } from "../../../chunks/server.js";
import { n as players, r as tournaments } from "../../../chunks/store.js";
//#region src/routes/tournaments/+page.svelte
function _page($$renderer, $$props) {
	$$renderer.component(($$renderer) => {
		var $$store_subs;
		let tournamentName = "";
		let tournamentLocation = "";
		let tournamentDate = "";
		let selectedTournamentId = "";
		$$renderer.push(`<div class="page-heading svelte-o4hasj"><div><h2 class="svelte-o4hasj">🏆 Tournaments</h2> <p class="svelte-o4hasj">Manage tournaments and registered players</p></div></div> <div class="form-card svelte-o4hasj"><input type="text" placeholder="Tournament Name"${attr("value", tournamentName)} class="svelte-o4hasj"/> <input type="text" placeholder="Location"${attr("value", tournamentLocation)} class="svelte-o4hasj"/> <input type="date"${attr("value", tournamentDate)} class="svelte-o4hasj"/> <button class="primary-btn svelte-o4hasj">${escape_html("Add Tournament")}</button></div> <div class="select-card svelte-o4hasj"><h3 class="svelte-o4hasj">👥 Add Players to Tournament</h3> `);
		$$renderer.select({
			value: selectedTournamentId,
			class: ""
		}, ($$renderer) => {
			$$renderer.option({ value: "" }, ($$renderer) => {
				$$renderer.push(`Select Tournament`);
			});
			$$renderer.push(`<!--[-->`);
			const each_array = ensure_array_like(store_get($$store_subs ??= {}, "$tournaments", tournaments));
			for (let $$index = 0, $$length = each_array.length; $$index < $$length; $$index++) {
				let tournament = each_array[$$index];
				$$renderer.option({ value: tournament.id }, ($$renderer) => {
					$$renderer.push(`${escape_html(tournament.name)}`);
				});
			}
			$$renderer.push(`<!--]-->`);
		}, "svelte-o4hasj");
		$$renderer.push(`</div> <div class="players-grid svelte-o4hasj"><!--[-->`);
		const each_array_1 = ensure_array_like(store_get($$store_subs ??= {}, "$players", players));
		for (let $$index_1 = 0, $$length = each_array_1.length; $$index_1 < $$length; $$index_1++) {
			let player = each_array_1[$$index_1];
			$$renderer.push(`<div class="player-card svelte-o4hasj"><div class="player-avatar svelte-o4hasj">${escape_html(player.name.charAt(0).toUpperCase())}</div> <h3>${escape_html(player.name)}</h3> <p>Rating: ${escape_html(player.rating)}</p> <button class="add-btn svelte-o4hasj">➕ Add to Tournament</button></div>`);
		}
		$$renderer.push(`<!--]--></div> <h2 class="section-title svelte-o4hasj">All Tournaments</h2> <div class="tournaments-grid svelte-o4hasj">`);
		if (store_get($$store_subs ??= {}, "$tournaments", tournaments).length === 0) {
			$$renderer.push("<!--[0-->");
			$$renderer.push(`<div class="empty-state svelte-o4hasj">🏆 <h3>No tournaments yet</h3></div>`);
		} else {
			$$renderer.push("<!--[-1-->");
			$$renderer.push(`<!--[-->`);
			const each_array_2 = ensure_array_like(store_get($$store_subs ??= {}, "$tournaments", tournaments));
			for (let $$index_2 = 0, $$length = each_array_2.length; $$index_2 < $$length; $$index_2++) {
				let tournament = each_array_2[$$index_2];
				$$renderer.push(`<div class="tournament-card svelte-o4hasj"><div class="tournament-icon svelte-o4hasj">🏆</div> <h3>${escape_html(tournament.name)}</h3> <p class="svelte-o4hasj">📍 ${escape_html(tournament.location)}</p> <p class="svelte-o4hasj">📅 ${escape_html(tournament.date)}</p> <p class="player-count svelte-o4hasj">👥 Players:
          ${escape_html(tournament.players.length)}</p> <div class="actions svelte-o4hasj"><button class="edit-btn svelte-o4hasj">✏️ Edit</button> <button class="delete-btn svelte-o4hasj">🗑️ Delete</button></div></div>`);
			}
			$$renderer.push(`<!--]-->`);
		}
		$$renderer.push(`<!--]--></div>`);
		if ($$store_subs) unsubscribe_stores($$store_subs);
	});
}
//#endregion
export { _page as default };
