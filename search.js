document.addEventListener('DOMContentLoaded', () => {
  const input = document.getElementById('search-input');
  const results = document.getElementById('search-results');
  const count = document.getElementById('search-count');
  let index;
  let revision = 0;

  if (window.matchMedia('(hover: hover) and (pointer: fine)').matches) {
    input.focus();
  }

  function tokens(text) {
    return text.toLowerCase().match(/[\p{L}\p{N}]+/gu) || [];
  }

  async function search() {
    const query = input.value.trim().toLowerCase();
    const request = ++revision;
    const terms = tokens(query);
    results.replaceChildren();
    count.textContent = '';
    if (query.length < 2 || !terms.length) return;

    count.textContent = 'Searching…';
    index ||= fetch('/search-index.json').then(response => {
      if (!response.ok) throw new Error(response.status);
      return response.json();
    });

    let data;
    try {
      data = await index;
    } catch {
      index = null;
      if (request !== revision) return;
      count.textContent = 'Could not load the search index. Please try again.';
      return;
    }
    if (request !== revision) return;

    const prefix = terms.at(-1).length >= 4 ? terms.at(-1) : null;
    const lists = terms.map(term => new Set(Object.hasOwn(data.words, term) ? data.words[term] : []));
    if (prefix) {
      const last = lists.at(-1);
      for (const word of Object.keys(data.words)) {
        if (word.startsWith(prefix)) {
          for (const id of data.words[word]) last.add(id);
        }
      }
    }
    const matches = [];
    data.posts.forEach((post, id) => {
      const tag = post.tags.some(tag => tag.toLowerCase() === query);
      const title = tokens(post.title);
      const inTitle = terms.every((term, i) => i === terms.length - 1 && prefix
        ? title.some(word => word.startsWith(prefix))
        : title.includes(term));
      if (tag || inTitle || lists.every(list => list.has(id))) {
        matches.push({ post, score: Number(tag) * 2 + Number(inTitle) });
      }
    });
    matches.sort((a, b) => b.score - a.score);
    count.textContent = matches.length === 1 ? '1 result' : matches.length + ' results';
    matches.forEach(({ post }) => {
      const item = document.createElement('li');
      const date = document.createElement('span');
      date.className = 'post-meta';
      date.textContent = post.date;
      const link = document.createElement('a');
      link.href = post.url;
      link.textContent = post.title;
      item.append(date, ' ', link);
      results.append(item);
    });
  }

  input.addEventListener('input', () => {
    const query = input.value.trim();
    history.replaceState(null, '', location.pathname + location.search + (query ? '#' + encodeURIComponent(query) : ''));
    search();
  });

  function restore() {
    const hash = location.hash.slice(1).replaceAll('+', ' ');
    try {
      input.value = decodeURIComponent(hash);
    } catch {
      input.value = hash;
    }
    search();
  }
  window.addEventListener('hashchange', restore);
  restore();
});
