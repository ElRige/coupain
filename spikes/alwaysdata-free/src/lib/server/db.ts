import pg from 'pg';
import { DATABASE_URL } from '$app/env/private';

let pret: Promise<pg.Pool> | undefined;

/** Ouvre le pool à la première requête, pas au build. Le mot de passe vient de PGPASSWORD. */
function pool(): Promise<pg.Pool> {
	pret ??= (async () => {
		if (!DATABASE_URL) throw new Error('DATABASE_URL manque : mets-le dans le fichier .env.');
		// alwaysdata autorise 50 connexions par utilisateur : 5 suffisent largement.
		const p = new pg.Pool({ connectionString: DATABASE_URL, max: 5 });
		// Une connexion inactive qui tombe ne doit pas arrêter le processus.
		p.on('error', (e) => console.error('pg :', e.message));
		await p.query(`CREATE TABLE IF NOT EXISTS visite (
			id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
			quand timestamptz NOT NULL DEFAULT now(),
			origine text NOT NULL
		)`);
		return p;
	})().catch((e) => {
		pret = undefined;
		throw e;
	});
	return pret;
}

export async function ajouterVisite(origine: 'page' | 'formulaire'): Promise<void> {
	await (await pool()).query('INSERT INTO visite (origine) VALUES ($1)', [origine]);
}

export async function compterVisites(): Promise<number> {
	const { rows } = await (await pool()).query<{ n: number }>('SELECT count(*)::int AS n FROM visite');
	return rows[0].n;
}

/** Version du serveur et temps d'un aller-retour site → base, en millisecondes. */
export async function infoBase(): Promise<{ version: string; allerRetourMs: number }> {
	const p = await pool();
	const debut = performance.now();
	const { rows } = await p.query<{ version: string }>("SELECT current_setting('server_version') AS version");
	return {
		version: rows[0].version,
		allerRetourMs: Math.round((performance.now() - debut) * 10) / 10
	};
}
