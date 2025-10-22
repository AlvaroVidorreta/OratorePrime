import { useLocation } from "wouter";
import { MobileLayout } from "@/components/mobile-layout";
import { ThemeToggle } from "@/components/theme-toggle";
import { Card, CardContent } from "@/components/ui/card";
import { Badge } from "@/components/ui/badge";
import { Clock, Calendar, Loader2 } from "lucide-react";
import { practiceModeConfig, type PracticeSession, type PracticeMode } from "@shared/schema";
import { cn } from "@/lib/utils";
import { useQuery } from "@tanstack/react-query";

export default function History() {
  const [, setLocation] = useLocation();

  const { data: sessions = [], isLoading } = useQuery<PracticeSession[]>({
    queryKey: ["/api/practice/sessions"],
  });

  const groupSessionsByDate = (sessions: PracticeSession[]) => {
    const groups: { [key: string]: PracticeSession[] } = {};
    
    sessions.forEach((session) => {
      const date = new Date(session.createdAt);
      const key = date.toLocaleDateString("es-ES", {
        year: "numeric",
        month: "long",
        day: "numeric",
      });
      
      if (!groups[key]) {
        groups[key] = [];
      }
      groups[key].push(session);
    });
    
    return groups;
  };

  const groupedSessions = groupSessionsByDate(sessions);

  return (
    <MobileLayout>
      <div className="min-h-screen bg-background">
        <header className="sticky top-0 z-40 bg-background/95 backdrop-blur-sm border-b border-border">
          <div className="flex items-center justify-between p-4">
            <div>
              <h1 className="text-2xl font-bold text-foreground">Historial</h1>
              <p className="text-sm text-muted-foreground">
                {sessions.length} {sessions.length === 1 ? "sesión" : "sesiones"}
              </p>
            </div>
            <ThemeToggle />
          </div>
        </header>

        <div className="px-4 py-6 space-y-6 max-w-md mx-auto">
          {isLoading ? (
            <div className="text-center py-12">
              <Loader2 className="w-12 h-12 text-primary animate-spin mx-auto mb-4" />
              <p className="text-sm text-muted-foreground">Cargando historial...</p>
            </div>
          ) : sessions.length === 0 ? (
            <Card className="border-dashed">
              <CardContent className="p-12 text-center">
                <Calendar className="w-16 h-16 text-muted-foreground mx-auto mb-4 opacity-50" />
                <h3 className="font-semibold text-foreground mb-2">
                  No hay sesiones todavía
                </h3>
                <p className="text-sm text-muted-foreground">
                  Comienza tu primera práctica para ver tu historial aquí
                </p>
              </CardContent>
            </Card>
          ) : (
            Object.entries(groupedSessions).map(([date, dateSessions]) => (
              <div key={date}>
                <div className="flex items-center gap-2 mb-3">
                  <Calendar className="w-4 h-4 text-muted-foreground" />
                  <h2 className="text-sm font-semibold text-muted-foreground uppercase tracking-wide">
                    {date}
                  </h2>
                </div>
                
                <div className="space-y-3">
                  {dateSessions.map((session) => (
                    <Card
                      key={session.id}
                      className="hover-elevate cursor-pointer"
                      onClick={() => setLocation(`/results/${session.id}`)}
                      data-testid={`card-history-session-${session.id}`}
                    >
                      <CardContent className="p-4">
                        <div className="flex items-start justify-between mb-3">
                          <div className="flex-1">
                            <div className="flex items-center gap-2 mb-2">
                              <Badge variant="secondary">
                                {practiceModeConfig[session.mode as PracticeMode]?.title || session.mode}
                              </Badge>
                              <span className="text-xs text-muted-foreground flex items-center gap-1">
                                <Clock className="w-3 h-3" />
                                {session.duration} min
                              </span>
                            </div>
                            
                            {session.topic && (
                              <p className="text-sm text-foreground mb-2 line-clamp-1">
                                {session.topic}
                              </p>
                            )}
                            
                            <p className="text-xs text-muted-foreground">
                              {new Date(session.createdAt).toLocaleTimeString("es-ES", {
                                hour: "2-digit",
                                minute: "2-digit",
                              })}
                            </p>
                          </div>
                          
                          {session.feedback && (
                            <div className="text-right ml-4">
                              <p className={cn(
                                "text-3xl font-bold",
                                session.feedback.overallScore >= 80
                                  ? "text-green-600 dark:text-green-400"
                                  : session.feedback.overallScore >= 60
                                  ? "text-yellow-600 dark:text-yellow-400"
                                  : "text-red-600 dark:text-red-400"
                              )}>
                                {session.feedback.overallScore}
                              </p>
                              <p className="text-xs text-muted-foreground">puntos</p>
                            </div>
                          )}
                        </div>
                        
                        {session.feedback && (
                          <div className="grid grid-cols-3 gap-2 pt-3 border-t border-card-border">
                            <div className="text-center">
                              <p className="text-lg font-semibold text-foreground">
                                {session.feedback.structure.score}
                              </p>
                              <p className="text-xs text-muted-foreground">Estructura</p>
                            </div>
                            <div className="text-center">
                              <p className="text-lg font-semibold text-foreground">
                                {session.feedback.clarity.score}
                              </p>
                              <p className="text-xs text-muted-foreground">Claridad</p>
                            </div>
                            <div className="text-center">
                              <p className="text-lg font-semibold text-foreground">
                                {session.feedback.fluency.score}
                              </p>
                              <p className="text-xs text-muted-foreground">Fluidez</p>
                            </div>
                          </div>
                        )}
                      </CardContent>
                    </Card>
                  ))}
                </div>
              </div>
            ))
          )}
        </div>
      </div>
    </MobileLayout>
  );
}
