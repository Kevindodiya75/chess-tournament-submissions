<script>
let playerName ="";
let players = [];
let editingid = null;
let tournamentName = "";
let tournaments = [];
let selectedPlayerIds = [];
let matches=[];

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
function deleteTournament(id){
  tournament = tournaments.filter((t)  => t.id !==id);
}
function shuffleArray(array){
  const arr=[...array];
  for(let i=arr.length-1;i>0;i--){
    const j=Math.floor(Math.random()*(i+1));
    [arr[i],arr[j]]=[arr[j],arr[i]];
  }
  return arr;
}
 function startMatches(tournament){
  const shuffled =shuffleArray(tournament.players);
  const newMatches=[];
  for(let i=0;i<shuffled.length-1;i+=2){
    const player1=shuffled[i];
    const player2=shuffled[i+1];
    const winner =Math.random()< 0.5 ? player1 : player2;

    newMatches.push({
      id:Date.now()+1,
      tournamentId :tournament.id,
      player1:player1,
      player2:player2,
      winner:winner,
    });
  }
  matches=[...matches,...newMatches];
 }
 function getRankings(){
  const winCounts ={};

  matches.forEach((match) =>{
    const winnerId =match.winner.id;
    if(!winCounts[winnerId]){
      winCounts[winnerId]={player:match.winner,wins:0};
    }
   winCounts [winnerId].wins +=1;
  });
  const rankingArray =Object.values(winCounts);
  rankingArray.sort((a,b) =>b.wins-a.wins);
  return rankingArray;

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
<button on:click={()=>startMatches(tournament)}>start Matches</button>
<button on:click={() => deleteTournament(tournament.id)}>Delete
tournament</button>
</li>
{/each}
</ul>
<h2>match results</h2>
<ul>
{#each matches as match}
<li>
{match.player1.name} vs {match.player2.name}-winner:{match.winner.name}
</li>
{/each}
</ul>
<h2>final rankings</h2>
<ol>
{#each getRankings()as ranking ,index}
<li>
{#if index===0}{/if}
{#if index===1}{/if}
{#if index===2}{/if}
{ranking.player.name}-{ranking.wins}wins
</li>
{/each}
</ol>
