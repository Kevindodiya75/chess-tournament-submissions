<script>
let playerName ="";
let players = [];
let editingid = null;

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

</script>

<h1> Chess Tournament - player Management</h1>

<input bind:value={playerName} placeholder="Enter player name "/>
<button on:click={addplayer}>Add player</button>

<h2>players list</h2>
<ul>
{#each players as player}
<li>
{player.name}
<button on:click={()  =>deleteplayer(player.id)}>Delete</button>
<button on:click={() =>startEdit(player)}>Edit</button>
</li>
{/each}
</ul>