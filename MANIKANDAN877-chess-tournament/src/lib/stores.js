import { writable } from 'svelte/store';
import { PlayersDB, TournamentsDB } from './db.js';

function createPlayersStore() {
  const { subscribe, set } = writable(PlayersDB.getAll());

  return {
    subscribe,
    refresh: () => set(PlayersDB.getAll()),
    add: (data) => {
      PlayersDB.create(data);
      set(PlayersDB.getAll());
    },
    edit: (id, updates) => {
      PlayersDB.update(id, updates);
      set(PlayersDB.getAll());
    },
    remove: (id) => {
      PlayersDB.delete(id);
      set(PlayersDB.getAll());
    }
  };
}

function createTournamentsStore() {
  const { subscribe, set } = writable(TournamentsDB.getAll());

  return {
    subscribe,
    refresh: () => set(TournamentsDB.getAll()),
    add: (data) => {
      const t = TournamentsDB.create(data);
      set(TournamentsDB.getAll());
      return t;
    },
    edit: (id, updates) => {
      TournamentsDB.update(id, updates);
      set(TournamentsDB.getAll());
    },
    remove: (id) => {
      TournamentsDB.delete(id);
      set(TournamentsDB.getAll());
    }
  };
}

export const players = createPlayersStore();
export const tournaments = createTournamentsStore();
