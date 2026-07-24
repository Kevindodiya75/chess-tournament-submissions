<script>

import {
    getTournaments,
    getPlayers,
    saveMatch,
    clearMatches,
    saveRankings,
    clearRankings
} from "../lib/storage";

import {
    shuffle
} from "../lib/tournament";



let tournaments = getTournaments();

let players = getPlayers();


let selectedTournament = "";

let currentRound = [];

let roundName = "";

let tournamentFinished = false;



function refresh(){

    tournaments = getTournaments();

    players = getPlayers();

}





function getTournamentPlayers(){


    let tournament =
    tournaments.find(
        t => t.id == selectedTournament
    );


    if(!tournament)
        return [];


    return tournament.players.map(id =>

        players.find(
            p=>p.id===id
        )

    );


}





function startTournament(){


    clearMatches();

    clearRankings();


    let tournamentPlayers =
    getTournamentPlayers();



    if(tournamentPlayers.length < 4){

        alert(
            "Minimum 4 players required"
        );

        return;

    }



    tournamentFinished=false;



    currentRound =
    createPairs(
        tournamentPlayers
    );


    roundName="Quarter Final";


}





function createPairs(playerList){


    let shuffled =
    shuffle(playerList);



    let matches=[];


    for(
        let i=0;
        i<shuffled.length;
        i+=2
    ){


        if(!shuffled[i+1])
            break;



        let p1=shuffled[i];

        let p2=shuffled[i+1];



        let winner =
        Math.random()<0.5
        ?
        p1
        :
        p2;




        let match={


            player1:p1,

            player2:p2,

            winner:winner


        };



        saveMatch(match);



        matches.push(match);



    }


    return matches;



}







function nextRound(){



    let winners =
    currentRound.map(
        m=>m.winner
    );



    if(winners.length===1){


        finishTournament(
            winners[0]
        );


        return;

    }




    if(winners.length===2){


        roundName="Final";


    }
    else{


        roundName="Semi Final";


    }



    currentRound =
    createPairs(
        winners
    );




}







function finishTournament(champion){



    tournamentFinished=true;


    let allPlayers =
    getTournamentPlayers();



    let ranking=[];


    ranking.push(champion);




    let remaining =
    allPlayers.filter(
        p=>p.id!==champion.id
    );



    remaining =
    shuffle(remaining);



    ranking.push(
        remaining[0]
    );



    ranking.push(
        remaining[1]
    );



    saveRankings(
        ranking
    );



}







</script>





<div class="container">


<h1>
Tournament Matches
</h1>




<select bind:value={selectedTournament}>


<option value="">
Select Tournament
</option>



{#each tournaments as tournament}


<option value={tournament.id}>

{tournament.title}

</option>


{/each}



</select>





<button
on:click={startTournament}
>

Start Tournament

</button>






{#if roundName}



<h2>
{roundName}
</h2>




{#each currentRound as match}



<div class="match">


<h3>

{match.player1.name}

 VS

{match.player2.name}

</h3>


<p>

Winner :

<b>
{match.winner.name}
</b>


</p>


</div>



{/each}







{#if !tournamentFinished}



<button
on:click={nextRound}
>

Next Round

</button>


{/if}




{/if}






{#if tournamentFinished}


<h2>
Tournament Completed 🎉
</h2>


<p>
Ranking generated successfully.
</p>


{/if}





</div>







<style>


.container{

padding:20px;

}



select{

padding:10px;

margin:10px;

}



button{

padding:10px 20px;

margin:10px;

cursor:pointer;

}



.match{


background:white;

padding:15px;

margin:15px;

border-radius:10px;

box-shadow:0 0 5px gray;


}



</style>