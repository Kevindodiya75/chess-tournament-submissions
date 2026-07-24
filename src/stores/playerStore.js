import { get, writable } from 'svelte/store';
import { loadData, saveData } from '../utils/storage.js';

export const players = writable(loadData('players'));

export function addPlayer(player) {
  const newPlayer = {
    ...player,
    id: Date.now()
  };

  players.update(function (currentPlayers) {
    const updatedPlayers = [...currentPlayers, newPlayer];
    saveData('players', updatedPlayers);
    return updatedPlayers;
  });
}

export function updatePlayer(updatedPlayer) {
  players.update(function (currentPlayers) {
    const updatedPlayers = currentPlayers.map(function (player) {
      if (player.id === updatedPlayer.id) {
        return updatedPlayer;
      }

      return player;
    });

    saveData('players', updatedPlayers);
    return updatedPlayers;
  });
}

export function deletePlayer(id) {
  players.update(function (currentPlayers) {
    const updatedPlayers = currentPlayers.filter(function (player) {
      return player.id !== id;
    });

    saveData('players', updatedPlayers);
    return updatedPlayers;
  });
}

export function getPlayers() {
  return get(players);
}
