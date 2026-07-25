import { b as escape_html, r as ensure_array_like, t as attr_class, y as attr } from "../../chunks/server.js";
import { t as page } from "../../chunks/state.js";
//#region src/routes/+layout.svelte
function _layout($$renderer, $$props) {
	$$renderer.component(($$renderer) => {
		let { children } = $$props;
		let menuItems = [
			{
				name: "Dashboard",
				path: "/",
				icon: "📊"
			},
			{
				name: "Players",
				path: "/players",
				icon: "♟️"
			},
			{
				name: "Tournaments",
				path: "/tournaments",
				icon: "🏆"
			},
			{
				name: "Matches",
				path: "/matches",
				icon: "⚔️"
			},
			{
				name: "Rankings",
				path: "/rankings",
				icon: "🥇"
			}
		];
		$$renderer.push(`<div class="app svelte-12qhfyh"><aside class="sidebar svelte-12qhfyh"><div class="brand svelte-12qhfyh"><div class="logo svelte-12qhfyh">♟</div> <div class="svelte-12qhfyh"><h2 class="svelte-12qhfyh">Chess Arena</h2> <span class="svelte-12qhfyh">Tournament System</span></div></div> <nav class="sidebar-nav svelte-12qhfyh"><p class="menu-title svelte-12qhfyh">MAIN MENU</p> <!--[-->`);
		const each_array = ensure_array_like(menuItems);
		for (let $$index = 0, $$length = each_array.length; $$index < $$length; $$index++) {
			let item = each_array[$$index];
			$$renderer.push(`<a${attr("href", item.path)}${attr_class("nav-item svelte-12qhfyh", void 0, { "active": page.url.pathname === item.path })}><span class="nav-icon svelte-12qhfyh">${escape_html(item.icon)}</span> <span class="svelte-12qhfyh">${escape_html(item.name)}</span></a>`);
		}
		$$renderer.push(`<!--]--></nav> <div class="sidebar-footer svelte-12qhfyh"><div class="status-dot svelte-12qhfyh"></div> <span class="svelte-12qhfyh">System Online</span></div></aside> <div class="main-area svelte-12qhfyh"><header class="topbar svelte-12qhfyh"><div><h1 class="svelte-12qhfyh">Chess Tournament Management</h1> <p class="svelte-12qhfyh">Manage players, tournaments and matches</p></div> <div class="profile svelte-12qhfyh"><div class="profile-icon svelte-12qhfyh">👤</div> <div><strong class="svelte-12qhfyh">Admin</strong> <small class="svelte-12qhfyh">Tournament Manager</small></div></div></header> <main class="content svelte-12qhfyh">`);
		children($$renderer);
		$$renderer.push(`<!----></main></div></div>`);
	});
}
//#endregion
export { _layout as default };
