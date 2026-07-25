<script lang="ts">
	let email = "";
	let password = "";

	async function login() {
		const res = await fetch("/api/auth/login", {
			method: "POST",
			headers: {
				"Content-Type": "application/json"
			},
			body: JSON.stringify({
				email,
				password
			})
		});

		const data = await res.json();
		alert(data.message);

		if (res.ok) {
			window.location.href = "/dashboard";
		}
	}
</script>

<div class="min-h-screen flex items-center justify-center bg-gray-100">
	<div class="bg-white shadow-lg rounded-lg p-8 w-96">
		<h1 class="text-3xl font-bold text-center mb-6">Login</h1>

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
			on:click={login}
			class="w-full bg-blue-600 text-white py-3 rounded hover:bg-blue-700"
		>
			Login
		</button>
	</div>
</div>