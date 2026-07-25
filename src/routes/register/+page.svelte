<script lang="ts">
	let name = "";
	let email = "";
	let password = "";

	async function register() {
		const res = await fetch("/api/auth/register", {
			method: "POST",
			headers: {
				"Content-Type": "application/json"
			},
			body: JSON.stringify({
				name,
				email,
				password
			})
		});

		const data = await res.json();
		alert(data.message);
	}
</script>

<svelte:head>
	<title>Register</title>
</svelte:head>

<div class="min-h-screen flex items-center justify-center bg-gray-100">
	<div class="bg-white shadow-lg rounded-lg p-8 w-96">
		<h1 class="text-3xl font-bold text-center mb-6">
			Register
		</h1>

		<input
			bind:value={name}
			type="text"
			placeholder="Full Name"
			class="w-full border p-3 rounded mb-4"
		/>

		<input
			bind:value={email}
			type="email"
			placeholder="Email"
			class="w-full border p-3 rounded mb-4"
		/>

		<input
			bind:value={password}
			type="password"
			placeholder="Password"
			class="w-full border p-3 rounded mb-6"
		/>

		<button
			on:click={register}
			class="w-full bg-green-600 text-white py-3 rounded hover:bg-green-700"
		>
			Register
		</button>
	</div>
</div>