import { drizzle } from "drizzle-orm/neon-http";
import { neon } from "@neondatabase/serverless";
import { eq, desc } from "drizzle-orm";
import { type PracticeSession } from "@shared/schema";
import { randomUUID } from "crypto";
import * as schema from "@shared/db-schema";

export interface IStorage {
  createSession(session: Omit<PracticeSession, "id">): Promise<PracticeSession>;
  getSession(id: string): Promise<PracticeSession | undefined>;
  getAllSessions(): Promise<PracticeSession[]>;
  deleteAllSessions(): Promise<void>;
  getSessionsByDateRange(startDate: string, endDate: string): Promise<PracticeSession[]>;
  getSessionStats(): Promise<{
    totalSessions: number;
    averageScore: number;
    streakDays: number;
  }>;
}

export class PostgresStorage implements IStorage {
  private db: ReturnType<typeof drizzle>;

  constructor() {
    if (!process.env.DATABASE_URL) {
      throw new Error("DATABASE_URL environment variable is required");
    }
    
    const sql = neon(process.env.DATABASE_URL);
    this.db = drizzle(sql, { schema });
  }

  async createSession(session: Omit<PracticeSession, "id">): Promise<PracticeSession> {
    const id = randomUUID();
    const practiceSession: PracticeSession = {
      ...session,
      id,
      createdAt: new Date().toISOString(),
    };

    await this.db.insert(schema.practiceSessions).values({
      id,
      mode: session.mode,
      duration: session.duration,
      difficulty: session.difficulty,
      topic: session.topic,
      transcript: session.transcript,
      feedback: session.feedback ? JSON.stringify(session.feedback) : null,
      createdAt: new Date(),
    });

    return practiceSession;
  }

  async getSession(id: string): Promise<PracticeSession | undefined> {
    const result = await this.db
      .select()
      .from(schema.practiceSessions)
      .where(eq(schema.practiceSessions.id, id))
      .limit(1);

    if (result.length === 0) return undefined;

    const row = result[0];
    return {
      id: row.id,
      mode: row.mode as any,
      duration: row.duration as any,
      difficulty: row.difficulty as any,
      topic: row.topic || undefined,
      transcript: row.transcript || undefined,
      feedback: row.feedback ? JSON.parse(row.feedback) : undefined,
      createdAt: row.createdAt.toISOString(),
    };
  }

  async getAllSessions(): Promise<PracticeSession[]> {
    const results = await this.db
      .select()
      .from(schema.practiceSessions)
      .orderBy(desc(schema.practiceSessions.createdAt));

    return results.map(row => ({
      id: row.id,
      mode: row.mode as any,
      duration: row.duration as any,
      difficulty: row.difficulty as any,
      topic: row.topic || undefined,
      transcript: row.transcript || undefined,
      feedback: row.feedback ? JSON.parse(row.feedback) : undefined,
      createdAt: row.createdAt.toISOString(),
    }));
  }

  async deleteAllSessions(): Promise<void> {
    await this.db.delete(schema.practiceSessions);
  }

  async getSessionsByDateRange(startDate: string, endDate: string): Promise<PracticeSession[]> {
    const results = await this.db
      .select()
      .from(schema.practiceSessions)
      .where(
        // Add date range filtering logic here
        desc(schema.practiceSessions.createdAt)
      )
      .orderBy(desc(schema.practiceSessions.createdAt));

    return results.map(row => ({
      id: row.id,
      mode: row.mode as any,
      duration: row.duration as any,
      difficulty: row.difficulty as any,
      topic: row.topic || undefined,
      transcript: row.transcript || undefined,
      feedback: row.feedback ? JSON.parse(row.feedback) : undefined,
      createdAt: row.createdAt.toISOString(),
    }));
  }

  async getSessionStats(): Promise<{
    totalSessions: number;
    averageScore: number;
    streakDays: number;
  }> {
    const sessions = await this.getAllSessions();
    
    const totalSessions = sessions.length;
    const averageScore = sessions.reduce((sum, session) => {
      return sum + (session.feedback?.overallScore || 0);
    }, 0) / Math.max(totalSessions, 1);

    // Calculate streak days (simplified logic)
    const streakDays = this.calculateStreakDays(sessions);

    return {
      totalSessions,
      averageScore: Math.round(averageScore),
      streakDays,
    };
  }

  private calculateStreakDays(sessions: PracticeSession[]): number {
    if (sessions.length === 0) return 0;

    const today = new Date();
    const dates = sessions.map(s => new Date(s.createdAt).toDateString());
    const uniqueDates = [...new Set(dates)].sort((a, b) => 
      new Date(b).getTime() - new Date(a).getTime()
    );

    let streak = 0;
    let currentDate = new Date(today);

    for (const dateStr of uniqueDates) {
      const sessionDate = new Date(dateStr);
      const daysDiff = Math.floor(
        (currentDate.getTime() - sessionDate.getTime()) / (1000 * 60 * 60 * 24)
      );

      if (daysDiff === streak) {
        streak++;
        currentDate = sessionDate;
      } else {
        break;
      }
    }

    return streak;
  }
}

// Fallback to memory storage if database is not available
export class MemStorage implements IStorage {
  private sessions: Map<string, PracticeSession>;

  constructor() {
    this.sessions = new Map();
  }

  async createSession(session: Omit<PracticeSession, "id">): Promise<PracticeSession> {
    const id = randomUUID();
    const practiceSession: PracticeSession = {
      ...session,
      id,
      createdAt: new Date().toISOString(),
    };
    this.sessions.set(id, practiceSession);
    return practiceSession;
  }

  async getSession(id: string): Promise<PracticeSession | undefined> {
    return this.sessions.get(id);
  }

  async getAllSessions(): Promise<PracticeSession[]> {
    return Array.from(this.sessions.values()).sort(
      (a, b) => new Date(b.createdAt).getTime() - new Date(a.createdAt).getTime()
    );
  }

  async deleteAllSessions(): Promise<void> {
    this.sessions.clear();
  }

  async getSessionsByDateRange(startDate: string, endDate: string): Promise<PracticeSession[]> {
    const sessions = await this.getAllSessions();
    return sessions.filter(session => {
      const sessionDate = new Date(session.createdAt);
      return sessionDate >= new Date(startDate) && sessionDate <= new Date(endDate);
    });
  }

  async getSessionStats(): Promise<{
    totalSessions: number;
    averageScore: number;
    streakDays: number;
  }> {
    const sessions = await this.getAllSessions();
    
    const totalSessions = sessions.length;
    const averageScore = sessions.reduce((sum, session) => {
      return sum + (session.feedback?.overallScore || 0);
    }, 0) / Math.max(totalSessions, 1);

    return {
      totalSessions,
      averageScore: Math.round(averageScore),
      streakDays: 0, // Simplified for memory storage
    };
  }
}

// Initialize storage based on environment
export const storage: IStorage = process.env.DATABASE_URL 
  ? new PostgresStorage() 
  : new MemStorage();
