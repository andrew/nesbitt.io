import assert from 'node:assert/strict';
import { readFile } from 'node:fs/promises';
import { setImmediate } from 'node:timers/promises';
import { runInNewContext } from 'node:vm';

const site = new URL('../_site/', import.meta.url);
const elements = {
  'search-input': { addEventListener(event, fn) { this[event] = fn; } },
  'search-results': {
    replaceChildren() { this.links = []; },
    append(item) { this.links.push(item.link.href); }
  },
  'search-count': {}
};
const input = elements['search-input'];
const results = elements['search-results'];
const location = { pathname: '/search/', hash: '', search: '' };
const window = {
  matchMedia: () => ({ matches: false }),
  addEventListener(event, fn) { this[event] = fn; }
};
const data = JSON.parse(await readFile(new URL('search-index.json', site), 'utf8'));
let requests = 0;
runInNewContext(await readFile(new URL('search.js', site), 'utf8'), {
  window, location,
  history: { replaceState(_, __, url) { location.hash = new URL(url, site).hash; } },
  document: {
    addEventListener(_, ready) { ready(); },
    getElementById: id => elements[id],
    createElement: () => ({ append(date, space, link) { this.link = link; } })
  },
  fetch: async path => {
    requests++;
    assert.equal(path, '/search-index.json');
    return { ok: true, json: () => data };
  }
});

input.value = 'o';
input.input();
assert.equal(requests, 0);
input.value = 'orjso';
input.input();
await setImmediate();
assert.ok(results.links.includes('/2026/12/12/this-week-in-package-management.html'));

location.hash = '#orjson';
window.hashchange();
assert.equal(input.value, 'orjson');
await setImmediate();
assert.ok(results.links.includes('/2026/12/12/this-week-in-package-management.html'));

input.value = 'git';
input.input();
await setImmediate();
assert.equal(location.hash, '#git');
assert.ok(!results.links.includes('/2026/11/30/the-contributor-pledge.html'));
assert.ok(data.posts.find(p => p.url === results.links[0]).tags.includes('git'));

input.value = 'orjson HashiCorp';
input.input();
await setImmediate();
assert.equal(location.hash, '#orjson%20HashiCorp');
assert.ok(results.links.includes('/2026/12/12/this-week-in-package-management.html'));
assert.equal(requests, 1);
