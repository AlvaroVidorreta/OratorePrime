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
        detectFillerWords(transcript),
        analyzePauses(transcript),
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
    } catch (error) {
      console.error("Practice analysis error:", error);
      const message = error instanceof Error ? error.message : "Failed to analyze practice session";
      res.status(500).json({ error: message });
    }
  });

  app.get("/api/practice/sessions", async (req, res) => {
    try {
      const sessions = await storage.getAllSessions();
      res.json(sessions);
    } catch (error) {
      console.error("Get sessions error:", error);
      const message = error instanceof Error ? error.message : "Failed to retrieve sessions";
      res.status(500).json({ error: message });
    }
  });

  app.get("/api/practice/sessions/:id", async (req, res) => {
    try {
      const session = await storage.getSession(req.params.id);
      if (!session) {
        return res.status(404).json({ error: "Session not found" });
      }
      res.json(session);
    } catch (error) {
      console.error("Get session error:", error);
      const message = error instanceof Error ? error.message : "Failed to retrieve session";
      res.status(500).json({ error: message });
    }
  });

  app.delete("/api/practice/sessions", async (req, res) => {
    try {
      await storage.deleteAllSessions();
      res.json({ success: true });
    } catch (error) {
      console.error("Delete sessions error:", error);
      const message = error instanceof Error ? error.message : "Failed to delete sessions";
      res.status(500).json({ error: message });
    }
  });

  // New endpoints for Flutter app
  app.get("/api/practice/stats", async (req, res) => {
    try {
      const stats = await storage.getSessionStats();
      res.json(stats);
    } catch (error) {
      console.error("Get stats error:", error);
      const message = error instanceof Error ? error.message : "Failed to retrieve stats";
      res.status(500).json({ error: message });
    }
  });

  app.get("/api/practice/sessions/range", async (req, res) => {
    try {
      const { startDate, endDate } = req.query;
      
      if (!startDate || !endDate) {
        return res.status(400).json({ error: "startDate and endDate are required" });
      }

      const sessions = await storage.getSessionsByDateRange(
        startDate as string, 
        endDate as string
      );
      res.json(sessions);
    } catch (error) {
      console.error("Get sessions by range error:", error);
      const message = error instanceof Error ? error.message : "Failed to retrieve sessions";
      res.status(500).json({ error: message });
    }
  });

  app.delete("/api/practice/sessions/:id", async (req, res) => {
    try {
      const session = await storage.getSession(req.params.id);
      if (!session) {
        return res.status(404).json({ error: "Session not found" });
      }
      
      // Note: Individual session deletion would need to be implemented in storage
      res.json({ success: true, message: "Session deletion not yet implemented" });
    } catch (error) {
      console.error("Delete session error:", error);
      const message = error instanceof Error ? error.message : "Failed to delete session";
      res.status(500).json({ error: message });
    }
  });

  const httpServer = createServer(app);

  return httpServer;
}
