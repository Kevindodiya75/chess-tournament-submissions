import { writable } from "svelte/store";

const initialResult = typeof localStorage !== 'undefined' ? JSON.parse(localStorage.getItem('Results') || '[]') : '[]';

const Results = writable(initialResult);

Results.subscribe((value) => {
    if (typeof localStorage !== 'undefined'){
        localStorage.setItem('Results', JSON.stringify(value))
    }
});

export default Results;