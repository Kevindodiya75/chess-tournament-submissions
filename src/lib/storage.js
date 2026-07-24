const PLAYER_KEY = "players";
const TOURNAMENT_KEY = "tournaments";
const MATCH_KEY = "matches";
const RANKING_KEY = "rankings";




function load(key) {

    const data = localStorage.getItem(key);

    return data ? JSON.parse(data) : [];

}


function save(key, data) {

    localStorage.setItem(
        key,
        JSON.stringify(data)
    );

}






export function getPlayers() {

    return load(PLAYER_KEY);

}



export function addPlayer(player) {

    const players = getPlayers();


    const newPlayer = {

        id: Date.now(),

        name: player.name,

        age: player.age,

        rating: player.rating,

        points: 0

    };


    players.push(newPlayer);


    save(
        PLAYER_KEY,
        players
    );

}



export function updatePlayer(player) {


    let players = getPlayers();


    players = players.map(p =>

        p.id === player.id
        ? player
        : p

    );


    save(
        PLAYER_KEY,
        players
    );


}



export function deletePlayer(id) {


    let players = getPlayers();


    players =
    players.filter(
        p => p.id !== id
    );


    save(
        PLAYER_KEY,
        players
    );


}





export function getTournaments(){

    return load(TOURNAMENT_KEY);

}




export function addTournament(tournament){


    let tournaments = getTournaments();


    const newTournament = {

        id: Date.now(),

        title:tournament.title,

        location:tournament.location,

        date:tournament.date,


        players:[],

        completed:false


    };


    tournaments.push(newTournament);


    save(
        TOURNAMENT_KEY,
        tournaments
    );


}




export function updateTournament(tournament){


    let tournaments = getTournaments();


    tournaments =
    tournaments.map(t =>

        t.id === tournament.id
        ?
        tournament
        :
        t

    );


    save(
        TOURNAMENT_KEY,
        tournaments
    );


}




export function deleteTournament(id){


    let tournaments=getTournaments();


    tournaments =
    tournaments.filter(
        t=>t.id!==id
    );


    save(
        TOURNAMENT_KEY,
        tournaments
    );


}






export function getMatches(){

    return load(MATCH_KEY);

}





export function saveMatch(match){


    let matches=getMatches();


    match.id=Date.now();


    matches.push(match);


    save(
        MATCH_KEY,
        matches
    );


}





export function saveMatches(matches){


    save(
        MATCH_KEY,
        matches
    );


}





export function clearMatches(){


    save(
        MATCH_KEY,
        []
    );


}







export function getRankings(){

    return load(RANKING_KEY);

}




export function saveRankings(rankings){


    save(
        RANKING_KEY,
        rankings
    );


}





export function clearRankings(){


    save(
        RANKING_KEY,
        []
    );


}






export function addPoint(playerId){


    let players=getPlayers();



    players =
    players.map(player=>{


        if(player.id===playerId){


            return {

                ...player,

                points:
                (player.points || 0)+1

            };


        }


        return player;


    });



    save(
        PLAYER_KEY,
        players
    );


}






export function clearDatabase(){


    localStorage.removeItem(
        PLAYER_KEY
    );


    localStorage.removeItem(
        TOURNAMENT_KEY
    );


    localStorage.removeItem(
        MATCH_KEY
    );


    localStorage.removeItem(
        RANKING_KEY
    );


}