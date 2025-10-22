import { MobileLayout } from "@/components/mobile-layout";
import { ThemeToggle } from "@/components/theme-toggle";
import { useTheme } from "@/components/theme-provider";
import { Card, CardContent } from "@/components/ui/card";
import { Button } from "@/components/ui/button";
import { Switch } from "@/components/ui/switch";
import { Label } from "@/components/ui/label";
import {
  Palette,
  Trash2,
  Info,
  AlertTriangle,
} from "lucide-react";
import { useState } from "react";
import { useToast } from "@/hooks/use-toast";
import {
  AlertDialog,
  AlertDialogAction,
  AlertDialogCancel,
  AlertDialogContent,
  AlertDialogDescription,
  AlertDialogFooter,
  AlertDialogHeader,
  AlertDialogTitle,
  AlertDialogTrigger,
} from "@/components/ui/alert-dialog";

export default function Settings() {
  const { theme } = useTheme();
  const { toast } = useToast();
  const [notifications, setNotifications] = useState(true);

  const handleClearHistory = () => {
    localStorage.removeItem("practiceSessions");
    toast({
      title: "Historial eliminado",
      description: "Todas tus sesiones han sido eliminadas correctamente.",
    });
  };

  return (
    <MobileLayout>
      <div className="min-h-screen bg-background">
        <header className="sticky top-0 z-40 bg-background/95 backdrop-blur-sm border-b border-border">
          <div className="flex items-center justify-between p-4">
            <div>
              <h1 className="text-2xl font-bold text-foreground">Ajustes</h1>
              <p className="text-sm text-muted-foreground">Personaliza la app</p>
            </div>
          </div>
        </header>

        <div className="px-4 py-6 space-y-6 max-w-md mx-auto">
          <div>
            <h2 className="text-sm font-semibold text-muted-foreground uppercase tracking-wide mb-3">
              Apariencia
            </h2>
            <Card>
              <CardContent className="p-4">
                <div className="flex items-center justify-between">
                  <div className="flex items-center gap-3">
                    <Palette className="w-5 h-5 text-muted-foreground" />
                    <div>
                      <Label className="text-sm font-medium text-foreground">
                        Modo oscuro
                      </Label>
                      <p className="text-xs text-muted-foreground">
                        Tema {theme === "dark" ? "oscuro" : "claro"} activado
                      </p>
                    </div>
                  </div>
                  <ThemeToggle />
                </div>
              </CardContent>
            </Card>
          </div>

          <div>
            <h2 className="text-sm font-semibold text-muted-foreground uppercase tracking-wide mb-3">
              Notificaciones
            </h2>
            <Card>
              <CardContent className="p-4">
                <div className="flex items-center justify-between">
                  <div className="flex-1">
                    <Label htmlFor="notifications" className="text-sm font-medium text-foreground">
                      Recordatorios diarios
                    </Label>
                    <p className="text-xs text-muted-foreground">
                      Recibe recordatorios para practicar
                    </p>
                  </div>
                  <Switch
                    id="notifications"
                    checked={notifications}
                    onCheckedChange={setNotifications}
                    data-testid="switch-notifications"
                  />
                </div>
              </CardContent>
            </Card>
          </div>

          <div>
            <h2 className="text-sm font-semibold text-muted-foreground uppercase tracking-wide mb-3">
              Datos
            </h2>
            <Card>
              <CardContent className="p-4">
                <AlertDialog>
                  <AlertDialogTrigger asChild>
                    <Button
                      variant="ghost"
                      className="w-full justify-start text-destructive hover:text-destructive hover:bg-destructive/10 p-0 h-auto"
                      data-testid="button-clear-history"
                    >
                      <div className="flex items-center gap-3">
                        <Trash2 className="w-5 h-5" />
                        <div className="text-left">
                          <p className="text-sm font-medium">Eliminar historial</p>
                          <p className="text-xs text-muted-foreground">
                            Borra todas tus sesiones guardadas
                          </p>
                        </div>
                      </div>
                    </Button>
                  </AlertDialogTrigger>
                  <AlertDialogContent>
                    <AlertDialogHeader>
                      <AlertDialogTitle className="flex items-center gap-2">
                        <AlertTriangle className="w-5 h-5 text-destructive" />
                        ¿Eliminar historial?
                      </AlertDialogTitle>
                      <AlertDialogDescription>
                        Esta acción no se puede deshacer. Se eliminarán todas tus sesiones
                        de práctica y resultados guardados de forma permanente.
                      </AlertDialogDescription>
                    </AlertDialogHeader>
                    <AlertDialogFooter>
                      <AlertDialogCancel>Cancelar</AlertDialogCancel>
                      <AlertDialogAction
                        onClick={handleClearHistory}
                        className="bg-destructive text-destructive-foreground hover:bg-destructive/90"
                        data-testid="button-confirm-clear"
                      >
                        Eliminar
                      </AlertDialogAction>
                    </AlertDialogFooter>
                  </AlertDialogContent>
                </AlertDialog>
              </CardContent>
            </Card>
          </div>

          <div>
            <h2 className="text-sm font-semibold text-muted-foreground uppercase tracking-wide mb-3">
              Acerca de
            </h2>
            <Card>
              <CardContent className="p-4">
                <div className="flex items-start gap-3">
                  <Info className="w-5 h-5 text-muted-foreground mt-0.5" />
                  <div>
                    <p className="text-sm font-medium text-foreground mb-1">
                      RhetoricPro v1.0
                    </p>
                    <p className="text-xs text-muted-foreground leading-relaxed">
                      Mejora tu retórica, dialéctica y elocuencia con práctica personalizada
                      y feedback instantáneo de IA. Desarrollado para ayudarte a comunicar
                      con confianza y claridad.
                    </p>
                  </div>
                </div>
              </CardContent>
            </Card>
          </div>
        </div>
      </div>
    </MobileLayout>
  );
}
