import { pgTable, text, timestamp, jsonb, uuid } from "drizzle-orm/pg-core";
import { createInsertSchema, createSelectSchema } from "drizzle-zod";
import { z } from "zod";

export const practiceSessions = pgTable("practice_sessions", {
  id: uuid("id").primaryKey().defaultRandom(),
  mode: text("mode").notNull(),
  duration: text("duration").notNull(),
  difficulty: text("difficulty").notNull(),
  topic: text("topic"),
  transcript: text("transcript"),
  feedback: jsonb("feedback"),
  createdAt: timestamp("created_at").defaultNow().notNull(),
  updatedAt: timestamp("updated_at").defaultNow().notNull(),
});

export const insertPracticeSessionSchema = createInsertSchema(practiceSessions);
export const selectPracticeSessionSchema = createSelectSchema(practiceSessions);

export type InsertPracticeSession = z.infer<typeof insertPracticeSessionSchema>;
export type SelectPracticeSession = z.infer<typeof selectPracticeSessionSchema>;