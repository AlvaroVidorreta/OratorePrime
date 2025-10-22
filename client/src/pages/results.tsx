import { useLocation, useRoute } from "wouter";
import { MobileLayout } from "@/components/mobile-layout";
import { Button } from "@/components/ui/button";
import { Card, CardContent, CardHeader, CardTitle } from "@/components/ui/card";
import { Badge } from "@/components/ui/badge";
import { Progress } from "@/components/ui/progress";
import {
  ArrowLeft,
  TrendingUp,
  MessageCircle,
  Clock,
  CheckCircle2,
  Lightbulb,
  Loader2,
} from "lucide-react";
import { practiceModeConfig, type PracticeSession } from "@shared/schema";
import { useQuery } from "@tanstack/react-query";

export default function Results() {
  const [, params] = useRoute("/results/:id");
  const [, setLocation] = useLocation();

  const { data: session, isLoading } = useQuery<PracticeSession>({
    queryKey: ["/api/practice/sessions", params?.id],
    enabled: !!params?.id,
  });

  if (!params?.id) {
    setLocation("/");
    return null;
  }

  if (isLoading) {
    return (
      <MobileLayout showNav={false}>
        <div className="min-h-screen bg-background flex items-center justify-center">
          <div className="text-center">
            <Loader2 className="w-12 h-12 text-primary animate-spin mx-auto mb-4" />
            <p className="text-sm text-muted-foreground">Cargando resultados...</p>
          </div>
        </div>
      </MobileLayout>
    );
  }

  if (!session) {
    setLocation("/");
    return null;
  }

  const getScoreColor = (score: number) => {
    if (score >= 80) return "text-green-600 dark:text-green-400";
    if (score >= 60) return "text-yellow-600 dark:text-yellow-400";
    return "text-red-600 dark:text-red-400";
  };

  const getScoreLabel = (score: number) => {
    if (score >= 90) return "Excelente";
    if (score >= 80) return "Muy Bien";
    if (score >= 70) return "Bien";
    if (score >= 60) return "Regular";
    return "Necesita Mejorar";
  };

  return (
    <MobileLayout showNav={false}>
      <div className="min-h-screen bg-background pb-20">
        <header className="sticky top-0 z-40 bg-background/95 backdrop-blur-sm border-b border-border">
          <div className="flex items-center gap-3 p-4">
            <Button
              variant="ghost"
              size="icon"
              onClick={() => setLocation("/")}
              data-testid="button-back-home"
            >
              <ArrowLeft className="w-5 h-5" />
            </Button>
            <div>
              <h1 className="text-lg font-bold text-foreground">Resultados</h1>
              <p className="text-xs text-muted-foreground">
                {practiceModeConfig[session.mode]?.title}
              </p>
            </div>
          </div>
        </header>

        <div className="px-4 py-6 space-y-6 max-w-md mx-auto">
          <Card className="bg-gradient-to-br from-primary/10 to-primary/5 border-primary/20">
            <CardContent className="p-8 text-center">
              <div className="mb-4">
                <p className="text-sm text-muted-foreground mb-2">Puntuación General</p>
                <p className={`text-6xl font-bold ${getScoreColor(session.feedback?.overallScore || 0)}`}>
                  {session.feedback?.overallScore || 0}
                </p>
                <p className="text-lg font-semibold text-foreground mt-2">
                  {getScoreLabel(session.feedback?.overallScore || 0)}
                </p>
              </div>
              <div className="flex items-center justify-center gap-2 text-sm text-muted-foreground">
                <Clock className="w-4 h-4" />
                <span>{session.duration} minutos</span>
                <span>•</span>
                <span>{new Date(session.createdAt).toLocaleDateString("es-ES")}</span>
              </div>
            </CardContent>
          </Card>

          <div>
            <h2 className="text-lg font-bold text-foreground mb-4">Tus Métricas</h2>
            <div className="grid grid-cols-2 gap-4">
              <Card data-testid="card-metric-structure">
                <CardContent className="p-4 text-center">
                  <TrendingUp className="w-8 h-8 text-primary mx-auto mb-2" />
                  <p className="text-2xl font-bold text-foreground">
                    {session.feedback?.structure.score || 0}
                  </p>
                  <p className="text-xs text-muted-foreground">Estructura</p>
                </CardContent>
              </Card>

              <Card data-testid="card-metric-clarity">
                <CardContent className="p-4 text-center">
                  <MessageCircle className="w-8 h-8 text-primary mx-auto mb-2" />
                  <p className="text-2xl font-bold text-foreground">
                    {session.feedback?.clarity.score || 0}
                  </p>
                  <p className="text-xs text-muted-foreground">Claridad</p>
                </CardContent>
              </Card>

              <Card data-testid="card-metric-fluency">
                <CardContent className="p-4 text-center">
                  <CheckCircle2 className="w-8 h-8 text-primary mx-auto mb-2" />
                  <p className="text-2xl font-bold text-foreground">
                    {session.feedback?.fluency.score || 0}
                  </p>
                  <p className="text-xs text-muted-foreground">Fluidez</p>
                </CardContent>
              </Card>

              <Card data-testid="card-metric-filler-words">
                <CardContent className="p-4 text-center">
                  <div className="w-8 h-8 rounded-full bg-destructive/20 flex items-center justify-center mx-auto mb-2">
                    <span className="text-lg font-bold text-destructive">
                      {session.feedback?.fillerWords.count || 0}
                    </span>
                  </div>
                  <p className="text-xs text-muted-foreground">Muletillas</p>
                </CardContent>
              </Card>
            </div>
          </div>

          {session.feedback?.pauses && (
            <Card>
              <CardHeader>
                <CardTitle className="text-base">Análisis de Pausas</CardTitle>
              </CardHeader>
              <CardContent className="space-y-3">
                <div>
                  <div className="flex items-center justify-between mb-2">
                    <span className="text-sm text-muted-foreground">Pausas largas</span>
                    <span className="text-sm font-semibold text-foreground">
                      {session.feedback.pauses.longPausesCount}
                    </span>
                  </div>
                  <Progress 
                    value={Math.min(100, session.feedback.pauses.longPausesCount * 10)} 
                    className="h-2"
                  />
                </div>
                <div>
                  <div className="flex items-center justify-between mb-2">
                    <span className="text-sm text-muted-foreground">Pausa promedio</span>
                    <span className="text-sm font-semibold text-foreground">
                      {session.feedback.pauses.averageGapSeconds.toFixed(1)}s
                    </span>
                  </div>
                </div>
              </CardContent>
            </Card>
          )}

          {session.transcript && (
            <Card>
              <CardHeader>
                <CardTitle className="text-base">Transcripción</CardTitle>
              </CardHeader>
              <CardContent>
                <p className="text-sm text-foreground leading-relaxed whitespace-pre-wrap">
                  {session.transcript}
                </p>
              </CardContent>
            </Card>
          )}

          {session.feedback?.structure.feedback && (
            <Card>
              <CardHeader>
                <CardTitle className="text-base flex items-center gap-2">
                  <TrendingUp className="w-5 h-5 text-primary" />
                  Estructura Argumentativa
                </CardTitle>
              </CardHeader>
              <CardContent>
                <p className="text-sm text-muted-foreground">
                  {session.feedback.structure.feedback}
                </p>
              </CardContent>
            </Card>
          )}

          {session.feedback?.clarity.feedback && (
            <Card>
              <CardHeader>
                <CardTitle className="text-base flex items-center gap-2">
                  <MessageCircle className="w-5 h-5 text-primary" />
                  Claridad y Coherencia
                </CardTitle>
              </CardHeader>
              <CardContent>
                <p className="text-sm text-muted-foreground">
                  {session.feedback.clarity.feedback}
                </p>
              </CardContent>
            </Card>
          )}

          {session.feedback?.fluency.feedback && (
            <Card>
              <CardHeader>
                <CardTitle className="text-base flex items-center gap-2">
                  <CheckCircle2 className="w-5 h-5 text-primary" />
                  Fluidez
                </CardTitle>
              </CardHeader>
              <CardContent>
                <p className="text-sm text-muted-foreground">
                  {session.feedback.fluency.feedback}
                </p>
              </CardContent>
            </Card>
          )}

          {session.feedback?.suggestions && session.feedback.suggestions.length > 0 && (
            <Card className="bg-accent/50 border-accent">
              <CardHeader>
                <CardTitle className="text-base flex items-center gap-2">
                  <Lightbulb className="w-5 h-5 text-primary" />
                  Sugerencias de Mejora
                </CardTitle>
              </CardHeader>
              <CardContent>
                <ul className="space-y-2">
                  {session.feedback.suggestions.map((suggestion, index) => (
                    <li key={index} className="text-sm text-foreground flex items-start gap-2">
                      <span className="text-primary mt-0.5">•</span>
                      <span>{suggestion}</span>
                    </li>
                  ))}
                </ul>
              </CardContent>
            </Card>
          )}

          <div className="space-y-3">
            <Button
              className="w-full"
              size="lg"
              onClick={() => setLocation("/practice-setup")}
              data-testid="button-practice-again"
            >
              Practicar de Nuevo
            </Button>
            <Button
              variant="outline"
              className="w-full"
              onClick={() => setLocation("/")}
              data-testid="button-save-exit"
            >
              Volver al Inicio
            </Button>
          </div>
        </div>
      </div>
    </MobileLayout>
  );
}
