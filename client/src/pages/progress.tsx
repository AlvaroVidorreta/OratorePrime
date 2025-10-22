import { useState } from "react";
import { MobileLayout } from "@/components/mobile-layout";
import { ThemeToggle } from "@/components/theme-toggle";
import { Card, CardContent, CardHeader, CardTitle } from "@/components/ui/card";
import { Progress } from "@/components/ui/progress";
import {
  TrendingUp,
  MessageCircle,
  CheckCircle2,
  Flame,
  Target,
  Award,
} from "lucide-react";
import { type PracticeSession } from "@shared/schema";
import { useQuery } from "@tanstack/react-query";

export default function ProgressPage() {
  const [streak] = useState(7);

  const { data: sessions = [] } = useQuery<PracticeSession[]>({
    queryKey: ["/api/practice/sessions"],
  });

  const calculateAverages = () => {
    if (sessions.length === 0) return { structure: 0, clarity: 0, fluency: 0, overall: 0 };

    const totals = sessions.reduce(
      (acc, session) => {
        if (session.feedback) {
          acc.structure += session.feedback.structure.score;
          acc.clarity += session.feedback.clarity.score;
          acc.fluency += session.feedback.fluency.score;
          acc.overall += session.feedback.overallScore;
        }
        return acc;
      },
      { structure: 0, clarity: 0, fluency: 0, overall: 0 }
    );

    return {
      structure: Math.round(totals.structure / sessions.length),
      clarity: Math.round(totals.clarity / sessions.length),
      fluency: Math.round(totals.fluency / sessions.length),
      overall: Math.round(totals.overall / sessions.length),
    };
  };

  const averages = calculateAverages();
  const totalMinutes = sessions.reduce((acc, s) => acc + parseInt(s.duration), 0);

  return (
    <MobileLayout>
      <div className="min-h-screen bg-background">
        <header className="sticky top-0 z-40 bg-background/95 backdrop-blur-sm border-b border-border">
          <div className="flex items-center justify-between p-4">
            <div>
              <h1 className="text-2xl font-bold text-foreground">Progreso</h1>
              <p className="text-sm text-muted-foreground">Tu evolución</p>
            </div>
            <ThemeToggle />
          </div>
        </header>

        <div className="px-4 py-6 space-y-6 max-w-md mx-auto">
          <div className="grid grid-cols-2 gap-4">
            <Card className="bg-gradient-to-br from-primary/10 to-primary/5 border-primary/20">
              <CardContent className="p-6 text-center">
                <Flame className="w-10 h-10 text-primary mx-auto mb-2" />
                <p className="text-3xl font-bold text-foreground">{streak}</p>
                <p className="text-sm text-muted-foreground">Racha de días</p>
              </CardContent>
            </Card>

            <Card>
              <CardContent className="p-6 text-center">
                <Target className="w-10 h-10 text-primary mx-auto mb-2" />
                <p className="text-3xl font-bold text-foreground">{sessions.length}</p>
                <p className="text-sm text-muted-foreground">Sesiones</p>
              </CardContent>
            </Card>

            <Card>
              <CardContent className="p-6 text-center">
                <Award className="w-10 h-10 text-primary mx-auto mb-2" />
                <p className="text-3xl font-bold text-foreground">{averages.overall}</p>
                <p className="text-sm text-muted-foreground">Promedio</p>
              </CardContent>
            </Card>

            <Card>
              <CardContent className="p-6 text-center">
                <div className="w-10 h-10 rounded-full bg-primary/20 flex items-center justify-center mx-auto mb-2">
                  <span className="text-lg font-bold text-primary">{totalMinutes}</span>
                </div>
                <p className="text-sm text-muted-foreground">Minutos</p>
              </CardContent>
            </Card>
          </div>

          <Card>
            <CardHeader>
              <CardTitle className="text-base">Habilidades Promedio</CardTitle>
            </CardHeader>
            <CardContent className="space-y-4">
              <div>
                <div className="flex items-center justify-between mb-2">
                  <div className="flex items-center gap-2">
                    <TrendingUp className="w-4 h-4 text-primary" />
                    <span className="text-sm font-medium text-foreground">Estructura</span>
                  </div>
                  <span className="text-sm font-semibold text-foreground">{averages.structure}%</span>
                </div>
                <Progress value={averages.structure} className="h-2" />
              </div>

              <div>
                <div className="flex items-center justify-between mb-2">
                  <div className="flex items-center gap-2">
                    <MessageCircle className="w-4 h-4 text-primary" />
                    <span className="text-sm font-medium text-foreground">Claridad</span>
                  </div>
                  <span className="text-sm font-semibold text-foreground">{averages.clarity}%</span>
                </div>
                <Progress value={averages.clarity} className="h-2" />
              </div>

              <div>
                <div className="flex items-center justify-between mb-2">
                  <div className="flex items-center gap-2">
                    <CheckCircle2 className="w-4 h-4 text-primary" />
                    <span className="text-sm font-medium text-foreground">Fluidez</span>
                  </div>
                  <span className="text-sm font-semibold text-foreground">{averages.fluency}%</span>
                </div>
                <Progress value={averages.fluency} className="h-2" />
              </div>
            </CardContent>
          </Card>

          {sessions.length === 0 && (
            <Card className="border-dashed">
              <CardContent className="p-12 text-center">
                <TrendingUp className="w-16 h-16 text-muted-foreground mx-auto mb-4 opacity-50" />
                <h3 className="font-semibold text-foreground mb-2">
                  Comienza tu primera práctica
                </h3>
                <p className="text-sm text-muted-foreground">
                  Tu progreso aparecerá aquí después de completar sesiones
                </p>
              </CardContent>
            </Card>
          )}
        </div>
      </div>
    </MobileLayout>
  );
}
