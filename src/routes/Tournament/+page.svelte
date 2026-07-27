<script>
    import Tournaments from "$lib/stores/Tournament";
    import users from "$lib/stores/users";
    import Navbar from '$lib/nav-bar.svelte'

    let Name = $state();
    let Participants = $state([]);

    function createTour(){
        Tournaments.update(list => [
            ...list,
            {
                id : Date.now(),
                Name,
                Participants
            }
        ]);
        Name = '';
        Participants = []
    }

    let selectedTour = $state(null);

    function editTour(Tournament){
        selectedTour = { ...Tournament };
    }

    function saveTour() {
        Tournaments.update(list => {
            for(let i=0 ; i < list.length ; i++){
                if(selectedTour.id == list[i].id){
                    list[i] = selectedTour;
                }
            }
            return list;
        });
        selectedTour = null;
    }

    function deleTour(id) {
        Tournaments.update(list => {
            for(let i=0 ; i< list.length ; i++){
                if(id == list[i].id){
                    list.splice(i,1);
                    break;
                }
            }
            return list;
        });
    }

</script>

<Navbar />
<main class="container">
    <div class="add-tournament">
        <h2>Create Tournament</h2>
            <p>Tournament Name: {Name}</p>
            <p>Participants: {Participants} </p>
        
        <input type="text" bind:value={Name} placeholder="Enter Tournament Name">
        <button onclick={createTour} class="btn add">Tournament</button>
        <h3>Available players</h3>
        <div class="details-head">
            <p>Name</p>
            <p>Email</p>
            <p>Age</p>
            <p>Select</p>
        </div>
        {#each $users as user}
                <div class="details">
                    <p>{user.name}</p>
                    <p>{user.email}</p>
                    <p>{user.age}</p>
                    <input bind:group={Participants} value={user.id} type="checkbox">
                </div>
        {/each}
    </div>
    <div class="show-tournament">
    {#if Tournaments }
        {#each $Tournaments as Tournament, index}
            <p>{index+1}. Tournament: {Tournament.Name}</p>
            <p>
            Participants: 
                {#each Tournament.Participants as ParticipantId}
                    {@const user = $users.find(u => u.id === ParticipantId)}
                    { user ? user.name : "Unkonwn"}, 
                {/each}
            </p>
            <button onclick={() => editTour(Tournament)} class="btn edit">Edit</button>
            <button onclick={() => deleTour(Tournament.id)} class="btn delete">Delete</button>
            {#if selectedTour && selectedTour.id == Tournament.id }
                <div class="edit-box">
                    <input bind:value={selectedTour.Name}>
                    {#each $users as user}
                        <div class="details">
                            <p>{user.name}</p>
                            <p>{user.email}</p>
                            <p>{user.age}</p>
                            <input bind:group={selectedTour.Participants} value={user.id} type="checkbox" >
                        </div>
                    {/each}
                    <button onclick={saveTour} class="btn save"> Save</button>
                </div>
            {/if}
        {/each}
    {/if}
    </div>
</main>

<style>
    .container {
        width: 700px;
        margin: 20px auto;
    }
    .details p{
        display: inline-block;
        width: 25%;
        margin: 4px 0;
        color: #555;
    }
    .details-head p{
        display: inline-block;
        width: 24%;
        font-weight: 600;
    }
    .add-tournament,
    .show-tournament{
        background: white;
        padding: 20px;
        border-radius: 10px;
        box-shadow: 0 2px 10px rgba(0, 0, 0, 0.08);
    }
    input {
        width: 20%;
        padding: 10px;
        margin: 8px 0;
        border: 1px solid #ccc;
        border-radius: 6px;
        box-sizing: border-box;
        font-size: 15px;
    }
    .btn {
        padding: 10px 16px;
        border: none;
        border-radius: 6px;
        color: white;
        cursor: pointer;
        font-size: 14px;
        transition: 0.2s;
    }
    .btn:hover{
        opacity: 0.8;
    }
    .add{
        background: #2563eb;
    }
    .edit{
        background: #f59e0b;
    }
    .delete{
        background: rgb(194, 7, 7);
    }
    .save {
        background: #16a34a;
        margin-top: 10px;
    }

</style>