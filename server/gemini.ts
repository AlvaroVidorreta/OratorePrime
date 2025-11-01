import { GoogleGenAI } from "@google/genai";
import type { DifficultyLevel } from "@shared/schema";

// DON'T DELETE THIS COMMENT
// Follow these instructions when using this blueprint:
// - Note that the newest Gemini model series is "gemini-2.5-flash" or gemini-2.5-pro"
//   - do not change this unless explicitly requested by the user

const ai = new GoogleGenAI({ apiKey: process.env.GEMINI_API_KEY || "" });

export async function transcribeAudio(audioBase64: string): Promise<string> {
  try {
    // Validate API key
    if (!process.env.GEMINI_API_KEY) {
      throw new Error("GEMINI_API_KEY environment variable is required");
    }

    const audioData = audioBase64.includes(",") 
      ? audioBase64.split(",")[1] 
      : audioBase64;

    if (!audioData) {
      throw new Error("Invalid audio data format");
    }

    // Validate base64 format
    try {
      Buffer.from(audioData, 'base64');
    } catch {
      throw new Error("Invalid base64 audio data");
    }

    const contents = [
      {
        inlineData: {
          data: audioData,
          mimeType: "audio/webm",
        },
      },
      "Transcribe this audio recording to Spanish text. Return only the transcription, without any additional commentary or formatting. If no speech is detected, return 'NO_SPEECH'.",
    ];

    const response = await ai.models.generateContent({
      model: "gemini-2.5-flash",
      contents: contents,
      config: {
        temperature: 0.1, // Lower temperature for more consistent transcription
        maxOutputTokens: 1000,
      },
    });

    const transcript = response.text?.trim() || "";
    
    if (transcript === "NO_SPEECH" || transcript.length === 0) {
      throw new Error("No speech detected in audio");
    }

    // Basic validation of Spanish text
    if (transcript.length < 5) {
      throw new Error("Transcription too short, please speak more clearly");
    }

    return transcript;
  } catch (error: any) {
    console.error("Transcription error:", error);
    if (error.message === "No speech detected in audio" || 
        error.message === "Transcription too short, please speak more clearly") {
      throw error;
    }
    throw new Error("Failed to transcribe audio: " + (error.message || "Unknown error"));
  }
}

export async function analyzeRhetoric(
  transcript: string,
  difficulty: DifficultyLevel,
  mode: string,
  topic?: string
): Promise<{
  overallScore: number;
  structure: { score: number; feedback: string };
  clarity: { score: number; feedback: string };
  fluency: { score: number; feedback: string };
  suggestions: string[];
}> {
  try {
    const difficultyInstructions = {
      relaxed: "Be encouraging and focus on positive aspects. Provide gentle suggestions.",
      moderate: "Provide balanced feedback with both strengths and areas for improvement.",
      demanding: "Be thorough and critical. Provide detailed analysis and specific improvement areas.",
    };

    const systemPrompt = `You are an expert rhetoric and public speaking coach. Analyze the following speech transcript and provide detailed feedback.

Difficulty level: ${difficulty}
Instructions: ${difficultyInstructions[difficulty]}
Practice mode: ${mode}
${topic ? `Topic: ${topic}` : ""}

Provide scores (0-100) and feedback for:
1. Structure - How well-organized and logical the arguments are
2. Clarity - How clear and understandable the message is
3. Fluency - How smooth and natural the delivery sounds

Also provide:
- An overall score (weighted average)
- 3-5 specific, actionable suggestions for improvement

Respond in JSON format with the following structure:
{
  "overallScore": number,
  "structure": { "score": number, "feedback": string },
  "clarity": { "score": number, "feedback": string },
  "fluency": { "score": number, "feedback": string },
  "suggestions": string[]
}`;

    const response = await ai.models.generateContent({
      model: "gemini-2.5-pro",
      config: {
        systemInstruction: systemPrompt,
        responseMimeType: "application/json",
        responseSchema: {
          type: "object",
          properties: {
            overallScore: { type: "number" },
            structure: {
              type: "object",
              properties: {
                score: { type: "number" },
                feedback: { type: "string" },
              },
              required: ["score", "feedback"],
            },
            clarity: {
              type: "object",
              properties: {
                score: { type: "number" },
                feedback: { type: "string" },
              },
              required: ["score", "feedback"],
            },
            fluency: {
              type: "object",
              properties: {
                score: { type: "number" },
                feedback: { type: "string" },
              },
              required: ["score", "feedback"],
            },
            suggestions: {
              type: "array",
              items: { type: "string" },
            },
          },
          required: ["overallScore", "structure", "clarity", "fluency", "suggestions"],
        },
      },
      contents: transcript,
    });

    const rawJson = response.text;
    if (!rawJson) {
      throw new Error("Empty response from Gemini");
    }

    const analysis = JSON.parse(rawJson);
    return analysis;
  } catch (error) {
    console.error("Rhetoric analysis error:", error);
    throw new Error("Failed to analyze rhetoric");
  }
}

export function detectFillerWords(transcript: string): {
  count: number;
  examples: string[];
} {
  const fillerPatterns = [
    /\beh+\b/gi,
    /\bum+\b/gi,
    /\buh+\b/gi,
    /\bah+\b/gi,
    /\ber+\b/gi,
    /\blike\b/gi,
    /\byou know\b/gi,
    /\bbasically\b/gi,
    /\bactually\b/gi,
    /\bsort of\b/gi,
    /\bkind of\b/gi,
  ];

  const found: string[] = [];
  const uniqueFillers = new Set<string>();

  fillerPatterns.forEach((pattern) => {
    const matches = transcript.match(pattern);
    if (matches) {
      matches.forEach((match) => {
        found.push(match);
        uniqueFillers.add(match.toLowerCase());
      });
    }
  });

  return {
    count: found.length,
    examples: Array.from(uniqueFillers).slice(0, 5),
  };
}

export function analyzePauses(transcript: string): {
  longPausesCount: number;
  averageGapSeconds: number;
} {
  const sentences = transcript.split(/[.!?]+/).filter((s) => s.trim().length > 0);
  const words = transcript.split(/\s+/).filter((w) => w.trim().length > 0);

  if (words.length === 0) {
    return { longPausesCount: 0, averageGapSeconds: 0 };
  }

  const longPausesCount = Math.max(0, sentences.length - Math.floor(words.length / 15));

  const averageWordsPerSentence = words.length / Math.max(1, sentences.length);
  const estimatedGap = averageWordsPerSentence > 20 ? 0.8 : 0.5;

  return {
    longPausesCount,
    averageGapSeconds: Math.round(estimatedGap * 10) / 10,
  };
}
