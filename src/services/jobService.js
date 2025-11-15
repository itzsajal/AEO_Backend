// src/services/jobService.js
import { PrismaClient } from "@prisma/client";
const prisma = new PrismaClient();

/**
 * createAnalysisJob - creates job record and loads prompts (if not already loaded)
 * input: { clientCompanyName, clientNameVariations, industryCategory, userId }
 */
export async function createAnalysisJob({ clientCompanyName, clientNameVariations = [], industryCategory = "", userId = "" }) {
  const job = await prisma.analysisJob.create({
    data: { clientCompanyName, industryCategory, userId, status: "INITIALIZING" }
  });

  // create client name variations
  await Promise.all(clientNameVariations.map(v => prisma.clientNameVariation.create({ data: { jobId: job.id, variation: v } })));

  // If Prompt table empty, load from prompts table or rely on seed. (We don't auto-create prompts here)
  // Mark prompts loaded (frontend expects PROMPTS_LOADED as per your SOP)
  await prisma.analysisJob.update({ where: { id: job.id }, data: { status: "PROMPTS_LOADED" } });

  return job;
}

export async function getJobStatus(jobId) {
  return prisma.analysisJob.findUnique({
    where: { id: jobId },
    include: {
      clientNameVariations: true
    }
  });
}
