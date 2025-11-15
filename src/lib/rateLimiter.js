// src/lib/rateLimiter.js
// Simple token-bucket like helpers (sleep-based)
import { sleep } from "./utils.js";

export async function pacedLoop(items, handlerFn, waitMs = 1000) {
  for (const item of items) {
    await handlerFn(item);
    if (waitMs > 0) await sleep(waitMs);
  }
}
