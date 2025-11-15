// src/services/analysisService.js
import { PrismaClient } from "@prisma/client";
import { chunkArray } from "../lib/utils.js";

const prisma = new PrismaClient();

/**
 * storeChartData
 * Accepts jobId and an array of chart objects { key, title, data }
 * Stores them into ChartData table (overwrites existing keys for that job)
 */
export async function storeChartData(jobId, charts = []) {
  // Upsert each chart by key+jobId
  for (const chart of charts) {
    await prisma.chartData.upsert({
      where: { jobId_key: { jobId, key: chart.key } },
      update: { title: chart.title, payload: chart.data },
      create: { jobId, key: chart.key, title: chart.title, payload: chart.data }
    });
  }
}

/**
 * computeSimpleScores - example function to compute aggregate metrics from promptResponses
 * This is a basic implementation of the scoring described in SOP (1st=10, 2nd=8, 3rd=6, 4thplus=4)
 */
export async function computeAndStoreMetrics(jobId) {
  // Fetch all prompt responses for job
  const responses = await prisma.promptResponse.findMany({ where: { jobId } });
  // Group by promptId
  const byPrompt = new Map();
  for (const r of responses) {
    if (!byPrompt.has(r.promptId)) byPrompt.set(r.promptId, []);
    byPrompt.get(r.promptId).push(r);
  }

  // Example metrics to build: overall appearanceRate, avgPosition by provider
  const providerStats = {};
  const SCORING = { 1: 10, 2: 8, 3: 6 };

  // naive extract: assume PromptResponse has 'position' (if not, skip and compute later)
  for (const r of responses) {
    const provider = r.llmProvider || "unknown";
    providerStats[provider] ??= { totalPoints: 0, mentions: 0, prompts: 0 };
    providerStats[provider].prompts++;
    if (r.ranking) {
      const pts = SCORING[r.ranking] ?? 4; // 4 for 4+
      providerStats[provider].totalPoints += pts;
      providerStats[provider].mentions++;
    }
  }

  // Build chart objects
  const charts = [];
  for (const [provider, st] of Object.entries(providerStats)) {
    charts.push({
      key: `llm_${provider}`,
      title: `LLM - ${provider}`,
      data: { provider, avgPoints: st.mentions ? (st.totalPoints / st.mentions) : 0, appearanceRate: st.prompts ? (st.mentions / st.prompts) : 0 }
    });
  }

  // Store charts in DB
  await storeChartData(jobId, charts);
  return charts;
}
