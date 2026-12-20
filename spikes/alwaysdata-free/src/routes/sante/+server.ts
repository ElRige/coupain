import { json } from '@sveltejs/kit';
import type { RequestHandler } from './$types';
import { compterVisites, infoBase } from '#lib/server/db.ts';
import { etatProcessus } from '#lib/server/processus.ts';

/** Pour curl : n'écrit rien et ne pose pas de cookie. */
export const GET: RequestHandler = async () =>
	json({
		...etatProcessus(),
		base: await infoBase(),
		visites: await compterVisites()
	});
