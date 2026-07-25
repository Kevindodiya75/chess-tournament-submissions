<script>
    import Results from "$lib/stores/Ranking";
    import Tournaments from "$lib/stores/Tournament";
    import users from "$lib/stores/users";
  import { list } from "postcss";

    function result(Tournament){
        const id = Tournament.id;
        const parti = Tournament.Participants;
        let wins = {}
        for(const id of parti){
            wins[id] = 0
        }
        for(let i = 0 ; i < parti.length ; i++){
            for(let j = i+1 ; j < parti.length ; j++){
                if( Math.random() < 0.5){
                    wins[parti[i]]++;
                } else {
                    wins[parti[j]]++;
                }
            }
        }
        createResult(id,wins);
    }

    function createResult(Id, wins){
        Results.update(list => [
            ...list,
            {
                id : Date.now(),
                Id,
                wins
            }
        ]);
    }
</script>

<main class="container">
    {#each $Tournaments as Tournament}
        <p>{Tournament.Name}</p>
        <button onclick={() => result(Tournament)}>Begin the Tournament</button>
    {/each}
    <div class="result">
    {#if $Results !== "undefined"}
    {#each $Results as result}
        <h2>{result.name}</h2>

        {#each Object.entries(result.wins)
            .sort((a, b) => b[1] - a[1]) as [Id, wins]}
            {@const user = $users.find(u => u.id === Number(Id))}
            <p>{ user ? user.name : "Unkonwn"}, {wins}</p>
        {/each}
    {/each}
        {/if}
    </div>
</main>

<style>

</style>