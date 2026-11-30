// Fails when any Unsplash photo referenced by supabase/seed.sql does not load as an image.
import { readFile } from 'node:fs/promises';

const seed = await readFile(new URL('../supabase/seed.sql', import.meta.url), 'utf8');
const photos = [...new Set(seed.match(/photo-\d+-[0-9a-f]+/g))];

async function check(photo) {
  const url = `https://images.unsplash.com/${photo}?w=64&q=40&auto=format&fit=crop`;
  try {
    const response = await fetch(url);
    const type = response.headers.get('content-type') ?? '';
    return response.ok && type.startsWith('image/') ? null : `${photo}: HTTP ${response.status} ${type}`;
  } catch (error) {
    return `${photo}: ${error.message}`;
  }
}

const failures = [];
for (let start = 0; start < photos.length; start += 8) {
  const results = await Promise.all(photos.slice(start, start + 8).map(check));
  failures.push(...results.filter(Boolean));
}

console.log(`${photos.length - failures.length}/${photos.length} seed photos load.`);
if (failures.length > 0) {
  console.error(failures.join('\n'));
  process.exit(1);
}
