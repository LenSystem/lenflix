import admin from 'firebase-admin';

const tmdbToken = process.env.TMDB_READ_ACCESS_TOKEN;
const serviceAccountJson = process.env.FIREBASE_SERVICE_ACCOUNT_JSON;

const missing = [!tmdbToken && 'TMDB_READ_ACCESS_TOKEN', !serviceAccountJson && 'FIREBASE_SERVICE_ACCOUNT_JSON'].filter(Boolean);
if (missing.length) {
  console.error(`Configuración incompleta. Añade estos secretos en GitHub Actions: ${missing.join(', ')}.`);
  console.error('Consulta admin/README.md. No compartas credenciales en el chat.');
  process.exit(1);
}
let serviceAccount;
try {
  serviceAccount = JSON.parse(serviceAccountJson);
} catch {
  console.error('FIREBASE_SERVICE_ACCOUNT_JSON no contiene JSON válido.');
  process.exit(1);
}
if (!serviceAccount.project_id || !serviceAccount.client_email || !serviceAccount.private_key) {
  console.error('FIREBASE_SERVICE_ACCOUNT_JSON no es una cuenta de servicio completa.');
  process.exit(1);
}
admin.initializeApp({ credential: admin.credential.cert(serviceAccount) });
const db = admin.firestore();
const apiBase = 'https://api.themoviedb.org/3';
const imageBase = 'https://image.tmdb.org/t/p/w500';

async function tmdb(path) {
  const response = await fetch(`${apiBase}${path}`, {
    headers: { Authorization: `Bearer ${tmdbToken}`, accept: 'application/json' }
  });
  if (!response.ok) throw new Error(`TMDB ${response.status}: ${path}`);
  return response.json();
}

async function pages(path) {
  const results = [];
  for (let page = 1; page <= 2; page += 1) {
    const data = await tmdb(`${path}${path.includes('?') ? '&' : '?'}page=${page}`);
    results.push(...(data.results || []));
    if (page >= (data.total_pages || 1)) break;
  }
  return results;
}

const [movieGenres, tvGenres, nowPlaying, upcoming, popularMovies, onAir, popularTv] =
  await Promise.all([
    tmdb('/genre/movie/list?language=es-HN'),
    tmdb('/genre/tv/list?language=es-HN'),
    pages('/movie/now_playing?language=es-HN&region=HN'),
    pages('/movie/upcoming?language=es-HN&region=HN'),
    pages('/movie/popular?language=es-HN&region=HN'),
    pages('/tv/on_the_air?language=es-HN'),
    pages('/tv/popular?language=es-HN')
  ]);

const genreNames = {
  movie: new Map((movieGenres.genres || []).map((g) => [g.id, g.name])),
  tv: new Map((tvGenres.genres || []).map((g) => [g.id, g.name]))
};
const unique = new Map();
for (const item of nowPlaying.concat(upcoming, popularMovies)) {
  if (!item.adult && item.id) unique.set(`movie_${item.id}`, { ...item, kind: 'movie' });
}
for (const item of onAir.concat(popularTv)) {
  if (item.id) unique.set(`tv_${item.id}`, { ...item, kind: 'tv' });
}

const entries = [...unique.entries()];
let imported = 0;
let batch = db.batch();
let writes = 0;

for (let offset = 0; offset < entries.length; offset += 1) {
  const group = entries.slice(offset, offset + 400);
  const refs = group.map(([key]) => db.collection('catalog').doc(`tmdb_${key}`));
  const existingDocs = await db.getAll(...refs);

  for (let i = 0; i < group.length; i += 1) {
    const [key, item] = group[i];
    const old = existingDocs[i].exists ? existingDocs[i].data() : {};
    const date = item.release_date || item.first_air_date || '';
    const genre = (item.genre_ids || []).map((id) => genreNames[item.kind].get(id)).filter(Boolean).join(', ');
    const data = {
      source: 'tmdb',
      externalId: item.id,
      type: item.kind === 'tv' ? 'series' : 'movie',
      title: item.title || item.name || 'Sin título',
      description: item.overview || 'Sinopsis no disponible.',
      year: date ? Number(date.slice(0, 4)) : 0,
      duration: old.duration || 'Por definir',
      rating: Number.isFinite(item.vote_average) ? `${item.vote_average.toFixed(1)}/10` : 'Sin clasificación',
      genre: genre || 'Sin género',
      posterUrl: item.poster_path ? `${imageBase}${item.poster_path}` : '',
      backdropUrl: item.backdrop_path ? `https://image.tmdb.org/t/p/w1280${item.backdrop_path}` : '',
      featured: old.featured === true,
      published: existingDocs[i].exists ? old.published === true : true,
      metadataOnly: !old.playbackUrl,
      metadataUpdatedAt: admin.firestore.FieldValue.serverTimestamp()
    };
    if (!existingDocs[i].exists) {
      data.playbackUrl = null;
      data.cast = [];
      data.languages = [];
      data.subtitles = [];
      data.createdAt = admin.firestore.FieldValue.serverTimestamp();
    }
    batch.set(refs[i], data, { merge: true });
    writes += 1;
    imported += 1;
  }
  await batch.commit();
  batch = db.batch();
  writes = 0;
}

console.log(`LenFlix: sincronizados ${imported} títulos de TMDB (películas y series).`);
