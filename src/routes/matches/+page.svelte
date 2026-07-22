<script>
    import { enhance } from "$app/forms";
    import { invalidateAll } from "$app/navigation";

    let { data, form } = $props();

    let selectedTournament = $state(data.tournamentId || (data.tournaments?.[0]?.id || null));
    let nextRound = $state(1);

    $effect(() => {
        if (data.tournament) {
            nextRound = Math.max(1, ...(data.matches?.map(m => m.round) || [0])) + 1;
        }
    });

    async function handleTournamentChange(e) {
        const tournamentId = parseInt(e.target.value);
        if (tournamentId) {
            window.location.href = `?tournament=${tournamentId}`;
        }
    }

    async function handleSelectWinner(matchId, winnerId) {
        const fd = new FormData();
        fd.append("matchId", matchId);
        fd.append("winnerId", winnerId);
        await fetch("?/selectWinner", {
            method: "POST",
            body: fd,
        });
        await invalidateAll();
    }

    async function handleRandomWinner(matchId, player1Id, player2Id) {
        const fd = new FormData();
        fd.append("matchId", matchId);
        fd.append("player1Id", player1Id);
        fd.append("player2Id", player2Id);
        const response = await fetch("?/randomWinner", {
            method: "POST",
            body: fd,
        });
        await invalidateAll();
    }

    function groupMatchesByRound(matches) {
        const grouped = {};
        matches?.forEach(match => {
            if (!grouped[match.round]) {
                grouped[match.round] = [];
            }
            grouped[match.round].push(match);
        });
        return Object.entries(grouped).sort((a, b) => parseInt(a[0]) - parseInt(b[0]));
    }

    const matchesByRound = groupMatchesByRound(data.matches);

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
    <h1>Match Management</h1>

    {#if form?.error}
        <div class="error-message">{form.error}</div>
    {/if}

    <div class="controls">
        <div class="select-group">
            <label for="tournament">Select Tournament</label>
            <select
                id="tournament"
                value={selectedTournament || ""}
                onchange={handleTournamentChange}
            >
                <option value="">-- Choose a tournament --</option>
                {#each data.tournaments as tournament (tournament.id)}
                    <option value={tournament.id}>{tournament.name}</option>
                {/each}
            </select>
        </div>

        {#if data.tournament && data.tournament.status === "active"}
            <form method="POST" action="?/generateMatches" use:enhance class="form-inline">
                <input type="hidden" name="tournamentId" value={data.tournament.id} />
                <input type="hidden" name="round" value={nextRound} />
                <button type="submit" class="btn-success">
                    Generate Round {nextRound} Matches
                </button>
            </form>
        {/if}
    </div>

    {#if data.tournament}
        <div class="tournament-info">
            <h2>{data.tournament.name}</h2>
            <span class="status" style="background-color: {getStatusColor(data.tournament.status)}">
                {data.tournament.status}
            </span>
        </div>

        {#if matchesByRound.length > 0}
            {#each matchesByRound as [round, roundMatches]}
                <div class="round-section">
                    <h3>Round {round}</h3>
                    <div class="matches-list">
                        {#each roundMatches as match (match.id)}
                            <div class="match-card" class:completed={match.winner_id}>
                                <div class="match-content">
                                    <div class="player" class:winner={match.winner_id === match.player1_id}>
                                        <span class="name">{match.player1_name}</span>
                                        {#if match.winner_id === match.player1_id}
                                            <span class="winner-badge">WINNER</span>
                                        {/if}
                                    </div>
                                    <div class="vs">VS</div>
                                    <div class="player" class:winner={match.winner_id === match.player2_id}>
                                        <span class="name">{match.player2_name}</span>
                                        {#if match.winner_id === match.player2_id}
                                            <span class="winner-badge">WINNER</span>
                                        {/if}
                                    </div>
                                </div>

                                {#if !match.winner_id && data.tournament.status === "active"}
                                    <div class="match-actions">
                                        <button
                                            class="btn-small btn-success"
                                            onclick={() => handleSelectWinner(match.id, match.player1_id)}
                                        >
                                            {match.player1_name} Wins
                                        </button>
                                        <button
                                            class="btn-small btn-primary"
                                            onclick={() => handleRandomWinner(match.id, match.player1_id, match.player2_id)}
                                        >
                                            Random
                                        </button>
                                        <button
                                            class="btn-small btn-success"
                                            onclick={() => handleSelectWinner(match.id, match.player2_id)}
                                        >
                                            {match.player2_name} Wins
                                        </button>
                                    </div>
                                {/if}
                            </div>
                        {/each}
                    </div>
                </div>
            {/each}
        {:else if data.tournament}
            <p class="no-data">No matches yet. Generate matches to start the tournament!</p>
        {/if}
    {:else}
        <p class="no-data">Please select a tournament to view and manage matches.</p>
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

    h2,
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

    .controls {
        display: flex;
        gap: 15px;
        margin-bottom: 20px;
        flex-wrap: wrap;
        align-items: flex-end;
    }

    .select-group {
        display: flex;
        flex-direction: column;
    }

    .select-group label {
        margin-bottom: 5px;
        font-weight: bold;
        color: #333;
        font-size: 14px;
    }

    .select-group select {
        padding: 8px;
        border: 1px solid #ddd;
        border-radius: 4px;
        font-size: 14px;
        min-width: 250px;
    }

    .form-inline {
        display: flex;
        gap: 10px;
    }

    .btn-success,
    .btn-primary {
        padding: 10px 15px;
        border: none;
        border-radius: 4px;
        cursor: pointer;
        font-size: 14px;
        color: white;
    }

    .btn-success {
        background-color: #28a745;
    }

    .btn-success:hover {
        background-color: #218838;
    }

    .btn-primary {
        background-color: #007bff;
    }

    .btn-primary:hover {
        background-color: #0056b3;
    }

    .btn-small {
        padding: 6px 10px;
        font-size: 12px;
        border: none;
        border-radius: 4px;
        cursor: pointer;
        color: white;
    }

    .tournament-info {
        display: flex;
        justify-content: space-between;
        align-items: center;
        padding: 15px;
        background-color: #f9f9f9;
        border-radius: 4px;
        margin-bottom: 20px;
        border: 1px solid #ddd;
    }

    .status {
        color: white;
        padding: 6px 14px;
        border-radius: 12px;
        font-size: 12px;
        font-weight: bold;
        text-transform: capitalize;
    }

    .round-section {
        margin-bottom: 30px;
    }

    .round-section h3 {
        padding: 10px;
        background-color: #333;
        color: white;
        border-radius: 4px;
        margin-bottom: 15px;
    }

    .matches-list {
        display: flex;
        flex-direction: column;
        gap: 15px;
    }

    .match-card {
        background-color: white;
        border: 2px solid #ddd;
        border-radius: 4px;
        padding: 15px;
        transition: all 0.3s ease;
    }

    .match-card.completed {
        background-color: #f0f8ff;
        border-color: #007bff;
    }

    .match-card:hover {
        box-shadow: 0 4px 8px rgba(0, 0, 0, 0.1);
    }

    .match-content {
        display: flex;
        align-items: center;
        justify-content: space-between;
        margin-bottom: 15px;
    }

    .player {
        flex: 1;
        display: flex;
        flex-direction: column;
        align-items: center;
        gap: 8px;
    }

    .player.winner {
        font-weight: bold;
        color: #28a745;
    }

    .player .name {
        font-size: 16px;
        font-weight: 600;
    }

    .winner-badge {
        background-color: #28a745;
        color: white;
        padding: 4px 12px;
        border-radius: 12px;
        font-size: 11px;
        font-weight: bold;
        text-transform: uppercase;
    }

    .vs {
        padding: 0 15px;
        font-weight: bold;
        color: #666;
        font-size: 14px;
    }

    .match-actions {
        display: flex;
        gap: 8px;
        justify-content: center;
        flex-wrap: wrap;
    }

    .match-actions .btn-small {
        flex: 1;
        min-width: 100px;
    }

    .btn-small.btn-success {
        background-color: #28a745;
    }

    .btn-small.btn-success:hover {
        background-color: #218838;
    }

    .btn-small.btn-primary {
        background-color: #007bff;
    }

    .btn-small.btn-primary:hover {
        background-color: #0056b3;
    }

    .no-data {
        text-align: center;
        color: #666;
        padding: 30px;
        background-color: #f9f9f9;
        border-radius: 4px;
        border: 1px solid #ddd;
    }
</style>
