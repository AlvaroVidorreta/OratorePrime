import { useState, useEffect } from "react";
import { useLocation } from "wouter";
import { MobileLayout } from "@/components/mobile-layout";
import { Button } from "@/components/ui/button";
import { Card, CardContent } from "@/components/ui/card";
import { Input } from "@/components/ui/input";
import { Label } from "@/components/ui/label";
import { ArrowLeft } from "lucide-react";
import {
  practiceModeConfig,
  difficultyConfig,
  durationConfig,
  type PracticeMode,
  type DifficultyLevel,
  type Duration,
} from "@shared/schema";
import { cn } from "@/lib/utils";

export default function PracticeSetup() {
  const [location, setLocation] = useLocation();
  const searchParams = new URLSearchParams(window.location.search);
  const initialMode = (searchParams.get("mode") as PracticeMode) || "free";

  const [mode, setMode] = useState<PracticeMode>(initialMode);
  const [duration, setDuration] = useState<Duration>("5");
  const [difficulty, setDifficulty] = useState<DifficultyLevel>("moderate");
  const [topic, setTopic] = useState("");

  const modeConfig = practiceModeConfig[mode];
  const durations: Duration[] = ["3", "5", "10"];
  const difficulties: DifficultyLevel[] = ["relaxed", "moderate", "demanding"];

  const handleBegin = () => {
    const config = {
      mode,
      duration,
      difficulty,
      topic: modeConfig.requiresTopic ? topic : undefined,
    };
    localStorage.setItem("currentPracticeConfig", JSON.stringify(config));
    setLocation("/practice");
  };

  const canBegin = !modeConfig.requiresTopic || topic.trim().length > 0;

  return (
    <MobileLayout showNav={false}>
      <div className="min-h-screen bg-background">
        <header className="sticky top-0 z-40 bg-background/95 backdrop-blur-sm border-b border-border">
          <div className="flex items-center gap-3 p-4">
            <Button
              variant="ghost"
              size="icon"
              onClick={() => setLocation("/")}
              data-testid="button-back"
            >
              <ArrowLeft className="w-5 h-5" />
            </Button>
            <div>
              <h1 className="text-lg font-bold text-foreground">Configurar Práctica</h1>
              <p className="text-xs text-muted-foreground">{modeConfig.title}</p>
            </div>
          </div>
        </header>

        <div className="px-4 py-6 space-y-6 max-w-md mx-auto pb-24">
          <Card>
            <CardContent className="p-6">
              <Label className="text-sm font-semibold text-foreground mb-3 block">
                Duración
              </Label>
              <div className="flex gap-2">
                {durations.map((d) => (
                  <button
                    key={d}
                    onClick={() => setDuration(d)}
                    data-testid={`button-duration-${d}`}
                    className={cn(
                      "flex-1 py-3 rounded-lg font-semibold transition-all border",
                      duration === d
                        ? "bg-primary text-primary-foreground border-primary"
                        : "bg-card text-foreground border-card-border hover-elevate active-elevate-2"
                    )}
                  >
                    {durationConfig[d].label}
                  </button>
                ))}
              </div>
            </CardContent>
          </Card>

          {modeConfig.requiresTopic && (
            <Card>
              <CardContent className="p-6">
                <Label htmlFor="topic" className="text-sm font-semibold text-foreground mb-3 block">
                  Tema de práctica
                </Label>
                <Input
                  id="topic"
                  placeholder="Escribe sobre qué quieres hablar..."
                  value={topic}
                  onChange={(e) => setTopic(e.target.value)}
                  className="w-full"
                  data-testid="input-topic"
                />
                <p className="text-xs text-muted-foreground mt-2">
                  Elige un tema que te interese o te desafíe
                </p>
              </CardContent>
            </Card>
          )}

          <Card>
            <CardContent className="p-6">
              <Label className="text-sm font-semibold text-foreground mb-3 block">
                Nivel de exigencia
              </Label>
              <div className="space-y-2">
                {difficulties.map((d) => (
                  <button
                    key={d}
                    onClick={() => setDifficulty(d)}
                    data-testid={`button-difficulty-${d}`}
                    className={cn(
                      "w-full p-4 rounded-lg text-left transition-all border",
                      difficulty === d
                        ? "bg-primary/10 border-primary text-foreground"
                        : "bg-card border-card-border hover-elevate active-elevate-2"
                    )}
                  >
                    <div className="flex items-center justify-between">
                      <div>
                        <p className="font-semibold text-foreground">
                          {difficultyConfig[d].label}
                        </p>
                        <p className="text-xs text-muted-foreground">
                          {difficultyConfig[d].description}
                        </p>
                      </div>
                      {difficulty === d && (
                        <div className="w-5 h-5 rounded-full bg-primary flex items-center justify-center">
                          <div className="w-2 h-2 rounded-full bg-white" />
                        </div>
                      )}
                    </div>
                  </button>
                ))}
              </div>
            </CardContent>
          </Card>
        </div>

        <div
          className="fixed bottom-0 left-0 right-0 p-4 bg-background/95 backdrop-blur-sm border-t border-border"
          style={{ paddingBottom: "calc(1rem + env(safe-area-inset-bottom))" }}
        >
          <Button
            className="w-full"
            size="lg"
            onClick={handleBegin}
            disabled={!canBegin}
            data-testid="button-begin-practice"
          >
            Comenzar Práctica
          </Button>
        </div>
      </div>
    </MobileLayout>
  );
}
