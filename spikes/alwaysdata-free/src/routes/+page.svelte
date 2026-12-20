<script lang="ts">
	import { enhance } from '$app/forms';
	import { fromAction } from 'svelte/attachments';
	import type { PageProps } from './$types';

	let { data, form }: PageProps = $props();
</script>

<svelte:head>
	<title>coupain : test alwaysdata</title>
</svelte:head>

<main>
	<h1>Bonjour, c'est coupain (test d'hébergement)</h1>

	<h2>Processus</h2>
	<ul>
		<li>PID : {data.processus.pid}, Node {data.processus.node}</li>
		<li>Démarré le : {data.processus.demarrage}</li>
		<li>En marche depuis : {data.processus.enMarcheDepuisS} s</li>
		<li>Mémoire (RSS) : {data.processus.rssMo} Mo</li>
	</ul>

	<h2>PostgreSQL</h2>
	<ul>
		<li>Version : {data.base.version}</li>
		<li>Aller-retour site → base : <strong>{data.base.allerRetourMs} ms</strong></li>
		<li>Visites enregistrées : {data.visites}</li>
	</ul>

	<h2>Cookie</h2>
	<p>
		{#if data.cookie.nouveau}
			Cookie posé à l'instant ({data.cookie.pose}). Reviens dans 8 jours.
		{:else}
			Cookie posé le {data.cookie.pose}, il y a <strong>{data.cookie.jours} jours</strong>.
		{/if}
	</p>

	<h2>Écriture</h2>
	<form method="POST" {@attach fromAction(enhance)}>
		<button>Écrire une ligne</button>
	</form>
	{#if form?.ecritA}
		<p>Ligne écrite à {form.ecritA}.</p>
	{/if}
</main>

<style>
	main {
		font-family: system-ui, sans-serif;
		max-width: 40rem;
		margin: 1rem auto;
		padding: 0 1rem;
		line-height: 1.5;
	}
	button {
		font-size: 1.1rem;
		padding: 0.5rem 1rem;
	}
</style>
