import { useState } from "react";
import { useLocation } from "wouter";
import { MobileLayout } from "@/components/mobile-layout";
import { ThemeToggle } from "@/components/theme-toggle";
import { Button } from "@/components/ui/button";
import { Card, CardContent } from "@/components/ui/card";
import { Badge } from "@/components/ui/badge";
import {
  MessageSquare,
  Shuffle,
  List,
  Scale,
  BookOpen,
  Flame,
  ChevronRight,
  Clock,
} from "lucide-react";
import { practiceModeConfig, type PracticeMode, type PracticeSession } from "@shared/schema";
import { cn } from "@/lib/utils";
import { useQuery } from "@tanstack/react-query";

export default function Home() {
  const [, setLocation] = useLocation();
  const [streak] = useState(7);

  const { data: allSessions = [] } = useQuery<PracticeSession[]>({
    queryKey: ["/api/practice/sessions"],
  });

  const recentSessions = allSessions.slice(0, 2);

  const practiceModes: PracticeMode[] = ["free", "random", "bullet", "debate", "explanation"];

  const getIcon = (iconName: string) => {
    switch (iconName) {
      case "MessageSquare":
        return MessageSquare;
      case "Shuffle":
        return Shuffle;
      case "List":
        return List;
      case "Scale":
        return Scale;
      case "BookOpen":
        return BookOpen;
      default:
        return MessageSquare;
    }
  };

  return (
    <MobileLayout>
      <div className="min-h-screen bg-background">
        <header className="sticky top-0 z-40 bg-background/95 backdrop-blur-sm border-b border-border">
          <div className="flex items-center justify-between p-4">
            <div>
              <h1 className="text-2xl font-bold text-foreground">RhetoricPro</h1>
              <p className="text-sm text-muted-foreground">Entrena tu elocuencia</p>
            </div>
            <ThemeToggle />
          </div>
        </header>

        <div className="px-4 py-6 space-y-6 max-w-md mx-auto">
          <Card className="bg-gradient-to-br from-primary/10 to-primary/5 border-primary/20">
            <CardContent className="p-6">
              <div className="flex items-center justify-between mb-4">
                <div className="flex items-center gap-3">
                  <div className="w-12 h-12 rounded-full bg-primary/20 flex items-center justify-center">
                    <Flame className="w-6 h-6 text-primary" />
                  </div>
                  <div>
                    <p className="text-3xl font-bold text-foreground">{streak}</p>
                    <p className="text-sm text-muted-foreground">días seguidos</p>
                  </div>
                </div>
                <Badge variant="secondary" className="text-xs">
                  ¡Sigue así!
                </Badge>
              </div>
              <Button
                className="w-full"
                size="lg"
                onClick={() => setLocation("/practice-setup")}
                data-testid="button-start-practice"
              >
                Comenzar Práctica
              </Button>
            </CardContent>
          </Card>

          <div>
            <div className="flex items-center justify-between mb-4">
              <h2 className="text-lg font-bold text-foreground">Elige tu modo</h2>
            </div>
            
            <div className="flex gap-3 overflow-x-auto pb-2 snap-x snap-mandatory scrollbar-hide">
              {practiceModes.map((mode) => {
                const config = practiceModeConfig[mode];
                const Icon = getIcon(config.icon);
                
                return (
                  <Card
                    key={mode}
                    className="flex-shrink-0 w-48 cursor-pointer hover-elevate active-elevate-2 snap-start"
                    onClick={() => setLocation(`/practice-setup?mode=${mode}`)}
                    data-testid={`card-mode-${mode}`}
                  >
                    <CardContent className="p-4">
                      <div className="flex items-start justify-between mb-3">
                        <div className="w-10 h-10 rounded-lg bg-primary/10 flex items-center justify-center">
                          <Icon className="w-5 h-5 text-primary" />
                        </div>
                      </div>
                      <h3 className="font-semibold text-foreground mb-1">{config.title}</h3>
                      <p className="text-xs text-muted-foreground line-clamp-2">
                        {config.description}
                      </p>
                    </CardContent>
                  </Card>
                );
              })}
            </div>
          </div>

          {recentSessions.length > 0 && (
            <div>
              <div className="flex items-center justify-between mb-4">
                <h2 className="text-lg font-bold text-foreground">Actividad reciente</h2>
                <Button
                  variant="ghost"
                  size="sm"
                  onClick={() => setLocation("/history")}
                  data-testid="button-view-all-history"
                >
                  Ver todo
                  <ChevronRight className="w-4 h-4 ml-1" />
                </Button>
              </div>
              
              <div className="space-y-3">
                {recentSessions.map((session: any, index: number) => (
                  <Card
                    key={session.id || index}
                    className="hover-elevate cursor-pointer"
                    onClick={() => setLocation(`/results/${session.id}`)}
                    data-testid={`card-recent-session-${index}`}
                  >
                    <CardContent className="p-4">
                      <div className="flex items-center justify-between">
                        <div className="flex-1">
                          <div className="flex items-center gap-2 mb-1">
                            <Badge variant="secondary" className="text-xs">
                              {practiceModeConfig[session.mode as PracticeMode]?.title || session.mode}
                            </Badge>
                            <span className="text-xs text-muted-foreground flex items-center gap-1">
                              <Clock className="w-3 h-3" />
                              {session.duration} min
                            </span>
                          </div>
                          <p className="text-sm text-muted-foreground">
                            {new Date(session.createdAt).toLocaleDateString("es-ES", {
                              day: "numeric",
                              month: "short",
                              hour: "2-digit",
                              minute: "2-digit",
                            })}
                          </p>
                        </div>
                        {session.feedback && (
                          <div className="text-right">
                            <p className="text-2xl font-bold text-primary">
                              {session.feedback.overallScore}
                            </p>
                            <p className="text-xs text-muted-foreground">puntos</p>
                          </div>
                        )}
                      </div>
                    </CardContent>
                  </Card>
                ))}
              </div>
            </div>
          )}
        </div>
      </div>
    </MobileLayout>
  );
}
