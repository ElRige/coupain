import { defineEnvVars } from '@sveltejs/kit/env';

export const variables = defineEnvVars({
	DATABASE_URL: {
		description:
			'Adresse PostgreSQL, sans mot de passe (ex. postgres://<utilisateur>@postgresql-<compte>.alwaysdata.net:5432/<base>). ' +
			'Le mot de passe vient de PGPASSWORD, lu directement par pg. Optionnel au build.',
		schema: (value) => value || undefined
	}
});
