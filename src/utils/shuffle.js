/**
 * Fisher-Yates shuffle algorithm to randomly shuffle an array in-place.
 * @param {Array} array The array to shuffle
 * @returns {Array} The shuffled array (mutated in-place, but returned for convenience)
 */
export function shuffle(array) {
  let currentIndex = array.length;
  let randomIndex;

  // While there remain elements to shuffle...
  while (currentIndex !== 0) {
    // Pick a remaining element...
    randomIndex = Math.floor(Math.random() * currentIndex);
    currentIndex--;

    // And swap it with the current element.
    [array[currentIndex], array[randomIndex]] = [
      array[randomIndex],
      array[currentIndex]
    ];
  }

  return array;
}
