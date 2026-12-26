import { initializeApp } from 'https://www.gstatic.com/firebasejs/11.1.0/firebase-app.js';
import { getAuth, onAuthStateChanged, signInWithEmailAndPassword, signOut } from 'https://www.gstatic.com/firebasejs/11.1.0/firebase-auth.js';
import { getFirestore, collection, getDocs, addDoc, doc, setDoc, updateDoc, deleteDoc, serverTimestamp } from 'https://www.gstatic.com/firebasejs/11.1.0/firebase-firestore.js';
import { getStorage, ref, uploadBytes, getDownloadURL } from 'https://www.gstatic.com/firebasejs/11.1.0/firebase-storage.js';
import { firebaseConfig } from './firebase-config.js';

const $ = (id) => document.getElementById(id);
const setup = $('setup-warning');
const loginView = $('login-view');
const deniedView = $('denied-view');
const dashboard = $('dashboard');
const logout = $('logout');
let auth, db, storage, currentUser = null, catalog = [], editingId = null;
let sources = [], primaryIndex = 0;

const configured = firebaseConfig && firebaseConfig.apiKey && firebaseConfig.apiKey !== 'REEMPLAZAR';
if (!configured) {
  setup.classList.remove('hidden');
  loginView.classList.add('hidden');
  setup.textContent = 'Completa admin/firebase-config.js con la configuración web de tu proyecto Firebase. Consulta admin/README.md.';
} else {
  const app = initializeApp(firebaseConfig);
  auth = getAuth(app);
  db = getFirestore(app);
  storage = getStorage(app);
  onAuthStateChanged(auth, async (user) => {
    currentUser = user;
    hideAll();
    if (!user) {
      loginView.classList.remove('hidden');
      logout.classList.add('hidden');
      return;
    }
    const token = await user.getIdTokenResult(true);
    if (token.claims.admin !== true) {
      deniedView.classList.remove('hidden');
      logout.classList.remove('hidden');
      return;
    }
    dashboard.classList.remove('hidden');
    logout.classList.remove('hidden');
    await loadCatalog();
  });
}

function hideAll() {
  loginView.classList.add('hidden');
  deniedView.classList.add('hidden');
  dashboard.classList.add('hidden');
}

$('login-form').addEventListener('submit', async (event) => {
  event.preventDefault();
  $('login-error').textContent = '';
  try {
    await signInWithEmailAndPassword(auth, $('email').value.trim(), $('password').value);
  } catch (error) {
    $('login-error').textContent = error.message || 'No se pudo iniciar sesión.';
  }
});
logout.addEventListener('click', () => signOut(auth));
$('new-item').addEventListener('click', resetForm);
$('reset-form').addEventListener('click', resetForm);
$('type').addEventListener('change', () => $('episodes-box').classList.toggle('hidden', $('type').value !== 'series'));
$('filter').addEventListener('input', renderCatalog);
$('content-form').addEventListener('submit', saveContent);
$('save-episode').addEventListener('click', saveEpisode);
$('add-source').addEventListener('click', () => { sources.push({ name: '', url: '', active: true }); renderSources(); });
renderSources();

async function loadCatalog() {
  $('catalog-list').innerHTML = '<p class="muted">Cargando catálogo…</p>';
  const snapshot = await getDocs(collection(db, 'catalog'));
  catalog = snapshot.docs.map((item) => ({ id: item.id, ...item.data() }));
  renderCatalog();
}

function renderCatalog() {
  const q = $('filter').value.trim().toLowerCase();
  const rows = catalog.filter((item) =>
    (item.title || '').toLowerCase().includes(q) || (item.genre || '').toLowerCase().includes(q));
  $('catalog-list').innerHTML = rows.length ? '' : '<p class="muted">No hay títulos en el catálogo.</p>';
  rows.forEach((item) => {
    const row = document.createElement('article');
    row.className = 'item';
    const img = document.createElement('img');
    img.src = item.posterUrl || '';
    img.alt = '';
    const details = document.createElement('div');
    const title = document.createElement('strong');
    title.textContent = item.title || 'Sin título';
    const meta = document.createElement('small');
    meta.textContent = `${item.type === 'series' ? 'Serie' : 'Película'} · ${item.genre || 'Sin género'} · ${item.published ? 'Publicada' : 'Borrador'}`;
    details.append(title, meta);
    const actions = document.createElement('div');
    actions.className = 'item-actions';
    const edit = document.createElement('button');
    edit.className = 'secondary';
    edit.textContent = 'Editar';
    edit.addEventListener('click', () => editContent(item));
    const remove = document.createElement('button');
    remove.className = 'ghost';
    remove.textContent = 'Eliminar';
    remove.addEventListener('click', () => removeContent(item));
    actions.append(edit, remove);
    row.append(img, details, actions);
    $('catalog-list').append(row);
  });
}

function resetForm() {
  editingId = null;
  $('content-form').reset();
  $('content-id').value = '';
  $('form-title').textContent = 'Nuevo contenido';
  $('published').checked = true;
  $('episodes-box').classList.add('hidden');
  $('form-message').textContent = '';
  $('episode-list').innerHTML = '';
  sources = [];
  primaryIndex = 0;
  renderSources();
}

function editContent(item) {
  editingId = item.id;
  $('form-title').textContent = 'Editar contenido';
  $('content-id').value = item.id;
  $('type').value = item.type || 'movie';
  $('title').value = item.title || '';
  $('description').value = item.description || '';
  $('year').value = item.year || '';
  $('duration').value = item.duration || '';
  $('rating').value = item.rating || '';
  $('genre').value = item.genre || '';
  $('cast').value = (item.cast || []).join(', ');
  $('languages').value = (item.languages || []).join(', ');
  $('subtitles').value = (item.subtitles || []).join(', ');
  sources = (item.sources || []).map((source) => ({ ...source }));
  if (!sources.length && item.playbackUrl) sources = [{ name: 'Principal', url: item.playbackUrl, active: true }];
  primaryIndex = Math.max(0, sources.findIndex((source) => source.url === item.playbackUrl));
  renderSources();
  $('poster-url').value = item.posterUrl || '';
  $('backdrop-url').value = item.backdropUrl || '';
  $('featured').checked = item.featured === true;
  $('published').checked = item.published === true;
  $('episodes-box').classList.toggle('hidden', item.type !== 'series');
  if (item.type === 'series') loadEpisodes(item.id);
  window.scrollTo({ top: 0, behavior: 'smooth' });
}

async function uploadIfSelected(inputId, folder, fallback) {
  const file = $(inputId).files[0];
  if (!file) return fallback;
  const safeName = file.name.replace(/[^a-zA-Z0-9._-]/g, '_');
  const fileRef = ref(storage, `catalog/${editingId || 'new'}-${Date.now()}/${folder}-${safeName}`);
  await uploadBytes(fileRef, file, { contentType: file.type });
  return getDownloadURL(fileRef);
}

async function saveContent(event) {
  event.preventDefault();
  $('form-message').textContent = 'Guardando…';
  try {
    const data = {
      type: $('type').value,
      title: $('title').value.trim(),
      description: $('description').value.trim(),
      year: Number($('year').value) || null,
      duration: $('duration').value.trim(),
      rating: $('rating').value.trim(),
      genre: $('genre').value.trim(),
      cast: splitList($('cast').value),
      languages: splitList($('languages').value),
      subtitles: splitList($('subtitles').value),
      ...sourceData(),
      posterUrl: $('poster-url').value.trim(),
      backdropUrl: $('backdrop-url').value.trim(),
      featured: $('featured').checked,
      published: $('published').checked,
      updatedAt: serverTimestamp(),
      updatedBy: currentUser.uid
    };
    data.posterUrl = await uploadIfSelected('poster-file', 'poster', data.posterUrl);
    data.backdropUrl = await uploadIfSelected('backdrop-file', 'backdrop', data.backdropUrl);
    if (editingId) {
      await updateDoc(doc(db, 'catalog', editingId), data);
    } else {
      data.createdAt = serverTimestamp();
      data.createdBy = currentUser.uid;
      const created = await addDoc(collection(db, 'catalog'), data);
      editingId = created.id;
    }
    $('form-message').textContent = 'Contenido guardado correctamente.';
    await loadCatalog();
  } catch (error) {
    $('form-message').textContent = error.message || 'No se pudo guardar. Revisa permisos y conexión.';
  }
}

function splitList(value) {
  return value.split(',').map((part) => part.trim()).filter(Boolean);
}

async function removeContent(item) {
  if (!confirm(`¿Eliminar "${item.title}" del catálogo? Esta acción no se puede deshacer.`)) return;
  try {
    if (item.type === 'series') {
      const seasons = await getDocs(collection(db, 'catalog', item.id, 'seasons'));
      for (const season of seasons.docs) {
        const episodes = await getDocs(collection(db, 'catalog', item.id, 'seasons', season.id, 'episodes'));
        for (const episode of episodes.docs) await deleteDoc(episode.ref);
        await deleteDoc(season.ref);
      }
    }
    await deleteDoc(doc(db, 'catalog', item.id));
    await loadCatalog();
    if (editingId === item.id) resetForm();
  } catch (error) {
    alert(error.message || 'No se pudo eliminar el título.');
  }
}

async function saveEpisode() {
  if (!editingId) {
    $('form-message').textContent = 'Guarda primero la serie y luego agrega sus episodios.';
    return;
  }
  const season = Number($('season-number').value);
  const episode = Number($('episode-number').value);
  if (!season || !episode || !$('episode-title').value.trim()) {
    $('episode-list').textContent = 'Indica temporada, número y nombre del episodio.';
    return;
  }
  try {
    const seasonRef = doc(db, 'catalog', editingId, 'seasons', String(season));
    await setDoc(seasonRef, { number: season, updatedAt: serverTimestamp() }, { merge: true });
    await setDoc(doc(seasonRef, 'episodes', String(episode)), {
      number: episode,
      title: $('episode-title').value.trim(),
      description: $('episode-description').value.trim(),
      duration: $('episode-duration').value.trim(),
      playbackUrl: $('episode-playback').value.trim() || null,
      imageUrl: $('episode-image').value.trim(),
      updatedAt: serverTimestamp()
    }, { merge: true });
    await loadEpisodes(editingId);
    $('episode-list').insertAdjacentHTML('afterbegin', '<p class="muted">Episodio guardado.</p>');
  } catch (error) {
    $('episode-list').textContent = error.message || 'No se pudo guardar el episodio.';
  }
}

async function loadEpisodes(contentId) {
  const seasons = await getDocs(collection(db, 'catalog', contentId, 'seasons'));
  $('episode-list').innerHTML = '';
  for (const season of seasons.docs) {
    const episodes = await getDocs(collection(db, 'catalog', contentId, 'seasons', season.id, 'episodes'));
    const section = document.createElement('div');
    section.className = 'episode';
    const heading = document.createElement('strong');
    heading.textContent = `Temporada ${season.id}`;
    section.append(heading);
    episodes.docs.sort((a, b) => (a.data().number || 0) - (b.data().number || 0)).forEach((ep) => {
      const p = document.createElement('p');
      p.textContent = `E${ep.data().number}: ${ep.data().title}`;
      section.append(p);
    });
    $('episode-list').append(section);
  }
}

function sourceData() {
  const filled = sources.filter((source) => source.url.trim());
  const primary = filled.includes(sources[primaryIndex]) && sources[primaryIndex].active !== false
    ? sources[primaryIndex]
    : filled.find((source) => source.active !== false);
  if (filled.some((source) => !source.url.trim().startsWith('https://'))) {
    throw new Error('Todas las fuentes deben empezar con https://');
  }
  return {
    playbackUrl: primary ? primary.url.trim() : null,
    metadataOnly: !primary,
    sources: filled.map((source) => ({ ...source, url: source.url.trim(), type: sourceType(source.url) }))
  };
}

function sourceType(url) {
  return url.split('?')[0].toLowerCase().endsWith('.m3u8') ? 'hls' : 'mp4';
}

function testSource(url) {
  return new Promise((resolve) => {
    const video = document.createElement('video');
    if (sourceType(url) === 'hls' && !video.canPlayType('application/vnd.apple.mpegurl')) {
      fetch(url).then((response) => response.text())
        .then((text) => resolve(text.startsWith('#EXTM3U') ? 'lista HLS accesible (reproducción sin probar)' : 'no compatible'))
        .catch(() => resolve('no disponible o bloqueada por CORS'));
      return;
    }
    const finish = (result) => { clearTimeout(timer); video.removeAttribute('src'); video.load(); resolve(result); };
    const timer = setTimeout(() => finish('sin respuesta'), 15000);
    video.preload = 'metadata';
    video.onloadedmetadata = () => finish('compatible');
    video.onerror = () => finish('no compatible o no disponible');
    video.src = url;
  });
}

function renderSources() {
  const list = $('source-list');
  list.innerHTML = '';
  sources.forEach((source, index) => {
    const row = document.createElement('div');
    row.className = 'source';
    const field = (placeholder, key) => {
      const input = document.createElement('input');
      input.placeholder = placeholder;
      input.value = source[key] || '';
      input.addEventListener('input', () => { source[key] = input.value; });
      return input;
    };
    const check = (type, label, checked, onChange) => {
      const wrap = document.createElement('label');
      const input = document.createElement('input');
      input.type = type;
      input.name = type === 'radio' ? 'primary-source' : '';
      input.checked = checked;
      input.addEventListener('change', () => onChange(input.checked));
      wrap.append(input, ` ${label}`);
      return wrap;
    };
    const status = document.createElement('small');
    status.textContent = source.status
      ? `${source.status} · ${new Date(source.checkedAt).toLocaleString('es-HN')}`
      : 'Sin probar';
    const test = document.createElement('button');
    test.type = 'button';
    test.className = 'secondary';
    test.textContent = 'Probar';
    test.addEventListener('click', async () => {
      status.textContent = 'Probando…';
      source.status = await testSource(source.url.trim());
      source.checkedAt = new Date().toISOString();
      renderSources();
    });
    const remove = document.createElement('button');
    remove.type = 'button';
    remove.className = 'ghost';
    remove.textContent = 'Eliminar';
    remove.addEventListener('click', () => {
      sources.splice(index, 1);
      if (primaryIndex >= index && primaryIndex > 0) primaryIndex -= 1;
      renderSources();
    });
    row.append(
      field('Proveedor', 'name'),
      field('https://servidor.com/video.mp4', 'url'),
      check('radio', 'Principal', index === primaryIndex, () => { primaryIndex = index; }),
      check('checkbox', 'Activa', source.active !== false, (on) => { source.active = on; }),
      test, remove, status
    );
    list.append(row);
  });
}
