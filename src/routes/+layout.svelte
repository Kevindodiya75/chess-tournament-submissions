<script>
    import { page } from "$app/stores";

    let { children } = $props();
</script>

<nav class="navbar">
    <div class="nav-container">
        <a href="/" class="nav-brand">♞ Chess Tournament</a>
        <ul class="nav-menu">
            <li>
                <a href="/players" class:active={$page.url.pathname === "/players"}>
                    Players
                </a>
            </li>
            <li>
                <a href="/tournaments" class:active={$page.url.pathname === "/tournaments"}>
                    Tournaments
                </a>
            </li>
            <li>
                <a href="/matches" class:active={$page.url.pathname === "/matches"}>
                    Matches
                </a>
            </li>
            <li>
                <a href="/rankings" class:active={$page.url.pathname === "/rankings"}>
                    Rankings
                </a>
            </li>
        </ul>
    </div>
</nav>

<main>
    {@render children()}
</main>

<style>
    :global(body) {
        margin: 0;
        padding: 0;
        font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, "Helvetica Neue", Arial, sans-serif;
        background-color: #f5f5f5;
        color: #333;
    }

    .navbar {
        background-color: #2c3e50;
        padding: 0;
        box-shadow: 0 2px 4px rgba(0, 0, 0, 0.1);
        position: sticky;
        top: 0;
        z-index: 100;
    }

    .nav-container {
        max-width: 1200px;
        margin: 0 auto;
        padding: 0 20px;
        display: flex;
        justify-content: space-between;
        align-items: center;
    }

    .nav-brand {
        color: white;
        font-size: 24px;
        font-weight: bold;
        text-decoration: none;
        padding: 15px 0;
        display: flex;
        align-items: center;
    }

    .nav-brand:hover {
        color: #3498db;
    }

    .nav-menu {
        display: flex;
        list-style: none;
        margin: 0;
        padding: 0;
        gap: 0;
    }

    .nav-menu li {
        margin: 0;
    }

    .nav-menu a {
        color: #ecf0f1;
        text-decoration: none;
        padding: 15px 20px;
        display: block;
        transition: all 0.3s ease;
        border-bottom: 3px solid transparent;
    }

    .nav-menu a:hover {
        background-color: rgba(52, 152, 219, 0.1);
        color: #3498db;
    }

    .nav-menu a.active {
        color: #3498db;
        border-bottom-color: #3498db;
    }

    main {
        min-height: calc(100vh - 60px);
    }
</style>
