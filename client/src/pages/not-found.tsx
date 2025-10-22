import { useLocation } from "wouter";
import { Button } from "@/components/ui/button";
import { Card, CardContent } from "@/components/ui/card";
import { Home, AlertCircle } from "lucide-react";

export default function NotFound() {
  const [, setLocation] = useLocation();

  return (
    <div className="min-h-screen bg-background flex items-center justify-center p-4">
      <Card className="max-w-md w-full">
        <CardContent className="p-12 text-center">
          <AlertCircle className="w-20 h-20 text-muted-foreground mx-auto mb-6 opacity-50" />
          <h1 className="text-4xl font-bold text-foreground mb-2">404</h1>
          <h2 className="text-xl font-semibold text-foreground mb-3">
            Página no encontrada
          </h2>
          <p className="text-sm text-muted-foreground mb-8">
            La página que buscas no existe o ha sido movida.
          </p>
          <Button
            onClick={() => setLocation("/")}
            className="w-full"
            data-testid="button-home"
          >
            <Home className="w-4 h-4 mr-2" />
            Volver al Inicio
          </Button>
        </CardContent>
      </Card>
    </div>
  );
}
