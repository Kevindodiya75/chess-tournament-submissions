<script>

import {
getPlayers,
addPlayer,
deletePlayer
} from "../lib/storage";

let name="";
let age="";
let rating="";

let players=getPlayers();

function refresh(){

players=getPlayers();

}

function save(){

if(name==="") return;

addPlayer({

name,

age:Number(age),

rating:Number(rating)

});

name="";
age="";
rating="";

refresh();

}

</script>

<div class="container">

<h1>Players</h1>

<input
placeholder="Name"
bind:value={name}
/>

<input
placeholder="Age"
type="number"
bind:value={age}
/>

<input
placeholder="Rating"
type="number"
bind:value={rating}
/>

<button on:click={save}>
Add Player
</button>

<table>

<tr>

<th>Name</th>

<th>Age</th>

<th>Rating</th>

<th>Delete</th>

</tr>

{#each players as player}

<tr>

<td>{player.name}</td>

<td>{player.age}</td>

<td>{player.rating}</td>

<td>

<button
on:click={()=>{

deletePlayer(player.id);

refresh();

}}
>

Delete

</button>

</td>

</tr>

{/each}

</table>

</div>