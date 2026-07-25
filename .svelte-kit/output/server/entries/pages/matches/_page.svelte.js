import { a as store_get, b as escape_html, o as unsubscribe_stores, r as ensure_array_like } from "../../../chunks/server.js";
import { r as tournaments, t as matches } from "../../../chunks/store.js";
//#region src/routes/matches/+page.svelte
function _page($$renderer, $$props) {
	$$renderer.component(($$renderer) => {
		var $$store_subs;
		let selectedTournamentId = "";
		$$renderer.push(`<div class="page-heading svelte-1whnkwe"><h2 class="svelte-1whnkwe">⚔️ Matches</h2> <p class="svelte-1whnkwe">Generate random matches and record winners</p></div> <div class="form-card svelte-1whnkwe">`);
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
		}, "svelte-1whnkwe");
		$$renderer.push(` <button class="primary-btn svelte-1whnkwe">⚔️ Generate Random Matches</button></div> <div class="matches-list">`);
		if (store_get($$store_subs ??= {}, "$matches", matches).length === 0) {
			$$renderer.push("<!--[0-->");
			$$renderer.push(`<div class="empty-state svelte-1whnkwe"><div class="empty-icon svelte-1whnkwe">⚔️</div> <h3>No Matches Yet</h3> <p>Select a tournament and generate matches.</p></div>`);
		} else {
			$$renderer.push("<!--[-1-->");
			$$renderer.push(`<!--[-->`);
			const each_array_1 = ensure_array_like(store_get($$store_subs ??= {}, "$matches", matches));
			for (let $$index_1 = 0, $$length = each_array_1.length; $$index_1 < $$length; $$index_1++) {
				let match = each_array_1[$$index_1];
				$$renderer.push(`<div class="match-card svelte-1whnkwe"><h3 class="svelte-1whnkwe">🏆 ${escape_html(match.tournamentName)}</h3> <div class="players svelte-1whnkwe"><div class="player svelte-1whnkwe"><span class="svelte-1whnkwe">♟️</span> <strong>${escape_html(match.playerOne)}</strong></div> <div class="versus svelte-1whnkwe">VS</div> <div class="player svelte-1whnkwe"><span class="svelte-1whnkwe">♟️</span> <strong>${escape_html(match.playerTwo)}</strong></div></div> <div class="winner svelte-1whnkwe">🏆 Winner: <strong>${escape_html(match.winner)}</strong></div> <button class="delete-btn svelte-1whnkwe">🗑️ Delete</button></div>`);
			}
			$$renderer.push(`<!--]-->`);
		}
		$$renderer.push(`<!--]--></div>`);
		if ($$store_subs) unsubscribe_stores($$store_subs);
	});
}
//#endregion
export { _page as default };
