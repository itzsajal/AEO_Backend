import { PrismaClient } from "@prisma/client";
import { prompts } from "./promptsArray.js"; // ← you will store the 150 prompts here

const prisma = new PrismaClient();

async function main() {
  console.log("🌱 Seeding AEO prompts...");

  // 1. Delete existing prompts (optional but recommended for clean runs)
  await prisma.prompt.deleteMany();
  console.log("🧹 Cleared old prompts.");

  // 2. Insert all prompts in correct order
  for (const p of prompts) {
    await prisma.prompt.create({
      data: {
        orderIndex: p.orderIndex,
        promptText: p.promptText,
        category: getCategoryFromIndex(p.orderIndex),
      },
    });
  }

  console.log("✅ 150 Prompts seeded successfully!");
}

// Helper: detect category name from orderIndex
function getCategoryFromIndex(index) {
  if (index >= 1 && index <= 25) return "CONVERSATIONAL";
  if (index >= 26 && index <= 50) return "FACTUAL";
  if (index >= 51 && index <= 75) return "INDUSTRY";
  if (index >= 76 && index <= 100) return "GENERAL";
  if (index >= 101 && index <= 125) return "QUESTION";
  if (index >= 126 && index <= 150) return "STATEMENT";
  return "UNKNOWN";
}

main()
  .catch((e) => {
    console.error("❌ Seed error:", e);
    process.exit(1);
  })
  .finally(async () => {
    await prisma.$disconnect();
    console.log("🔌 Disconnected from DB.");
  });