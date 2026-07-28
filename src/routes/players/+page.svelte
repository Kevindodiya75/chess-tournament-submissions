<script lang="ts">
let {
  data,
  form
} = $props();

$effect(() => {
  if (form?.error) {
    alert(form.error);
  }
});

let editingId = $state < number | null > (null);
</script>

<h1>Player Management</h1>

<h2>Add Player</h2>

<form method="POST" action="?/create" class="create-form">
    <input name="name" placeholder="Player Name" required />

    <input type="number" name="age" placeholder="Age" required />

    <input type="number" name="rating" placeholder="Rating" required />

    <button type="submit">Add Player</button>
</form>

<hr />

<h2>Registered Players</h2>

{#if data.players.length === 0}

<p>No players added yet.</p>

{:else}

{#each data.players as player}

<div class="card">

    <div class="row">

        <form
            method="POST"
            action="?/update"
            class="update-form"
            >

            <input
                type="hidden"
                name="id"
                value={player.id}
                />

            <div>
                <span class="field-label">ID</span>
                <p>{player.id}</p>
            </div>

            <div>
                <label for="player-name-{player.id}">Name</label>
                <input
                    id="player-name-{player.id}"
                    name="name"
                    value={player.name}
                    required
                    disabled={editingId !== player.id}
                    />
            </div>

            <div>
                <label for="player-age-{player.id}">Age</label>
                <input
                    id="player-age-{player.id}"
                    type="number"
                    name="age"
                    value={player.age}
                    required
                    disabled={editingId !== player.id}
                    />
            </div>

            <div>
                <label for="player-rating-{player.id}">Rating</label>
                <input
                    id="player-rating-{player.id}"
                    type="number"
                    name="rating"
                    value={player.rating}
                    required
                    disabled={editingId !== player.id}
                    />
            </div>

            <div class="actions">

                {#if editingId === player.id}

                <button type="submit">
                    Save
                </button>

                {:else}

                <button
                    type="button"
                    onclick={() => (editingId = player.id)}
                    >
                    Edit
                </button>

                {/if}

            </div>

        </form>

        {#if editingId !== player.id}
        <form
            method="POST"
            action="?/delete"
            class="delete-form"
            >
            <input
                type="hidden"
                name="id"
                value={player.id}
                />

            <button type="submit">
                Delete
            </button>
        </form>
        {:else}
        <button
            type="button"
            onclick={() => (editingId = null)}
            >
            Cancel
        </button>
        {/if}

    </div>

</div>

{/each}

{/if}

<style>
h1 {
  margin-bottom: 20px;
}

h2 {
  margin: 20px 0 10px;
}

.create-form {
  display: flex;
  gap: 10px;
  flex-wrap: wrap;
  margin-bottom: 20px;
}

.create-form input {
  padding: 8px;
}

.card {
  border: 1px solid #ccc;
  border-radius: 8px;
  padding: 15px;
  margin-bottom: 15px;
}

.row {
  display: flex;
  align-items: flex-end;
  gap: 15px;
}

.update-form {
  display: flex;
  align-items: flex-end;
  gap: 15px;
  flex: 1;
}

.update-form>div {
  display: flex;
  flex-direction: column;
  min-width: 120px;
}

label,
.field-label {
  font-weight: bold;
  margin-bottom: 4px;
}

p {
  margin: 8px 0;
}

.update-form input {
  width: 150px;
  padding: 8px;
  box-sizing: border-box;
}

.actions {
  display: flex;
  gap: 10px;
  margin-left: auto;
}

.delete-form {
  margin: 0;
}

button {
  padding: 8px 14px;
  width: 100px;
  cursor: pointer;
}
</style>
