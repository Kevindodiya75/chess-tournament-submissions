
export function shuffle(players) {

    let arr = [...players];

    for (let i = arr.length - 1; i > 0; i--) {

        let j = Math.floor(Math.random() * (i + 1));

        [arr[i], arr[j]] = [arr[j], arr[i]];
    }

    return arr;
}

export function generateMatches(players) {

    const shuffled = shuffle(players);

    const matches = [];

    for (let i = 0; i < shuffled.length; i += 2) {

        const p1 = shuffled[i];
        const p2 = shuffled[i + 1];

        if (!p2)
            break;

        const winner =
            Math.random() < 0.5 ? p1 : p2;

        matches.push({
            player1: p1,
            player2: p2,
            winner
        });
    }

    return matches;
}