<script lang="ts">
let {
  data
} = $props();
</script>

<h1>Tournament Management</h1>

<h2>Create Tournament</h2>

<form method="POST" action="?/create">
    <input
        name="title"
        placeholder="Tournament Name"
        required
        />

    <input
        name="location"
        placeholder="Location"
        required
        />

    <input
        type="date"
        name="date"
        required
        />

    <button type="submit">
        Create Tournament
    </button>
</form>

<hr />

<h2>All Tournaments</h2>

<table>
    <thead>
        <tr>
            <th>ID</th>
            <th>Title</th>
            <th>Location</th>
            <th>Date</th>
            <th>Status</th>
            <th>Manage</th>
            <th>Delete</th>
        </tr>
    </thead>

    <tbody>

        {#each data.tournaments as tournament}

        <tr>

            <td>{tournament.id}</td>

            <td>{tournament.title}</td>

            <td>{tournament.location}</td>

            <td>{tournament.date.toISOString().split("T")[0]}</td>

            <td>{tournament.status}</td>

            <td>
                <a href="/tournaments/{tournament.id}">
                    <button type="button">
                        Manage
                    </button>
                </a>
            </td>

            <td>
                <form method="POST" action="?/delete">
                    <input
                        type="hidden"
                        name="id"
                        value={tournament.id}
                        />

                    <button type="submit">
                        Delete
                    </button>
                </form>
            </td>

        </tr>

        {/each}

    </tbody>

</table>

<style>
h1 {
  margin-bottom: 20px;
}

h2 {
  margin: 16px 0 10px;
}

form {
  margin-bottom: 15px;
}

input {
  padding: 6px;
  margin-right: 8px;
}

button {
  padding: 6px 12px;
  cursor: pointer;
}

table {
  width: 100%;
  border-collapse: collapse;
  margin-top: 10px;
}

th,
td {
  border: 1px solid #ccc;
  padding: 10px;
  text-align: center;
}

th {
  background: #f2f2f2;
}
</style>
