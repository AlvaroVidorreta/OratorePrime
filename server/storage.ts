import { type PracticeSession } from "@shared/schema";
import { randomUUID } from "crypto";

export interface IStorage {
  createSession(session: Omit<PracticeSession, "id">): Promise<PracticeSession>;
  getSession(id: string): Promise<PracticeSession | undefined>;
  getAllSessions(): Promise<PracticeSession[]>;
  deleteAllSessions(): Promise<void>;
}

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
}

export const storage = new MemStorage();
