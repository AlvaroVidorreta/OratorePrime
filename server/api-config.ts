import { Express, Request, Response, NextFunction } from "express";
import cors from "cors";
import rateLimit from "express-rate-limit";

export interface RateLimitConfig {
  windowMs: number;
  max: number;
}

export interface HealthCheckResponse {
  status: 'ok' | 'error';
  timestamp: string;
  version: string;
  environment: string;
}

export interface ApiConfig {
  enableCors: boolean;
  corsOrigins: string[];
  apiPrefix: string;
  rateLimit?: RateLimitConfig;
}

function validateConfig(config: ApiConfig): void {
  if (!config.apiPrefix || !config.apiPrefix.startsWith('/')) {
    throw new Error('API prefix must start with "/"');
  }
  
  if (config.enableCors && (!config.corsOrigins || config.corsOrigins.length === 0)) {
    throw new Error('CORS origins must be provided when CORS is enabled');
  }
}

export function configureApiForMobile(app: Express, config: ApiConfig): void {
  validateConfig(config);
  
  // Enable CORS for Flutter mobile app
  if (config.enableCors) {
    app.use(cors({
      origin: config.corsOrigins,
      credentials: true,
      methods: ['GET', 'POST', 'PUT', 'DELETE', 'OPTIONS'],
      allowedHeaders: ['Content-Type', 'Authorization', 'X-Requested-With'],
    }));
  }

  // Configure rate limiting if specified
  if (config.rateLimit) {
    const limiter = rateLimit({
      windowMs: config.rateLimit.windowMs,
      max: config.rateLimit.max,
      message: {
        error: 'Too many requests from this IP, please try again later.',
        retryAfter: Math.ceil(config.rateLimit.windowMs / 1000),
      },
      standardHeaders: true,
      legacyHeaders: false,
    });
    
    app.use(config.apiPrefix, limiter);
  }

  // Add security and mobile-specific headers
  app.use((req: Request, res: Response, next: NextFunction) => {
    // Security headers
    res.header('X-Content-Type-Options', 'nosniff');
    res.header('X-Frame-Options', 'DENY');
    res.header('X-XSS-Protection', '1; mode=block');
    res.header('Referrer-Policy', 'strict-origin-when-cross-origin');
    res.header('Permissions-Policy', 'microphone=self');
    
    // Mobile app identification
    const userAgent = req.headers['user-agent'];
    if (userAgent?.includes('Flutter') || userAgent?.includes('Dart')) {
      res.header('X-Mobile-App', 'true');
    }
    
    next();
  });

  // Health check endpoint for mobile app
  app.get(`${config.apiPrefix}/health`, (req: Request, res: Response) => {
    try {
      const healthResponse: HealthCheckResponse = {
        status: 'ok',
        timestamp: new Date().toISOString(),
        version: process.env.npm_package_version || '1.0.0',
        environment: process.env.NODE_ENV || 'development',
      };
      
      res.status(200).json(healthResponse);
    } catch (error) {
      const errorResponse: HealthCheckResponse = {
        status: 'error',
        timestamp: new Date().toISOString(),
        version: process.env.npm_package_version || '1.0.0',
        environment: process.env.NODE_ENV || 'development',
      };
      
      res.status(500).json(errorResponse);
    }
  });
}