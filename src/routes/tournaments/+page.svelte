<script>
    import { enhance } from "$app/forms";
    import { invalidateAll } from "$app/navigation";
    import { onMount } from "svelte";

    let { data, form } = $props();

    let showForm = $state(false);
    let showAddPlayer = $state(false);
    let editingId = $state(null);
    let selectedTournamentId = $state(null);
    let formData = $state({ name: "", description: "" });
    let allPlayers = $state([]);
    let tournamentPlayers = $state({});

    onMount(async () => {
        await loadAllPlayers();
    });

    async function loadAllPlayers() {
        try {
            const response = await fetch("/api/players");
            if (response.ok) {
                allPlayers = await response.json();
            }
        } catch (error) {
            console.error("Error loading players:", error);
        }
    }

    function resetForm() {
        formData = { name: "", description: "" };
        editingId = null;
        showForm = false;
    }

    function startEdit(tournament) {
        editingId = tournament.id;
        formData = { name: tournament.name, description: tournament.description || "" };
        showForm = true;
    }

    function startAddPlayer(tournamentId) {
        selectedTournamentId = tournamentId;
        showAddPlayer = true;
    }

    async function handleSubmit() {
        await invalidateAll();
        resetForm();
    }

    async function handleDelete(id) {
        if (confirm("Are you sure you want to delete this tournament?")) {
            const fd = new FormData();
            fd.append("id", id);
            await fetch("?/delete", {
                method: "POST",
                body: fd,
            });
            await invalidateAll();
        }
    }

    async function handleAddPlayer(playerId) {
        const fd = new FormData();
        fd.append("tournamentId", selectedTournamentId);
        fd.append("playerId", playerId);
        await fetch("?/addPlayer", {
            method: "POST",
            body: fd,
        });
        await invalidateAll();
        showAddPlayer = false;
    }

    async function handleRemovePlayer(tournamentId, playerId) {
        const fd = new FormData();
        fd.append("tournamentId", tournamentId);
        fd.append("playerId", playerId);
        await fetch("?/removePlayer", {
            method: "POST",
            body: fd,
        });
        await invalidateAll();
    }

    async function handleStart(id) {
        const fd = new FormData();
        fd.append("id", id);
        await fetch("?/start", {
            method: "POST",
            body: fd,
        });
        await invalidateAll();
    }

    async function handleComplete(id) {
        const fd = new FormData();
        fd.append("id", id);
        await fetch("?/complete", {
            method: "POST",
            body: fd,
        });
        await invalidateAll();
    }

    function getStatusColor(status) {
        switch (status) {
            case "draft":
                return "#6c757d";
            case "active":
                return "#28a745";
            case "completed":
                return "#007bff";
            default:
                return "#333";
        }
    }
</script>

<div class="container">
    <h1>Tournaments Management</h1>

    {#if form?.error}
        <div class="error-message">{form.error}</div>
    {/if}

    <button class="btn-primary" onclick={() => { showForm = !showForm; resetForm(); }}>
        {showForm ? "Cancel" : "Create New Tournament"}
    </button>

    {#if showForm}
        <form method="POST" action={editingId ? "?/update" : "?/create"} use:enhance={handleSubmit} class="form">
            {#if editingId}
                <input type="hidden" name="id" value={editingId} />
            {/if}
            <div class="form-group">
                <label for="name">Tournament Name *</label>
                <input
                    type="text"
                    id="name"
                    name="name"
                    bind:value={formData.name}
                    placeholder="Enter tournament name"
                    required
                />
            </div>
            <div class="form-group">
                <label for="description">Description</label>
                <textarea
                    id="description"
                    name="description"
                    bind:value={formData.description}
                    placeholder="Enter tournament description (optional)"
                    rows="4"
                />
            </div>
            <div class="form-actions">
                <button type="submit" class="btn-success">
                    {editingId ? "Update Tournament" : "Create Tournament"}
                </button>
                <button type="button" class="btn-secondary" onclick={resetForm}>
                    Cancel
                </button>
            </div>
        </form>
    {/if}

    {#if showAddPlayer && selectedTournamentId}
        <div class="modal-overlay" onclick={() => { showAddPlayer = false; }}>
            <div class="modal" onclick={(e) => e.stopPropagation()}>
                <h3>Add Players to Tournament</h3>
                <div class="player-list">
                    {#each allPlayers as player}
                        <div class="player-item">
                            <span>{player.name}</span>
                            <button class="btn-small btn-success" onclick={() => handleAddPlayer(player.id)}>
                                Add
                            </button>
                        </div>
                    {/each}
                </div>
                <button class="btn-secondary" onclick={() => { showAddPlayer = false; }}>
                    Close
                </button>
            </div>
        </div>
    {/if}

    {#if data.tournaments && data.tournaments.length > 0}
        <div class="tournaments-grid">
            {#each data.tournaments as tournament (tournament.id)}
                <div class="tournament-card">
                    <div class="card-header" style="border-left: 4px solid {getStatusColor(tournament.status)}">
                        <h3>{tournament.name}</h3>
                        <span class="status" style="background-color: {getStatusColor(tournament.status)}">
                            {tournament.status}
                        </span>
                    </div>
                    <div class="card-body">
                        {#if tournament.description}
                            <p class="description">{tournament.description}</p>
                        {/if}
                        <div class="stats">
                            <div class="stat">
                                <span class="label">Players:</span>
                                <span class="value">{tournament.playerCount}</span>
                            </div>
                            <div class="stat">
                                <span class="label">Matches:</span>
                                <span class="value">{tournament.matchCount}</span>
                            </div>
                        </div>

                        {#if tournament.status === "draft"}
                            <div class="actions">
                                <button class="btn-small btn-secondary" onclick={() => startEdit(tournament)}>
                                    Edit
                                </button>
                                <button class="btn-small btn-success" onclick={() => startAddPlayer(tournament.id)}>
                                    Add Player
                                </button>
                                <button class="btn-small btn-success" onclick={() => handleStart(tournament.id)}>
                                    Start
                                </button>
                                <button class="btn-small btn-danger" onclick={() => handleDelete(tournament.id)}>
                                    Delete
                                </button>
                            </div>
                        {:else}
                            <div class="actions">
                                {#if tournament.status === "active"}
                                    <button class="btn-small btn-success" onclick={() => handleComplete(tournament.id)}>
                                        Complete
                                    </button>
                                {/if}
                                <a href="/matches?tournament={tournament.id}" class="btn-small btn-secondary">
                                    View Matches
                                </a>
                            </div>
                        {/if}
                    </div>
                </div>
            {/each}
        </div>
    {:else}
        <p class="no-data">No tournaments yet. Create your first tournament!</p>
    {/if}
</div>

<style>
    .container {
        max-width: 1200px;
        margin: 0 auto;
        padding: 20px;
    }

    h1 {
        color: #333;
        margin-bottom: 20px;
    }

    h3 {
        margin: 0;
    }

    .error-message {
        background-color: #fee;
        color: #c00;
        padding: 12px;
        border-radius: 4px;
        margin-bottom: 15px;
        border-left: 4px solid #c00;
    }

    .btn-primary {
        background-color: #007bff;
        color: white;
        padding: 10px 15px;
        border: none;
        border-radius: 4px;
        cursor: pointer;
        font-size: 14px;
        margin-bottom: 20px;
    }

    .btn-primary:hover {
        background-color: #0056b3;
    }

    .form {
        background-color: #f9f9f9;
        padding: 20px;
        border-radius: 4px;
        margin-bottom: 20px;
        border: 1px solid #ddd;
    }

    .form-group {
        margin-bottom: 15px;
    }

    .form-group label {
        display: block;
        margin-bottom: 5px;
        font-weight: bold;
        color: #333;
    }

    .form-group input,
    .form-group textarea {
        width: 100%;
        padding: 8px;
        border: 1px solid #ddd;
        border-radius: 4px;
        font-size: 14px;
        font-family: inherit;
    }

    .form-actions {
        display: flex;
        gap: 10px;
    }

    .btn-success,
    .btn-secondary,
    .btn-danger {
        padding: 10px 15px;
        border: none;
        border-radius: 4px;
        cursor: pointer;
        font-size: 14px;
        text-decoration: none;
        display: inline-block;
    }

    .btn-success {
        background-color: #28a745;
        color: white;
    }

    .btn-success:hover {
        background-color: #218838;
    }

    .btn-secondary {
        background-color: #6c757d;
        color: white;
    }

    .btn-secondary:hover {
        background-color: #5a6268;
    }

    .btn-danger {
        background-color: #dc3545;
        color: white;
    }

    .btn-danger:hover {
        background-color: #c82333;
    }

    .btn-small {
        padding: 6px 10px;
        font-size: 12px;
    }

    .tournaments-grid {
        display: grid;
        grid-template-columns: repeat(auto-fill, minmax(350px, 1fr));
        gap: 20px;
    }

    .tournament-card {
        background-color: white;
        border-radius: 4px;
        box-shadow: 0 2px 8px rgba(0, 0, 0, 0.1);
        overflow: hidden;
    }

    .card-header {
        display: flex;
        justify-content: space-between;
        align-items: center;
        padding: 15px;
        background-color: #f9f9f9;
        border-bottom: 1px solid #ddd;
    }

    .status {
        color: white;
        padding: 4px 12px;
        border-radius: 12px;
        font-size: 12px;
        font-weight: bold;
        text-transform: capitalize;
    }

    .card-body {
        padding: 15px;
    }

    .description {
        color: #666;
        font-size: 14px;
        margin-bottom: 15px;
        line-height: 1.5;
    }

    .stats {
        display: flex;
        gap: 20px;
        margin-bottom: 15px;
        padding-bottom: 15px;
        border-bottom: 1px solid #eee;
    }

    .stat {
        display: flex;
        flex-direction: column;
    }

    .stat .label {
        color: #666;
        font-size: 12px;
        font-weight: bold;
    }

    .stat .value {
        color: #333;
        font-size: 18px;
        font-weight: bold;
    }

    .actions {
        display: flex;
        gap: 8px;
        flex-wrap: wrap;
    }

    .modal-overlay {
        position: fixed;
        top: 0;
        left: 0;
        right: 0;
        bottom: 0;
        background-color: rgba(0, 0, 0, 0.5);
        display: flex;
        align-items: center;
        justify-content: center;
        z-index: 1000;
    }

    .modal {
        background-color: white;
        border-radius: 4px;
        padding: 20px;
        max-width: 400px;
        max-height: 80vh;
        overflow-y: auto;
        box-shadow: 0 4px 16px rgba(0, 0, 0, 0.2);
    }

    .player-list {
        max-height: 300px;
        overflow-y: auto;
        margin-bottom: 15px;
        border: 1px solid #ddd;
        border-radius: 4px;
    }

    .player-item {
        display: flex;
        justify-content: space-between;
        align-items: center;
        padding: 10px;
        border-bottom: 1px solid #eee;
    }

    .player-item:last-child {
        border-bottom: none;
    }

    .no-data {
        text-align: center;
        color: #666;
        padding: 30px;
        background-color: #f9f9f9;
        border-radius: 4px;
    }
</style>
