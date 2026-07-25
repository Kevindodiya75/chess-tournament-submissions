

export const index = 5;
let component_cache;
export const component = async () => component_cache ??= (await import('../entries/pages/rankings/_page.svelte.js')).default;
export const imports = ["_app/immutable/nodes/5.D6AeJTE6.js","_app/immutable/chunks/e6wT2z1n.js","_app/immutable/chunks/xihTtKlq.js","_app/immutable/chunks/30GkYD_X.js","_app/immutable/chunks/pTXIHHjC.js"];
export const stylesheets = ["_app/immutable/assets/5.CYgLkZy3.css"];
export const fonts = [];
