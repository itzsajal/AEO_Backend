// src/routes/analysisRoutes.js
import express from "express";
import { createAnalysisJob, getJobStatus } from "../services/jobService.js";
import { PrismaClient } from "@prisma/client";
import { spawn } from "child_process";
import path from "path";
const prisma = new PrismaClient();
const router = express.Router();

router.post("/create", async (req, res) => {
  try {
    const { clientCompanyName, clientNameVariations = [], industryCategory, userId } = req.body;
    const job = await createAnalysisJob({ clientCompanyName, clientNameVariations, industryCategory, userId });
    return res.json({ jobId: job.id, status: job.status });
  } catch (err) {
    console.error(err);
    return res.status(500).json({ error: err.message });
  }
});

router.post("/:jobId/run", async (req, res) => {
  try {
    const { jobId } = req.params;
    const scriptPath = path.join(process.cwd(), "scripts", "send_prompts.js");
    
    // Spawn with visible console window on Windows
    const child = spawn("node", [scriptPath, jobId], { 
      detached: false, 
      stdio: "inherit",  // Inherit parent's stdio to show output
      windowsHide: false  // Show the window on Windows
    });
    
    // Optional: handle child process events
    child.on("error", (err) => {
      console.error(`Child process error: ${err}`);
    });
    
    child.on("exit", (code, signal) => {
      console.log(`Child process exited with code ${code} and signal ${signal}`);
    });
    
    await prisma.analysisJob.update({ 
      where: { id: jobId }, 
      data: { status: "LLM_PROCESSING" }
    });
    
    return res.json({ ok: true, message: "Processing started in visible window", jobId });
  } catch (err) {
    console.error(err);
    return res.status(500).json({ error: err.message });
  }
});

router.get("/:jobId/status", async (req, res) => {
  try {
    const job = await getJobStatus(req.params.jobId);
    return res.json(job);
  } catch (err) {
    console.error(err);
    return res.status(500).json({ error: err.message });
  }
});

router.get("/:jobId/results", async (req, res) => {
  try {
    const charts = await prisma.chartData.findMany({ where: { jobId: req.params.jobId }});
    // return all chart payloads as frontend-friendly JSON
    return res.json(charts.map(c => ({ key: c.key, title: c.title, data: c.payload })));
  } catch (err) {
    console.error(err);
    return res.status(500).json({ error: err.message });
  }
});

export default router;
