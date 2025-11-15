#!/usr/bin/env node
// scripts/send_prompts.js
import dotenv from "dotenv";
dotenv.config();

import { PrismaClient } from "@prisma/client";
import { callOpenAI, callGemini, callPerplexity } from "../src/lib/llmClients.js";
import { withRetries, chunkArray } from "../src/lib/utils.js";
import { sleep } from "../src/lib/utils.js";

const prisma = new PrismaClient();

const llmConfig = {
  openai: {
    models: ['gpt-4o', 'gpt-4o-mini'],
    waitBetweenPrompts: 10000, // 10 sec
    waitBetweenBatches: 600000 // 10 min
  },
  gemini: {
    models: ['gemini-2.5-pro','gemini-2.5-flash'],
    proWait: 30000, // 30 sec
    flashWait: 6000 // 6 sec
  },
  perplexity: {
    endpoint: process.env.PERPLEXITY_ENDPOINT,
    apiKey: process.env.PERPLEXITY_API_KEY,
    waitBetweenPrompts: 1200 // 1.2s
  }
};

async function run(jobId) {
  console.log("Starting send_prompts for job:", jobId);
  // Load prompts (ordered)
  const prompts = await prisma.prompt.findMany({ orderBy: { orderIndex: 'asc' } });
  if (!prompts || prompts.length === 0) throw new Error("No prompts in DB. Seed prompts first.");

  // Create initial prompt_response entries (optional)
  // We'll create response rows per LLM/model as they complete
  // Process OpenAI (batch 75)
  for (const model of llmConfig.openai.models) {
    const batches = chunkArray(prompts, 75);
    for (let bIndex = 0; bIndex < batches.length; bIndex++) {
      const batch = batches[bIndex];
      for (const p of batch) {
        try {
          const text = await withRetries(() => callOpenAI(model, p.promptText), { retries: 2, baseDelay: 2000 });
          await prisma.promptResponse.create({
            data: {
              jobId,
              promptId: p.id,
              llmProvider: 'openai',
              llmModel: model,
              responseText: text,
              status: "COMPLETED",
              createdAt: new Date()
            }
          });
          await prisma.apiUsageLog.create({ data: { jobId, llmProvider: 'openai', llmModel: model, promptCount: 1 }});
        } catch (err) {
          console.error("OpenAI error for prompt", p.id, err.message);
          await prisma.errorLog.create({ data: { jobId, errorType: 'openai', errorMessage: err.message, meta: JSON.stringify({ promptId: p.id, model }) }});
        }
        await sleep(llmConfig.openai.waitBetweenPrompts);
      }
      // between batches
      if (bIndex < batches.length - 1) {
        console.log(`OpenAI model ${model} finished batch ${bIndex}. waiting ${llmConfig.openai.waitBetweenBatches}ms`);
        await sleep(llmConfig.openai.waitBetweenBatches);
      }
    }
  }

  // Gemini: pro and flash
  for (const model of llmConfig.gemini.models) {
    const wait = model.includes('pro') ? llmConfig.gemini.proWait : llmConfig.gemini.flashWait;
    for (const p of prompts) {
      try {
        const text = await withRetries(() => callGemini(model, p.promptText), { retries: 2, baseDelay: 2000 });
        await prisma.promptResponse.create({
          data: {
            jobId,
            promptId: p.id,
            llmProvider: 'gemini',
            llmModel: model,
            responseText: text,
            status: "COMPLETED",
            createdAt: new Date()
          }
        });
        await prisma.apiUsageLog.create({ data: { jobId, llmProvider: 'gemini', llmModel: model, promptCount: 1 }});
      } catch (err) {
        console.error("Gemini error", err.message);
        await prisma.errorLog.create({ data: { jobId, errorType: 'gemini', errorMessage: err.message, meta: JSON.stringify({ promptId: p.id, model }) }});
      }
      await sleep(wait);
    }
  }

  // Perplexity
  if (llmConfig.perplexity.endpoint && llmConfig.perplexity.apiKey) {
    for (const p of prompts) {
      try {
        const text = await withRetries(() => callPerplexity(llmConfig.perplexity.endpoint, llmConfig.perplexity.apiKey, p.promptText), { retries: 2, baseDelay: 1000 });
        await prisma.promptResponse.create({
          data: {
            jobId,
            promptId: p.id,
            llmProvider: 'perplexity',
            llmModel: 'sonar',
            responseText: text,
            status: "COMPLETED",
            createdAt: new Date()
          }
        });
        await prisma.apiUsageLog.create({ data: { jobId, llmProvider: 'perplexity', llmModel: 'sonar', promptCount: 1 }});
      } catch (err) {
        console.error("Perplexity error", err.message);
        await prisma.errorLog.create({ data: { jobId, errorType: 'perplexity', errorMessage: err.message, meta: JSON.stringify({ promptId: p.id }) }});
      }
      await sleep(llmConfig.perplexity.waitBetweenPrompts);
    }
  } else {
    console.log("Perplexity not configured; skipping.");
  }

  // mark LLM processing complete
  await prisma.analysisJob.update({ where: { id: jobId }, data: { status: "LLM_PROCESSING_COMPLETE", completedAt: new Date() }});
  console.log("LLM processing complete for job", jobId);

  // spawn analysis worker (synchronous call here for simplicity)
  try {
    // optional: import and call analysis_worker.run(jobId) directly, or spawn script
    const analysisScript = new URL("../scripts/analysis_worker.js", import.meta.url).pathname;
    // spawn separate process
    const child_process = await import("child_process");
    const child = child_process.spawn("node", [analysisScript, jobId], { detached: true, stdio: "ignore" });
    child.unref();
  } catch (err) {
    console.error("Failed to start analysis worker:", err.message);
  }
}

// CLI
if (process.argv[2]) {
  run(process.argv[2]).then(()=>process.exit(0)).catch(e=>{ console.error(e); process.exit(1); });
} else {
  console.error("Usage: node scripts/send_prompts.js <jobId>");
  process.exit(1);
}