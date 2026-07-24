import { get, writable } from 'svelte/store';
import { loadData, saveData } from '../utils/storage.js';

export const matches = writable(loadData('matches'));

export function addMatch(match) {
  const newMatch = {
    ...match,
    id: Date.now()
  };

  matches.update(function (currentMatches) {
    const updatedMatches = [...currentMatches, newMatch];
    saveData('matches', updatedMatches);
    return updatedMatches;
  });
}

export function updateMatch(updatedMatch) {
  matches.update(function (currentMatches) {
    const updatedMatches = currentMatches.map(function (match) {
      if (match.id === updatedMatch.id) {
        return updatedMatch;
      }

      return match;
    });

    saveData('matches', updatedMatches);
    return updatedMatches;
  });
}

export function deleteMatch(id) {
  matches.update(function (currentMatches) {
    const updatedMatches = currentMatches.filter(function (match) {
      return match.id !== id;
    });

    saveData('matches', updatedMatches);
    return updatedMatches;
  });
}

export function getMatches() {
  return get(matches);
}
