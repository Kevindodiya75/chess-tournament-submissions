import { a as store_get, b as escape_html, n as derived, o as unsubscribe_stores, r as ensure_array_like } from "../../../chunks/server.js";
import { n as players, t as matches } from "../../../chunks/store.js";
//#region src/routes/rankings/+page.svelte
function _page($$renderer, $$props) {
	$$renderer.component(($$renderer) => {
		var $$store_subs;
		const rankings = derived(() => store_get($$store_subs ??= {}, "$players", players).map((player) => {
			const wins = store_get($$store_subs ??= {}, "$matches", matches).filter((match) => String(match.winnerId) === String(player.id)).length;
			return {
				...player,
				wins
			};
		}).sort((a, b) => b.wins - a.wins).slice(0, 3).map((player, index) => ({
			...player,
			position: index + 1
		})));
		$$renderer.push(`<div class="page-heading svelte-78bavc"><div><h2 class="svelte-78bavc">🏆 Rankings</h2> <p class="svelte-78bavc">Top 3 players based on tournament wins</p></div></div> <div class="ranking-card svelte-78bavc">`);
		if (rankings().length === 0) {
			$$renderer.push("<!--[0-->");
			$$renderer.push(`<div class="empty-state svelte-78bavc"><div class="empty-icon svelte-78bavc">🏆</div> <h3>No Rankings Yet</h3> <p>Generate matches to see rankings.</p></div>`);
		} else {
			$$renderer.push("<!--[-1-->");
			$$renderer.push(`<!--[-->`);
			const each_array = ensure_array_like(rankings());
			for (let $$index = 0, $$length = each_array.length; $$index < $$length; $$index++) {
				let player = each_array[$$index];
				$$renderer.push(`<div class="ranking-row svelte-78bavc"><div class="position svelte-78bavc">`);
				if (player.position === 1) {
					$$renderer.push("<!--[0-->");
					$$renderer.push(`🥇`);
				} else if (player.position === 2) {
					$$renderer.push("<!--[1-->");
					$$renderer.push(`🥈`);
				} else {
					$$renderer.push("<!--[-1-->");
					$$renderer.push(`🥉`);
				}
				$$renderer.push(`<!--]--></div> <div class="avatar svelte-78bavc">${escape_html(player.name.charAt(0).toUpperCase())}</div> <div class="player-info svelte-78bavc"><h3 class="svelte-78bavc">${escape_html(player.name)}</h3> <p class="svelte-78bavc">Rating:
            ${escape_html(player.rating)}</p></div> <div class="wins svelte-78bavc"><strong class="svelte-78bavc">${escape_html(player.wins)}</strong> <span class="svelte-78bavc">Wins</span></div></div>`);
			}
			$$renderer.push(`<!--]-->`);
		}
		$$renderer.push(`<!--]--></div>`);
		if ($$store_subs) unsubscribe_stores($$store_subs);
	});
}
//#endregion
export { _page as default };
