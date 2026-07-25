import { writable } from "svelte/store";

const initialTournament = typeof localStorage !== 'undefined' ? JSON.parse(localStorage.getItem('Tournament') || '[]') : '[]';

const Tournaments = writable(initialTournament);

Tournaments.subscribe((value) => {
    if (typeof localStorage !== 'undefined'){
        localStorage.setItem('Tournament', JSON.stringify(value))
    }
});

export default Tournaments;