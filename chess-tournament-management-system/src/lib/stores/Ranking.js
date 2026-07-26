import { writable } from "svelte/store";

const initialResult = typeof localStorage !== 'undefined' ? JSON.parse(localStorage.getItem('Ranks') || '[]') : '[]';

const Ranks = writable(initialResult);

Ranks.subscribe((value) => {
    if (typeof localStorage !== 'undefined'){
        localStorage.setItem('Ranks', JSON.stringify(value))
    }
});

export default Ranks;