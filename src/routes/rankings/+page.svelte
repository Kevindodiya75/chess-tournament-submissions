<script>
    let { data } = $props();

    let selectedTournament = $state(data.tournamentId || (data.tournaments?.[0]?.id || null));

    function handleTournamentChange(e) {
        const tournamentId = parseInt(e.target.value);
        if (tournamentId) {
            window.location.href = `?tournament=${tournamentId}`;
        }
    }

    function getMedalColor(position) {
        switch (position) {
            case 0:
                return "gold";
            case 1:
                return "silver";
            case 2:
                return "#cd7f32";
            default:
                return "#ddd";
        }
    }

    function getMedalLabel(position) {
        switch (position) {
            case 0:
                return "🥇 1st";
            case 1:
                return "🥈 2nd";
            case 2:
                return "🥉 3rd";
            default:
                return "";
        }
    }
</script>

<div class="container">
    <h1>Tournament Rankings</h1>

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
    </div>

    {#if data.tournament}
        <div class="tournament-header">
            <h2>{data.tournament.name}</h2>
            <span class="status" style="background-color: {getStatusColor(data.tournament.status)}">
                {data.tournament.status}
            </span>
        </div>

        {#if data.topThree && data.topThree.length > 0}
            <div class="podium">
                {#each data.topThree as player, position}
                    <div class="podium-step step-{position}" style="border-color: {getMedalColor(position)}">
                        <div class="medal">{getMedalLabel(position)}</div>
                        <div class="podium-rank">{position + 1}</div>
                        <div class="podium-name">{player.name}</div>
                        <div class="podium-stats">
                            <span class="wins">{player.points} pts</span>
                            <span class="matches">{player.total_matches} matches</span>
                        </div>
                    </div>
                {/each}
            </div>
        {/if}

        {#if data.rankings && data.rankings.length > 0}
            <div class="rankings-section">
                <h3>Full Rankings</h3>
                <table class="rankings-table">
                    <thead>
                        <tr>
                            <th class="rank">#</th>
                            <th class="name">Player Name</th>
                            <th class="wins">Wins</th>
                            <th class="matches">Matches</th>
                            <th class="points">Points</th>
                            <th class="winrate">Win Rate</th>
                        </tr>
                    </thead>
                    <tbody>
                        {#each data.rankings as player, index}
                            <tr class:top-three={index < 3}>
                                <td class="rank">{index + 1}</td>
                                <td class="name">
                                    {#if index < 3}
                                        <span class="medal-icon">{getMedalLabel(index)}</span>
                                    {/if}
                                    {player.name}
                                </td>
                                <td class="wins">{player.wins || 0}</td>
                                <td class="matches">{player.total_matches || 0}</td>
                                <td class="points">{player.points || 0}</td>
                                <td class="winrate">
                                    {player.total_matches > 0 ? ((player.points / player.total_matches) * 100).toFixed(1) : 0}%
                                </td>
                            </tr>
                        {/each}
                    </tbody>
                </table>
            </div>
        {:else}
            <p class="no-data">No matches have been completed yet. Rankings will appear once matches are finished.</p>
        {/if}
    {:else}
        <p class="no-data">Please select a tournament to view rankings.</p>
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

    h3 {
        margin-bottom: 15px;
    }

    .controls {
        margin-bottom: 30px;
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
        max-width: 300px;
    }

    .tournament-header {
        display: flex;
        justify-content: space-between;
        align-items: center;
        padding: 15px;
        background-color: #f9f9f9;
        border-radius: 4px;
        margin-bottom: 30px;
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

    .podium {
        display: flex;
        justify-content: center;
        align-items: flex-end;
        gap: 20px;
        margin-bottom: 40px;
        height: 300px;
    }

    .podium-step {
        display: flex;
        flex-direction: column;
        align-items: center;
        justify-content: flex-end;
        padding: 20px;
        border-radius: 8px 8px 0 0;
        background: linear-gradient(135deg, #f5f5f5 0%, #e8e8e8 100%);
        border: 3px solid;
        text-align: center;
        position: relative;
    }

    .step-0 {
        flex: 1;
        height: 100%;
    }

    .step-1 {
        flex: 0.7;
        height: 65%;
    }

    .step-2 {
        flex: 0.7;
        height: 50%;
    }

    .medal {
        font-size: 32px;
        margin-bottom: 10px;
    }

    .podium-rank {
        font-size: 24px;
        font-weight: bold;
        color: #333;
        margin-bottom: 5px;
    }

    .podium-name {
        font-size: 16px;
        font-weight: bold;
        color: #333;
        margin-bottom: 10px;
        word-break: break-word;
        max-width: 120px;
    }

    .podium-stats {
        display: flex;
        flex-direction: column;
        gap: 4px;
        font-size: 12px;
        color: #666;
    }

    .podium-stats span {
        background-color: rgba(255, 255, 255, 0.7);
        padding: 4px 8px;
        border-radius: 4px;
    }

    .rankings-section {
        background-color: white;
        padding: 20px;
        border-radius: 4px;
        box-shadow: 0 2px 8px rgba(0, 0, 0, 0.1);
    }

    .rankings-table {
        width: 100%;
        border-collapse: collapse;
        margin-top: 15px;
    }

    .rankings-table thead {
        background-color: #333;
        color: white;
    }

    .rankings-table th {
        padding: 12px;
        text-align: left;
        font-weight: bold;
    }

    .rankings-table td {
        padding: 12px;
        border-bottom: 1px solid #ddd;
    }

    .rankings-table tbody tr.top-three {
        background-color: #fffacd;
    }

    .rankings-table tbody tr:hover {
        background-color: #f5f5f5;
    }

    .rankings-table tbody tr.top-three:hover {
        background-color: #fffacd;
    }

    .rank {
        font-weight: bold;
        text-align: center;
    }

    .medal-icon {
        margin-right: 8px;
    }

    .name {
        font-weight: 500;
    }

    .wins,
    .matches,
    .points,
    .winrate {
        text-align: center;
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
