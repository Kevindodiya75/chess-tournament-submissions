import { writable  } from "svelte/store";

const initialUsers = typeof localStorage !== 'undefined' ? JSON.parse(localStorage.getItem('users') || '[]') : '[]';

const users = writable(initialUsers);

users.subscribe((value) => {
    if (typeof localStorage !== 'undefined'){
        localStorage.setItem('users', JSON.stringify(value))
    }
});

export default users;