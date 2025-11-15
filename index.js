import express from "express";
import dotenv from "dotenv";
import { PrismaClient } from "@prisma/client";
import analysisRoutes from "./src/router/analysisRoutes.js";

dotenv.config();
const app = express();
app.use(express.json());

const prisma = new PrismaClient();

// Health
app.get("/health", (req, res) => res.json({ ok: true, ts: new Date().toISOString() }));

// Analysis routes (create job, run, status, results)
app.use("/api/analysis", analysisRoutes);

// Fallback
app.use((req, res) => res.status(404).json({ error: "Not found" }));

const PORT = process.env.PORT || 3000;
app.listen(PORT, () => console.log(`Server listening on ${PORT}`));
