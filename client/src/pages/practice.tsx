import { useState, useEffect, useRef } from "react";
import { useLocation } from "wouter";
import { MobileLayout } from "@/components/mobile-layout";
import { Button } from "@/components/ui/button";
import { Card, CardContent } from "@/components/ui/card";
import { Mic, Square, X } from "lucide-react";
import { durationConfig, practiceModeConfig, type PracticeMode } from "@shared/schema";
import { cn } from "@/lib/utils";
import { useMutation } from "@tanstack/react-query";
import { apiRequest, queryClient } from "@/lib/queryClient";
import { useToast } from "@/hooks/use-toast";

export default function Practice() {
  const [, setLocation] = useLocation();
  const { toast } = useToast();
  const [config] = useState(() => {
    const stored = localStorage.getItem("currentPracticeConfig");
    return stored ? JSON.parse(stored) : null;
  });

  const [isRecording, setIsRecording] = useState(false);
  const [timeLeft, setTimeLeft] = useState(0);
  const [audioBlob, setAudioBlob] = useState<Blob | null>(null);
  const [waveformData, setWaveformData] = useState<number[]>(new Array(40).fill(0));

  const mediaRecorderRef = useRef<MediaRecorder | null>(null);
  const audioChunksRef = useRef<Blob[]>([]);
  const audioContextRef = useRef<AudioContext | null>(null);
  const analyserRef = useRef<AnalyserNode | null>(null);
  const animationFrameRef = useRef<number | null>(null);

  useEffect(() => {
    if (!config) {
      setLocation("/");
      return;
    }
    setTimeLeft(durationConfig[config.duration as keyof typeof durationConfig].seconds);
  }, [config, setLocation]);

  const analyzeMutation = useMutation({
    mutationFn: async (audioData: string) => {
      // Validate audio data before sending
      if (!audioData || audioData.length < 1000) {
        throw new Error("Audio data is too short or invalid");
      }

      return await apiRequest("POST", "/api/practice/analyze", {
        ...config,
        audioData,
      });
    },
    onSuccess: (data) => {
      queryClient.invalidateQueries({ queryKey: ["/api/practice/sessions"] });
      queryClient.invalidateQueries({ queryKey: ["/api/practice/stats"] });
      setLocation(`/results/${data.id}`);
    },
    onError: (error: any) => {
      console.error("Analysis error:", error);
      
      let errorMessage = "No se pudo procesar tu grabación. Inténtalo de nuevo.";
      
      if (error.message?.includes("No speech detected")) {
        errorMessage = "No se detectó voz en la grabación. Asegúrate de hablar claramente.";
      } else if (error.message?.includes("too short")) {
        errorMessage = "La grabación es muy corta. Habla por más tiempo.";
      } else if (error.message?.includes("GEMINI_API_KEY")) {
        errorMessage = "Error de configuración del servidor. Contacta al administrador.";
      }

      toast({
        title: "Error al analizar",
        description: errorMessage,
        variant: "destructive",
      });
    },
  });

  const startRecording = async () => {
    try {
      const stream = await navigator.mediaDevices.getUserMedia({ audio: true });
      
      audioContextRef.current = new AudioContext();
      const source = audioContextRef.current.createMediaStreamSource(stream);
      analyserRef.current = audioContextRef.current.createAnalyser();
      analyserRef.current.fftSize = 256;
      source.connect(analyserRef.current);

      const mediaRecorder = new MediaRecorder(stream);
      mediaRecorderRef.current = mediaRecorder;
      audioChunksRef.current = [];

      mediaRecorder.ondataavailable = (event) => {
        if (event.data.size > 0) {
          audioChunksRef.current.push(event.data);
        }
      };

      mediaRecorder.onstop = async () => {
        const blob = new Blob(audioChunksRef.current, { type: "audio/webm" });
        setAudioBlob(blob);

        const reader = new FileReader();
        reader.onloadend = () => {
          const base64 = reader.result as string;
          analyzeMutation.mutate(base64);
        };
        reader.readAsDataURL(blob);

        stream.getTracks().forEach(track => track.stop());
        if (audioContextRef.current) {
          audioContextRef.current.close();
        }
      };

      mediaRecorder.start();
      setIsRecording(true);
      visualizeWaveform();

    } catch (error) {
      toast({
        title: "Error de micrófono",
        description: "No se pudo acceder al micrófono. Verifica los permisos.",
        variant: "destructive",
      });
    }
  };

  const stopRecording = () => {
    if (mediaRecorderRef.current && isRecording) {
      mediaRecorderRef.current.stop();
      setIsRecording(false);
      
      if (animationFrameRef.current) {
        cancelAnimationFrame(animationFrameRef.current);
      }
    }
  };

  const visualizeWaveform = () => {
    if (!analyserRef.current) return;

    const dataArray = new Uint8Array(analyserRef.current.frequencyBinCount);
    
    const update = () => {
      if (!analyserRef.current || !isRecording) return;

      analyserRef.current.getByteFrequencyData(dataArray);
      
      const newWaveform = Array.from({ length: 40 }, (_, i) => {
        const index = Math.floor(i * (dataArray.length / 40));
        return dataArray[index] / 255;
      });

      setWaveformData(newWaveform);
      animationFrameRef.current = requestAnimationFrame(update);
    };

    update();
  };

  useEffect(() => {
    if (timeLeft <= 0 || !config) return;

    const timer = setInterval(() => {
      setTimeLeft((prev) => {
        if (prev <= 1) {
          stopRecording();
          return 0;
        }
        return prev - 1;
      });
    }, 1000);

    return () => clearInterval(timer);
  }, [timeLeft, config]);

  const formatTime = (seconds: number) => {
    const mins = Math.floor(seconds / 60);
    const secs = seconds % 60;
    return `${mins}:${secs.toString().padStart(2, "0")}`;
  };

  const getPrompt = () => {
    const prompts = {
      free: config?.topic || "Habla sobre el tema que elegiste",
      random: "Habla sobre: La importancia de la comunicación efectiva",
      bullet: "¿Cuál es tu opinión sobre el trabajo remoto?",
      debate: "Defiende la postura: La tecnología mejora nuestra productividad",
      explanation: "Explica cómo funciona la motivación humana",
    };
    return prompts[config?.mode as PracticeMode] || "";
  };

  if (!config) return null;

  return (
    <MobileLayout showNav={false}>
      <div className="min-h-screen bg-background flex flex-col">
        <header className="p-4 flex items-center justify-between">
          <Button
            variant="ghost"
            size="icon"
            onClick={() => setLocation("/")}
            data-testid="button-cancel-practice"
          >
            <X className="w-5 h-5" />
          </Button>
          <div className="text-center">
            <p className="text-5xl font-bold text-foreground tabular-nums">
              {formatTime(timeLeft)}
            </p>
          </div>
          <div className="w-10" />
        </header>

        <div className="flex-1 flex flex-col items-center justify-center px-4">
          {!isRecording && timeLeft > 0 && (
            <Card className="mb-8 max-w-md w-full backdrop-blur-sm bg-card/90">
              <CardContent className="p-6 text-center">
                <h3 className="font-semibold text-foreground mb-2">
                  {practiceModeConfig[config.mode as PracticeMode].title}
                </h3>
                <p className="text-sm text-muted-foreground">{getPrompt()}</p>
              </CardContent>
            </Card>
          )}

          <div className="w-full max-w-md h-48 mb-12">
            <div className="flex items-end justify-center gap-1 h-full px-4">
              {waveformData.map((value, index) => (
                <div
                  key={index}
                  className={cn(
                    "flex-1 rounded-full transition-all duration-100",
                    isRecording
                      ? "bg-primary"
                      : "bg-muted"
                  )}
                  style={{
                    height: `${Math.max(4, value * 100)}%`,
                    opacity: isRecording ? 0.5 + value * 0.5 : 0.3,
                  }}
                />
              ))}
            </div>
          </div>

          <div className="flex flex-col items-center gap-4">
            {!isRecording ? (
              <Button
                size="lg"
                className="w-24 h-24 rounded-full shadow-lg"
                onClick={startRecording}
                disabled={timeLeft === 0 || analyzeMutation.isPending}
                data-testid="button-start-recording"
              >
                <Mic className="w-10 h-10" />
              </Button>
            ) : (
              <Button
                size="lg"
                variant="destructive"
                className="w-24 h-24 rounded-full shadow-lg animate-pulse"
                onClick={stopRecording}
                data-testid="button-stop-recording"
              >
                <Square className="w-10 h-10" />
              </Button>
            )}
            
            <p className="text-sm text-muted-foreground">
              {isRecording ? "Grabando..." : analyzeMutation.isPending ? "Analizando..." : "Toca para grabar"}
            </p>
          </div>
        </div>
      </div>
    </MobileLayout>
  );
}
