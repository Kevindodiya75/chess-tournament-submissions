import "../../chunks/server.js";
//#region src/routes/+page.svelte
function _page($$renderer) {
	$$renderer.push(`<div class="page-heading svelte-1uha8ag"><div><h2 class="svelte-1uha8ag">Dashboard</h2> <p class="svelte-1uha8ag">Welcome to Chess Arena Tournament System</p></div></div> <div class="dashboard-grid svelte-1uha8ag"><div class="dashboard-card svelte-1uha8ag"><div class="card-icon svelte-1uha8ag">♟️</div> <h3 class="svelte-1uha8ag">Total Players</h3> <strong class="svelte-1uha8ag">0</strong></div> <div class="dashboard-card svelte-1uha8ag"><div class="card-icon svelte-1uha8ag">🏆</div> <h3 class="svelte-1uha8ag">Total Tournaments</h3> <strong class="svelte-1uha8ag">0</strong></div> <div class="dashboard-card svelte-1uha8ag"><div class="card-icon svelte-1uha8ag">⚔️</div> <h3 class="svelte-1uha8ag">Total Matches</h3> <strong class="svelte-1uha8ag">0</strong></div></div> <div class="welcome-card svelte-1uha8ag"><div><h2 class="svelte-1uha8ag">Welcome to Chess Arena 👋</h2> <p class="svelte-1uha8ag">Manage your players, create tournaments,
      generate matches and view rankings.</p></div> <span class="svelte-1uha8ag">♛</span></div>`);
}
//#endregion
export { _page as default };
