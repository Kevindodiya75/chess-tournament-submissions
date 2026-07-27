<script>
    import users from "$lib/stores/users";
    import Navbar from '$lib/nav-bar.svelte';

    let name = $state();
    let email = $state();
    let age = $state();

    function addUser(){
        users.update(list => [
            ...list,
            {
                id : Date.now(),
                name,
                email,
                age
            }
        ]);
        name = '';
        email = '';
        age = '';
    }

    let selectedUser = $state(null);

    function editUser(user) {
        selectedUser = { ...user }; // copy
    }

    function saveUser() {
        users.update(list => {
            for(let i =0; i < list.length ; i++){
                if(selectedUser.id == list[i].id){
                    list[i] = selectedUser;
                }
            }
        return list;
        });

        selectedUser = null;
    }


    function deleteUser(id){
        users.update(list => {
            for(let i= 0; i< list.length ; i++){
                if(id == list[i].id){
                    list.splice(i, 1);
                    break;
                }
            }
        return list;
        });
    }
</script>


<Navbar />
<main class="container">
    <div class="add-player">
        <h2>Create User</h2>
        <p><strong>Preview:</strong> {name}, {email}, {age}</p>
        <form onsubmit={(e) => { e.preventDefault(); addUser(); }}>
            <input type="text" name="name" bind:value={name} placeholder="Enter Name" required>
            <input type="email" name="email" bind:value={email} placeholder="Enter Email" required>
            <input type="number" bind:value={age} placeholder="Enter age" required>

            <button type="submit" class="btn add">Add User</button>
        </form>
    </div>
    <div class="users">
        <div class="user-card">
        <h2>Available Users</h2>
            <div class="heading">
                <p>Name</p>
                <p>Email</p>
                <p>Age</p>
            </div>
            {#each $users as user}
                <div class="details">
                    <p>{user.name}</p>
                    <p>{user.email}</p>
                    <p>{user.age}</p>
                    <button onclick={() => editUser(user)} class="btn edit"> Edit</button>
                    <button onclick={() => deleteUser(user.id)} class="btn delete"> delete</button>
                </div>
                {#if selectedUser && selectedUser.id == user.id}
                <div class="edit-box">
                    <input bind:value={selectedUser.name} placeholder="Name">

                    <input bind:value={selectedUser.email} placeholder="Email">

                    <input bind:value={selectedUser.age} type="number" placeholder="Age">

                    <button onclick={saveUser} class="btn save"> Save</button>
                </div>
                {/if}
            {/each}
        </div>
    </div>
</main>

<style>
    .container {
        width: 700px;
        margin: 20px auto;
    }
    .add-player,
    .user-card {
        background: white;
        padding: 20px;
        border-radius: 10px;
        box-shadow: 0 2px 10px rgb(0, 0, 0, 0.08);
        margin-bottom: 10px;
    }
    .details{
        margin: 10px;
    }
    .edit-box{
        margin-top: 20px;
        padding: 10px;
        border-top: 1px solid #ddd;
        background: #f8fafc;
        border-radius: 8px;
    }
    input {
        width: 25%;
        padding: 10px;
        margin: 8px 0;
        border: 1px solid #ccc;
        border-radius: 6px;
        box-sizing: border-box;
        font-size: 15px;
    }
    .heading p{
        display: inline-block;
        width: 25%;
        text-decoration: solid;
    }
    .details p{
        display: inline-block;
        width: 25%;
        margin: 4px 0;
        color: #555;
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