const demarrage = new Date();

/** État du processus Node : sert à voir un redémarrage après une longue absence de visites. */
export function etatProcessus() {
	return {
		pid: process.pid,
		demarrage: demarrage.toISOString(),
		enMarcheDepuisS: Math.round(process.uptime()),
		rssMo: Math.round((process.memoryUsage().rss / 1024 / 1024) * 10) / 10,
		node: process.version
	};
}
