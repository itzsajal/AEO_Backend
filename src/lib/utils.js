// src/lib/utils.js
export const sleep = ms => new Promise(resolve => setTimeout(resolve, ms));

export async function withRetries(fn, { retries = 3, baseDelay = 1000 } = {}) {
  let lastErr;
  for (let i = 0; i < retries; i++) {
    try {
      return await fn();
    } catch (err) {
      lastErr = err;
      if (i === retries - 1) break;
      await sleep(baseDelay * Math.pow(2, i));
    }
  }
  throw lastErr;
}

export function chunkArray(array, size) {
  const out = [];
  for (let i = 0; i < array.length; i += size) out.push(array.slice(i, i + size));
  return out;
}
