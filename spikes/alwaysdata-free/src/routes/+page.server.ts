import type { Actions, PageServerLoad } from './$types';
import { ajouterVisite, compterVisites, infoBase } from '#lib/server/db.ts';
import { etatProcessus } from '#lib/server/processus.ts';

const COOKIE = 'coupain_test';
const QUATRE_CENTS_JOURS_S = 400 * 24 * 60 * 60;

export const load: PageServerLoad = async ({ cookies }) => {
	let pose = cookies.get(COOKIE);
	const nouveau = !pose;
	if (!pose) {
		// Posé une seule fois, jamais renouvelé : s'il survit 8 jours, Safari ne le plafonne pas à 7.
		pose = new Date().toISOString();
		cookies.set(COOKIE, pose, {
			path: '/',
			httpOnly: true,
			secure: true,
			sameSite: 'lax',
			maxAge: QUATRE_CENTS_JOURS_S
		});
	}
	await ajouterVisite('page');

	return {
		processus: etatProcessus(),
		base: await infoBase(),
		visites: await compterVisites(),
		cookie: {
			pose,
			nouveau,
			jours: Math.floor((Date.now() - Date.parse(pose)) / 86_400_000)
		}
	};
};

export const actions: Actions = {
	default: async () => {
		await ajouterVisite('formulaire');
		return { ecritA: new Date().toISOString() };
	}
};
