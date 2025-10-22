import { z } from "zod";

export const practiceMode = z.enum([
  "free",
  "random",
  "bullet",
  "debate",
  "explanation",
]);

export type PracticeMode = z.infer<typeof practiceMode>;

export const difficultyLevel = z.enum(["relaxed", "moderate", "demanding"]);

export type DifficultyLevel = z.infer<typeof difficultyLevel>;

export const duration = z.enum(["3", "5", "10"]);

export type Duration = z.infer<typeof duration>;

export const practiceSessionSchema = z.object({
  id: z.string(),
  mode: practiceMode,
  duration: duration,
  difficulty: difficultyLevel,
  topic: z.string().optional(),
  audioBlob: z.string().optional(),
  transcript: z.string().optional(),
  feedback: z.object({
    overallScore: z.number().min(0).max(100),
    fillerWords: z.object({
      count: z.number(),
      examples: z.array(z.string()),
    }),
    pauses: z.object({
      longPausesCount: z.number(),
      averageGapSeconds: z.number(),
    }),
    structure: z.object({
      score: z.number().min(0).max(100),
      feedback: z.string(),
    }),
    clarity: z.object({
      score: z.number().min(0).max(100),
      feedback: z.string(),
    }),
    fluency: z.object({
      score: z.number().min(0).max(100),
      feedback: z.string(),
    }),
    suggestions: z.array(z.string()),
  }).optional(),
  createdAt: z.string(),
});

export type PracticeSession = z.infer<typeof practiceSessionSchema>;

export const insertPracticeSessionSchema = z.object({
  mode: practiceMode,
  duration: duration,
  difficulty: difficultyLevel,
  topic: z.string().optional(),
  audioData: z.string(),
});

export type InsertPracticeSession = z.infer<typeof insertPracticeSessionSchema>;

export const audioAnalysisResultSchema = z.object({
  transcript: z.string(),
  feedback: z.object({
    overallScore: z.number().min(0).max(100),
    fillerWords: z.object({
      count: z.number(),
      examples: z.array(z.string()),
    }),
    pauses: z.object({
      longPausesCount: z.number(),
      averageGapSeconds: z.number(),
    }),
    structure: z.object({
      score: z.number().min(0).max(100),
      feedback: z.string(),
    }),
    clarity: z.object({
      score: z.number().min(0).max(100),
      feedback: z.string(),
    }),
    fluency: z.object({
      score: z.number().min(0).max(100),
      feedback: z.string(),
    }),
    suggestions: z.array(z.string()),
  }),
});

export type AudioAnalysisResult = z.infer<typeof audioAnalysisResultSchema>;

export const practiceModeConfig = {
  free: {
    title: "Práctica Libre",
    description: "Habla sobre cualquier tema que elijas",
    icon: "MessageSquare",
    requiresTopic: true,
  },
  random: {
    title: "Tema Random",
    description: "Te asignamos un tema sorpresa",
    icon: "Shuffle",
    requiresTopic: false,
  },
  bullet: {
    title: "Bullet Questions",
    description: "Responde preguntas puntuales",
    icon: "List",
    requiresTopic: false,
  },
  debate: {
    title: "Debate",
    description: "Defiende una postura argumentada",
    icon: "Scale",
    requiresTopic: false,
  },
  explanation: {
    title: "Explicación",
    description: "Explica un concepto complejo",
    icon: "BookOpen",
    requiresTopic: false,
  },
} as const;

export const difficultyConfig = {
  relaxed: {
    label: "Relajado",
    description: "Feedback general y positivo",
  },
  moderate: {
    label: "Moderado",
    description: "Análisis equilibrado con sugerencias",
  },
  demanding: {
    label: "Exigente",
    description: "Análisis detallado y crítico",
  },
} as const;

export const durationConfig = {
  "3": { label: "3 min", seconds: 180 },
  "5": { label: "5 min", seconds: 300 },
  "10": { label: "10 min", seconds: 600 },
} as const;
