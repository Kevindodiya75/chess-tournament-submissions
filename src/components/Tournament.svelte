<script>

import {
    getPlayers,
    getTournaments,
    addTournament,
    deleteTournament,
    updateTournament
} from "../lib/storage";


let title="";
let location="";
let date="";


let players=getPlayers();

let tournaments=getTournaments();


let editId=null;



function refresh(){

    players=getPlayers();

    tournaments=getTournaments();

}




function createTournament(){


    if(!title || !location || !date){

        alert("Fill all fields");

        return;

    }



    if(editId){


        updateTournament({

            id:editId,

            title,

            location,

            date,

            players:
            tournaments.find(
                t=>t.id===editId
            ).players

        });


        editId=null;


    }

    else{


        addTournament({

            title,

            location,

            date

        });


    }



    title="";

    location="";

    date="";


    refresh();


}






function editTournament(t){


    title=t.title;

    location=t.location;

    date=t.date;


    editId=t.id;


}






function removeTournament(id){


    deleteTournament(id);


    refresh();


}







function togglePlayer(tournament,playerId){


    let updatedPlayers =
    [...tournament.players];



    let index =
    updatedPlayers.indexOf(
        playerId
    );



    if(index===-1){


        updatedPlayers.push(
            playerId
        );


    }
    else{


        updatedPlayers.splice(
            index,
            1
        );


    }





    updateTournament({

        ...tournament,

        players:updatedPlayers

    });



    refresh();


}







function playerName(id){


    let player =
    players.find(
        p=>p.id===id
    );


    return player
    ?
    player.name
    :
    "";

}


</script>





<div class="container">


<h1>
Tournament Management
</h1>




<div class="form">


<input
placeholder="Tournament Name"
bind:value={title}
/>



<input
placeholder="Location"
bind:value={location}
/>




<input
type="date"
bind:value={date}
/>



<button on:click={createTournament}>

{editId ? "Update Tournament" : "Create Tournament"}

</button>



</div>






{#if tournaments.length===0}


<h3>
No Tournament Created
</h3>



{:else}





{#each tournaments as tournament}



<div class="card">


<h2>
{tournament.title}
</h2>


<p>
<b>Location:</b>
{tournament.location}
</p>


<p>
<b>Date:</b>
{tournament.date}
</p>



<p>

<b>
Players Registered:
</b>

{tournament.players.length}

</p>





<h3>
Add Players
</h3>




{#each players as player}



<label>


<input

type="checkbox"

checked={
tournament.players.includes(player.id)
}

on:change={()=>
togglePlayer(
tournament,
player.id
)
}

/>


{player.name}


</label>



<br>



{/each}





<h3>
Selected Players
</h3>



<ul>


{#each tournament.players as id}



<li>

{playerName(id)}

</li>



{/each}



</ul>






<button
on:click={()=>
editTournament(tournament)
}
>

Edit

</button>





<button

class="delete"

on:click={()=>
removeTournament(tournament.id)
}

>

Delete

</button>



</div>




{/each}




{/if}



</div>







<style>


.container{

padding:20px;

}


.form{

margin-bottom:20px;

}



input{

padding:8px;

margin:5px;

}



.card{

background:white;

padding:20px;

margin:20px 0;

border-radius:10px;

box-shadow:0 0 8px #ccc;

}



button{

padding:8px 15px;

margin:5px;

cursor:pointer;

}



.delete{

background:red;

color:white;

}



label{

font-size:16px;

}



</style>