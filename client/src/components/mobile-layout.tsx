import { Home, History, Settings, TrendingUp } from "lucide-react";
import { Link, useLocation } from "wouter";
import { cn } from "@/lib/utils";

type MobileLayoutProps = {
  children: React.ReactNode;
  showNav?: boolean;
};

export function MobileLayout({ children, showNav = true }: MobileLayoutProps) {
  const [location] = useLocation();

  const navItems = [
    { path: "/", icon: Home, label: "Inicio" },
    { path: "/progress", icon: TrendingUp, label: "Progreso" },
    { path: "/history", icon: History, label: "Historial" },
    { path: "/settings", icon: Settings, label: "Ajustes" },
  ];

  return (
    <div className="flex flex-col h-screen bg-background">
      <main className="flex-1 overflow-y-auto pb-20">{children}</main>
      
      {showNav && (
        <nav
          className="fixed bottom-0 left-0 right-0 h-16 bg-card border-t border-card-border flex items-center justify-around px-4 z-50"
          style={{ paddingBottom: "env(safe-area-inset-bottom)" }}
        >
          {navItems.map((item) => {
            const Icon = item.icon;
            const isActive = location === item.path;
            
            return (
              <Link key={item.path} href={item.path}>
                <span
                  data-testid={`nav-${item.label.toLowerCase()}`}
                  className={cn(
                    "flex flex-col items-center justify-center gap-0.5 px-3 py-1 rounded-lg transition-colors min-w-16 cursor-pointer",
                    isActive
                      ? "text-primary"
                      : "text-muted-foreground hover-elevate active-elevate-2"
                  )}
                >
                  <Icon className={cn("w-5 h-5", isActive && "fill-primary/20")} />
                  <span className="text-xs font-medium">{item.label}</span>
                </span>
              </Link>
            );
          })}
        </nav>
      )}
    </div>
  );
}
