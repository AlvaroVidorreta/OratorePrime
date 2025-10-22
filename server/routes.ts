import type { Express } from "express";
import { createServer, type Server } from "http";
import { storage } from "./storage";
import { insertPracticeSessionSchema } from "@shared/schema";
import { transcribeAudio, analyzeRhetoric, detectFillerWords, analyzePauses } from "./gemini";

export async function registerRoutes(app: Express): Promise<Server> {
  app.post("/api/practice/analyze", async (req, res) => {
    try {
      const validatedData = insertPracticeSessionSchema.parse(req.body);

      const transcript = await transcribeAudio(validatedData.audioData);

      if (!transcript || transcript.trim().length === 0) {
        return res.status(400).json({
          error: "No speech detected in audio. Please try recording again.",
        });
      }

      const [rhetericAnalysis, fillerWords, pauses] = await Promise.all([
        analyzeRhetoric(
          transcript,
          validatedData.difficulty,
          validatedData.mode,
          validatedData.topic
        ),
        Promise.resolve(detectFillerWords(transcript)),
        Promise.resolve(analyzePauses(transcript)),
      ]);

      const feedback = {
        ...rhetericAnalysis,
        fillerWords,
        pauses,
      };

      const session = await storage.createSession({
        mode: validatedData.mode,
        duration: validatedData.duration,
        difficulty: validatedData.difficulty,
        topic: validatedData.topic,
        transcript,
        feedback,
        createdAt: new Date().toISOString(),
      });

      res.json({
        id: session.id,
        transcript,
        feedback,
      });
    } catch (error: any) {
      console.error("Practice analysis error:", error);
      res.status(500).json({
        error: error.message || "Failed to analyze practice session",
      });
    }
  });

  app.get("/api/practice/sessions", async (req, res) => {
    try {
      const sessions = await storage.getAllSessions();
      res.json(sessions);
    } catch (error: any) {
      console.error("Get sessions error:", error);
      res.status(500).json({
        error: "Failed to retrieve sessions",
      });
    }
  });

  app.get("/api/practice/sessions/:id", async (req, res) => {
    try {
      const session = await storage.getSession(req.params.id);
      if (!session) {
        return res.status(404).json({ error: "Session not found" });
      }
      res.json(session);
    } catch (error: any) {
      console.error("Get session error:", error);
      res.status(500).json({
        error: "Failed to retrieve session",
      });
    }
  });

  app.delete("/api/practice/sessions", async (req, res) => {
    try {
      await storage.deleteAllSessions();
      res.json({ success: true });
    } catch (error: any) {
      console.error("Delete sessions error:", error);
      res.status(500).json({
        error: "Failed to delete sessions",
      });
    }
  });

  const httpServer = createServer(app);

  return httpServer;
}
