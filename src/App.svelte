<script>
let playerName ="";
let players = [];
let editingid = null;
let tournamentName = "";
let tournaments = [];
let selectedPlayerIds = [];

function addplayer () {
  if(playerName.trim() ==="") {
    return;
  }  

  if(editingid !==null){
    players= players.map((p) =>
    p.id === editingid ?{...p, name:playerName } :p 
    );
    editingid = null;
  }else{
    players=[...players,{id:Date.now(),name: playerName}];
  }

  playerName="";

}
function deleteplayer(id){
  players = players.filter((p)  =>p.id !==id);
}
function startEdit(player){
  editingid =player.id;
  playerName =player.name;
}
function createTournament(){
  if(tournamentName.trim() === ""){
    return;
  }
  const selectedPlayers = players.filter((p) =>
  selectedPlayerIds.includes(p.id)
);
tournaments =[
  ...tournaments,
  {id:Date.now(), name:tournamentName,players: selectedPlayers},
];
tournamentName ="";
selectedPlayerIds=[];
}


</script>

<h1> Chess Tournament - player Management</h1>

<input bind:value={playerName} placeholder="Enter player name "/>
<button on:click={addplayer}>Add player</button>

<h2> players list</h2>
<ul>
{#each players as player}
<li>
{player.name}
<button on:click={()  =>deleteplayer(player.id)}>Delete</button>
<button on:click={() =>startEdit(player)}>Edit</button>
</li>
{/each}
</ul>
<h2>Create Tournament</h2>
<input bind:value={tournamentName} placeholder="Enter tournament name" />

{#each players as player}
<label>
<input type="checkbox" value={player.id} bind:group={selectedPlayerIds} />
{player.name}
</label>
{/each}

<button on:click={createTournament}>Create Tournament</button>

<h2>Tournaments List</h2>
<ul>
{#each tournaments as tournament}
<li>
<strong>{tournament.name}</strong>
<ul>
{#each tournament.players as p}
<li>{p.name}</li>
{/each}
</ul>
</li>
{/each}
</ul>