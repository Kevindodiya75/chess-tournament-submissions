<script>
    const name = 'svelt';
    let count = $state(0);
    function increment() {
        count+=1;
    }
    function decrement() {
        count -=1;
    }
</script>

<main>
    <h2>counter {name}</h2>
    <div class="count">{count}</div>
    <div> <button class="inc" on:click={increment}>increment</button></div>
    <div> <button class="dec" on:click={decrement}>decrement</button></div>
</main>