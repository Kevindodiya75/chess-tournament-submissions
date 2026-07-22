<script>
    import { enhance } from "$app/forms";
    import { invalidateAll } from "$app/navigation";

    let { data, form } = $props();

    let showForm = $state(false);
    let editingId = $state(null);
    let formData = $state({ name: "", email: "" });

    function resetForm() {
        formData = { name: "", email: "" };
        editingId = null;
        showForm = false;
    }

    function startEdit(player) {
        editingId = player.id;
        formData = { name: player.name, email: player.email || "" };
        showForm = true;
    }

    async function handleSubmit({ formData: fd }) {
        const result = await invalidateAll();
        resetForm();
        return result;
    }

    async function handleDelete(id) {
        if (confirm("Are you sure you want to delete this player?")) {
            const fd = new FormData();
            fd.append("id", id);
            // Submit delete form
            await fetch("?/delete", {
                method: "POST",
                body: fd,
            });
            await invalidateAll();
        }
    }
</script>

<div class="container">
    <h1>Players Management</h1>

    {#if form?.error}
        <div class="error-message">{form.error}</div>
    {/if}

    <button class="btn-primary" onclick={() => { showForm = !showForm; resetForm(); }}>
        {showForm ? "Cancel" : "Add New Player"}
    </button>

    {#if showForm}
        <form method="POST" action={editingId ? "?/update" : "?/create"} use:enhance={handleSubmit} class="form">
            {#if editingId}
                <input type="hidden" name="id" value={editingId} />
            {/if}
            <div class="form-group">
                <label for="name">Player Name *</label>
                <input
                    type="text"
                    id="name"
                    name="name"
                    bind:value={formData.name}
                    placeholder="Enter player name"
                    required
                />
            </div>
            <div class="form-group">
                <label for="email">Email</label>
                <input
                    type="email"
                    id="email"
                    name="email"
                    bind:value={formData.email}
                    placeholder="Enter email (optional)"
                />
            </div>
            <div class="form-actions">
                <button type="submit" class="btn-success">
                    {editingId ? "Update Player" : "Create Player"}
                </button>
                <button type="button" class="btn-secondary" onclick={resetForm}>
                    Cancel
                </button>
            </div>
        </form>
    {/if}

    {#if data.players && data.players.length > 0}
        <table class="table">
            <thead>
                <tr>
                    <th>Name</th>
                    <th>Email</th>
                    <th>ELO Rating</th>
                    <th>Actions</th>
                </tr>
            </thead>
            <tbody>
                {#each data.players as player (player.id)}
                    <tr>
                        <td>{player.name}</td>
                        <td>{player.email || "-"}</td>
                        <td>{player.elo_rating}</td>
                        <td class="actions">
                            <button class="btn-small btn-secondary" onclick={() => startEdit(player)}>
                                Edit
                            </button>
                            <button class="btn-small btn-danger" onclick={() => handleDelete(player.id)}>
                                Delete
                            </button>
                        </td>
                    </tr>
                {/each}
            </tbody>
        </table>
    {:else}
        <p class="no-data">No players yet. Create your first player!</p>
    {/if}
</div>

<style>
    .container {
        max-width: 1000px;
        margin: 0 auto;
        padding: 20px;
    }

    h1 {
        color: #333;
        margin-bottom: 20px;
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

    .form-group input {
        width: 100%;
        padding: 8px;
        border: 1px solid #ddd;
        border-radius: 4px;
        font-size: 14px;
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

    .table {
        width: 100%;
        border-collapse: collapse;
        background-color: white;
        box-shadow: 0 2px 4px rgba(0, 0, 0, 0.1);
    }

    .table thead {
        background-color: #333;
        color: white;
    }

    .table th {
        padding: 12px;
        text-align: left;
        font-weight: bold;
    }

    .table td {
        padding: 12px;
        border-bottom: 1px solid #ddd;
    }

    .table tbody tr:hover {
        background-color: #f5f5f5;
    }

    .actions {
        display: flex;
        gap: 8px;
    }

    .no-data {
        text-align: center;
        color: #666;
        padding: 30px;
        background-color: #f9f9f9;
        border-radius: 4px;
    }
</style>