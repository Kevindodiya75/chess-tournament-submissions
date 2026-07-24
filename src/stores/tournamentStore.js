import { get, writable } from 'svelte/store';
import { loadData, saveData } from '../utils/storage.js';

export const tournaments = writable(loadData('tournaments'));

export function addTournament(tournament) {
  const newTournament = {
    ...tournament,
    id: Date.now(),
    players: []
  };

  tournaments.update(function (currentTournaments) {
    const updatedTournaments = [...currentTournaments, newTournament];
    saveData('tournaments', updatedTournaments);
    return updatedTournaments;
  });
}

export function updateTournament(updatedTournament) {
  tournaments.update(function (currentTournaments) {
    const updatedTournaments = currentTournaments.map(function (tournament) {
      if (tournament.id === updatedTournament.id) {
        return updatedTournament;
      }

      return tournament;
    });

    saveData('tournaments', updatedTournaments);
    return updatedTournaments;
  });
}

export function deleteTournament(id) {
  tournaments.update(function (currentTournaments) {
    const updatedTournaments = currentTournaments.filter(function (tournament) {
      return tournament.id !== id;
    });

    saveData('tournaments', updatedTournaments);
    return updatedTournaments;
  });
}

export function getTournaments() {
  return get(tournaments);
}
