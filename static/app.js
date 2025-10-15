
const grid = document.getElementById('grid');
const empty = document.getElementById('empty');
const q = document.getElementById('q');
let data = [];

function money(v) {
  try { return new Intl.NumberFormat('es-CO', { style: 'currency', currency: 'COP' }).format(v); }
  catch { return `$${v}`; }
}

function placeholderSVG() {
  const svg = `<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 300 400'>
    <rect width='100%' height='100%' fill='#111'/>
    <text x='50%' y='50%' dominant-baseline='middle' text-anchor='middle' fill='#666' font-size='18'>Sin imagen</text>
  </svg>`;
  return 'data:image/svg+xml;utf8,' + encodeURIComponent(svg);
}

function render(list) {
  grid.innerHTML = '';
  if (!list.length) { empty.style.display = 'block'; return; }
  empty.style.display = 'none';
  for (const b of list) {
    const card = document.createElement('article');
    card.className = 'card';
    card.innerHTML = `
      <div class="thumb">
        <img src="${b.cover_url}" alt="Portada de ${b.title || ''}" loading="lazy" onerror="this.src='${placeholderSVG()}'" />
      </div>
      <div class="meta">
        <div class="title">${b.title || ''}</div>
        <div class="author">${b.author || ''}</div>
        <div class="price">${b.price != null ? money(b.price) : ''}</div>
        <a class="btn" href="${b.cover_url}" target="_blank" rel="noopener">Abrir imagen</a>
      </div>
    `;
    grid.appendChild(card);
  }
}

function filter() {
  const s = (q.value || '').toLowerCase().trim();
  if (!s) return render(data);
  const filtered = data.filter(b =>
    (b.title || '').toLowerCase().includes(s) ||
    (b.author || '').toLowerCase().includes(s)
  );
  render(filtered);
}

q.addEventListener('input', filter);

async function load() {
  try {
    const res = await fetch('/books');
    data = await res.json();
    render(data);
  } catch (e) {
    console.error(e);
    empty.textContent = 'Error cargando libros.';
    empty.style.display = 'block';
  }
}
load();
