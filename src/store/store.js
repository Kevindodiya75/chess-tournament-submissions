import { writable } from "svelte/store";

function createLocalStore(key, defaultValue) {
    const storedValue = localStorage.getItem(key);

    const store = writable(
        storedValue ? JSON.parse(storedValue) : defaultValue
    );

    store.subscribe(value => {
        localStorage.setItem(key, JSON.stringify(value));
    });

    return store;
}

export const players = createLocalStore("players", []);
export const tournaments = createLocalStore("tournaments", []);
export const matches = createLocalStore("matches", []);