const assert = require('node:assert/strict');
const fs = require('node:fs');
const { stripTypeScriptTypes } = require('node:module');
const path = require('node:path');
const { test } = require('node:test');
const vm = require('node:vm');

// This platform-independent check runs the actual pure search utility.
// The sole imported model is an interface, so no HarmonyOS runtime is required.
const sourcePath = path.join(__dirname, '..', 'entry', 'src', 'main', 'ets', 'utils', 'AppDrawerSearchUtils.ets');
const source = fs.readFileSync(sourcePath, 'utf8')
  .replace(/^import \{ DockAppModel \} from '\.\.\/model\/DesktopModels';\r?\n/m, '')
  .replace(/^export /gm, '');
const search = vm.runInNewContext(stripTypeScriptTypes(source) + '\nAppDrawerSearchUtils;');

const app = (name, bundleName) => ({
  id: bundleName, name, bundleName, accent: '#000000', pinned: false, running: false
});
const apps = [
  app('\u5fae\u4fe1 A', 'org.example.chat'),
  app('Calendar', 'org.example.calendar'),
  app('Maps', 'org.example.maps'),
  app('\u5730\u56fe2', 'org.example.map2'),
  app('Caf\u00e9 2', 'org.example.cafe')
];
const bundles = query => Array.from(search.search(apps, query), result => result.app.bundleName);

test('mixed CJK and ASCII query keeps the CJK portion', () => {
  assert.deepEqual(bundles('\u5fae\u4fe1 A'), ['org.example.chat']);
  assert.deepEqual(bundles('\u5fae\u4fe1 Z'), []);
});
test('mixed CJK and digit query does not broaden to every app with that digit', () => {
  assert.deepEqual(bundles('\u5730\u56fe2'), ['org.example.map2']);
});
test('accents are preserved in mixed queries', () => {
  assert.deepEqual(bundles('CAF\u00c9 2'), ['org.example.cafe']);
});
test('non-ASCII-only name search remains case-insensitive and literal', () => {
  assert.deepEqual(bundles('\u5fae\u4fe1'), ['org.example.chat']);
});
test('ASCII fuzzy matches, initials and package lookup still work', () => {
  assert.equal(bundles('CAL')[0], 'org.example.calendar');
  assert.equal(bundles('ca-len')[0], 'org.example.calendar');
  assert.equal(bundles('org.example.maps')[0], 'org.example.maps');
  const results = search.search([app('Photo Editor', 'org.example.photos')], 'pe');
  assert.equal(results.length, 1);
  assert.equal(results[0].app.bundleName, 'org.example.photos');
});
test('blank query still returns all apps and no-match query returns none', () => {
  assert.equal(bundles('  ').length, apps.length);
  assert.deepEqual(bundles('xyz123'), []);
});
