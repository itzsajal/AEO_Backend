// src/lib/llmClients.js
// Adapters for OpenAI, Gemini (Google GenAI), and Perplexity
import OpenAI from "openai";
import { TextGenerationClient } from "@google/genai";
import axios from "axios";

const openai = new OpenAI({ apiKey: process.env.OPENAI_API_KEY });
const googleClient = process.env.GOOGLE_API_KEY ? new TextGenerationClient({ apiKey: process.env.GOOGLE_API_KEY }) : null;

export async function callOpenAI(model, prompt) {
  // Using OpenAI SDK. Uses chat completion interface.
  const res = await openai.chat.completions.create({
    model,
    messages: [{ role: "user", content: prompt }],
    temperature: 0.2
  });
  return res?.choices?.[0]?.message?.content ?? "";
}

export async function callGemini(model, prompt) {
  if (!googleClient) throw new Error("GOOGLE_API_KEY not set");
  const res = await googleClient.generateText({
    model,
    input: prompt
  });
  // response shape may vary; attempt to find candidate output
  return res?.candidates?.[0]?.output ?? (res?.content ?? "");
}

export async function callPerplexity(endpoint, apiKey, prompt) {
  if (!endpoint || !apiKey) throw new Error("Perplexity endpoint/apiKey missing");
  const res = await axios.post(endpoint, { prompt }, {
    headers: { Authorization: `Bearer ${apiKey}`, "Content-Type": "application/json" },
    timeout: 30000
  });
  // adapt to returned schema; try common fields
  if (typeof res.data === "string") return res.data;
  if (res.data.answer) return res.data.answer;
  if (res.data.text) return res.data.text;
  // fallback to JSON dump
  return JSON.stringify(res.data);
}
