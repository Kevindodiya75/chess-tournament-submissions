<script>
    import Results from "$lib/stores/Results";
    import Tournaments from "$lib/stores/Tournament";
    import users from "$lib/stores/users";
    import Ranks from "$lib/stores/ranking";
    import Navbar from '$lib/nav-bar.svelte';
    import { get } from 'svelte/store';


    // matching logic
    function Match(a,b){
        let win;
        if(Math.random() < 0.5){
            win = a;
        } else{
            win = b;
        }
        return win;
    }

    function shuffle(array) {
        for (let i = array.length - 1; i > 0; i--) {
            const j = Math.floor(Math.random() * (i + 1));
            [array[i], array[j]] = [array[j], array[i]];
        }
        return array;
    }

    // paring logic
    function Work(Tournament){
        const results = get(Results);

        const exists = results.some(result => result.Id === Tournament.id);

        if (exists) {
            console.log("Result already exists");
            return;
        }

        let Totalrounds = {};
        let arr = Tournament.Participants;
        let temp = [];
        let count = 0
        if (arr.length < 2){
            console.log("Too Few Patricipants.");
            return
        }
        if (arr.length == 2){
            let result = Match(arr[0],arr[1])
            let second = arr[0] === result ? arr[1] : arr[0]
            let rank = [
                result,
                second
            ]
            createRanks(Tournament.id, rank);
            createResult(Tournament.id,{0:[arr[0],arr[1],result]});
            return
        }
        while (arr.length > 1){
            temp = []
            arr = shuffle(arr);
            if(arr.length%2 == 0){
                let round = [];
                for(let i=0 ; i< (arr.length ) ; i+=2){
                    let result = Match(arr[i],arr[i+1]);
                    temp.push(result);
                    round.push([arr[i], arr[i+1], result]);
                }
                Totalrounds[count] = round;
                arr = temp;
            } else {
                let round = [];
                let i =0;
                let result;
                for (i=0 ; i < (arr.length - 1); i+=2){
                    result = Match(arr[i],arr[i+1]);
                    temp.push(result);
                    round.push([arr[i],arr[i+1],result]);
                }
                if (arr[i-1] != result){
                    result = Match(arr[i],arr[i-1]);
                    temp.push(result);
                    round.push([arr[i],arr[i-1],result]);
                }else{
                    result = Match(arr[i],arr[i-2]);
                    temp.push(result);
                    round.push([arr[i],arr[i-2],result]);
                }
                Totalrounds[count]=round;
                arr = temp;
            }
            count++;
        }
        let final = Totalrounds[count-1][0];
        let Semifinal = Totalrounds[count-2];

        const first = final[2];
        const second = final[0] === first ? final[1] : final[0];
        let thirdfourth = [];
        for(const match of Semifinal){
            let temp = match[0] === match[2] ? match[1] : match[0];
            thirdfourth.push(temp)
        }
        let rank = []
        if(first == thirdfourth[0]){
            rank = [
                first,
                second,
                thirdfourth[1],
            ]
        }else if(first == thirdfourth[1]){
            rank = [
                first,
                second,
                thirdfourth[0],
            ]
        }else if(second == thirdfourth[0]){
            rank = [
                first,
                second,
                thirdfourth[1],
            ]
        }else if(second == thirdfourth[1]){
            rank = [
                first,
                second,
                thirdfourth[0],
            ]
        }else{
            rank = [
                first,
                second,
                thirdfourth[0],
                thirdfourth[1]
            ]
        }
        createRanks(Tournament.id, rank);
        createResult(Tournament.id,Totalrounds);
    }

    function createRanks(Id, Rank){
            Ranks.update(list =>[
            ...list,
            {
                id : Date.now(),
                Id,
                Rank
            }
        ]);
    }

    function createResult(Id, wins){

        Results.update(list =>[
            ...list,
            {
                id : Date.now(),
                Id,
                wins
            }
        ]);
    }
    function deleteRankResult(Rd,Red){
        Results.update(list => 
            list.filter(item => item.Id !== Rd)
        );
        Ranks.update(list => 
            list.filter(item => item.Id !== Red)
        );
    }

</script>

<Navbar />
<main class="container">
    {#each $Tournaments as Tournament, index}
        <h2>Tournaments</h2>
        <p>{index + 1}. {Tournament.Name}</p>
        <button onclick={() => Work(Tournament)}>Begin the Tournament</button>
    {/each}
    <div class="result">
    {#if $Results.length > 0 }
    <h1>Results</h1>
    {#each $Results as result}
            {@const Tournament = $Tournaments.find(u => u.id === result.Id)}
        <h2>    {Tournament ? Tournament.Name : "Unknown"}
        </h2>

        {#each Object.entries(result.wins) as [round, Matchs]}
            <p>Round No: {Number(round) +1}</p>
            {#each Matchs as [player1, player2, winner]}
                {@const p1 = $users.find(u => u.id === player1)}
                {@const p2 = $users.find(u => u.id === player2)}
                {@const w = $users.find(u => u.id === winner)}
                <p>{p1?.name} vs {p2?.name} → Winner: {w?.name}</p>
            {/each}
        {/each}
    {/each}
    {:else}
            <p>No Result declared yet of any Tournaments.</p>
        {/if}
    </div>
    <div class="rank">
    <h2>Ranks of Tournaments</h2>
    {#if $Ranks.length > 0}
        {#each $Ranks as rank}
            {@const T = $Tournaments.find(u => u.id === Number(rank.Id))}
                <h2>{T?.Name}</h2>
                {#each rank.Rank as Rank, index}
                    {@const user = $users.find(u => u.id === Number(Rank))}
                <h3>{index+1} - {user?.name}</h3>
                {/each}
            <button onclick={() => deleteRankResult(result.Id,result.Id)} class="btn delete">Delete the Result</button>
        {/each}
        {/if}
    </div>
</main>

<style>
    .container {
    max-width: 1200px;
    margin: 2rem auto;
    padding: 1.5rem;
    display: flex;
    flex-direction: column;
    gap: 2rem;
    font-family: Arial, Helvetica, sans-serif;
}

.container > p {
    font-size: 1.3rem;
    font-weight: bold;
    margin-bottom: 0.5rem;
}

button {
    padding: 10px 18px;
    border: none;
    border-radius: 8px;
    background: #2563eb;
    color: white;
    font-size: 0.95rem;
    font-weight: 600;
    cursor: pointer;
    transition: 0.3s ease;
    margin: 0.5rem 0 1rem;
}

button:hover {
    background: #1d4ed8;
    transform: translateY(-2px);
}

.result,
.rank {
    background: #ffffff;
    border-radius: 12px;
    padding: 1.5rem;
    box-shadow: 0 4px 12px rgba(0, 0, 0, 0.08);
}

.rank h2 {
    margin-bottom: 1rem;
    color: #1e3a8a;
    border-bottom: 2px solid #e5e7eb;
    padding-bottom: 0.5rem;
}

.result p {
    margin: 0.4rem 0;
    padding: 0.45rem 0.7rem;
    background: #f8fafc;
    border-left: 4px solid #2563eb;
    border-radius: 6px;
}

.rank h3 {
    margin: 0.5rem 0;
    padding: 0.6rem;
    background: #f9fafb;
    border-radius: 6px;
    font-weight: 500;
}

.rank h3:nth-child(2) {
    border-left: 5px solid gold;
}

.rank h3:nth-child(3) {
    border-left: 5px solid silver;
}

.rank h3:nth-child(4) {
    border-left: 5px solid #cd7f32;
}

.rank button {
    margin-top: 1rem;
    background: #dc2626;
}

.rank button:hover {
    background: #b91c1c;
}

@media (max-width: 768px) {
    .container {
        padding: 1rem;
    }

    .result,
    .rank {
        padding: 1rem;
    }

    button {
        width: 100%;
    }
}
</style>