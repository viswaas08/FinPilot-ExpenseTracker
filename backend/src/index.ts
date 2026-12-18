import express, { Request, Response, NextFunction } from 'express';
import cors from 'cors';
import dotenv from 'dotenv';
import admin from 'firebase-admin';
import { categorizeTransaction, generateFinancialAdvice } from './aiService';
import { getAuthorizationUrl, exchangeCodeForTokens, createFinPilotSpreadsheet } from './sheetsService';

dotenv.config();

if (admin.apps.length === 0) {
  admin.initializeApp();
}

const app = express();
const port = process.env.PORT || 5000;

app.disable('x-powered-by');
app.use((_req: Request, res: Response, next: NextFunction) => {
  res.setHeader('X-Content-Type-Options', 'nosniff');
  res.setHeader('X-Frame-Options', 'DENY');
  res.setHeader('Referrer-Policy', 'no-referrer');
  res.setHeader('Strict-Transport-Security', 'max-age=31536000; includeSubDomains');
  res.setHeader('Content-Security-Policy', "default-src 'none'; frame-ancestors 'none'");
  next();
});
app.use(cors());
app.use(express.json({ limit: '1mb' }));

const rateWindowMs = 15 * 60 * 1000;
const rateLimitMax = 100;
const requestBuckets = new Map<string, { count: number; resetAt: number }>();

function apiLimiter(req: Request, res: Response, next: NextFunction) {
  const key = req.ip || 'unknown';
  const now = Date.now();
  const bucket = requestBuckets.get(key);
  if (!bucket || now > bucket.resetAt) {
    requestBuckets.set(key, { count: 1, resetAt: now + rateWindowMs });
    next();
    return;
  }
  bucket.count += 1;
  if (bucket.count > rateLimitMax) {
    res.status(429).json({ error: 'Too many requests, please try again later.' });
    return;
  }
  next();
}

app.use('/api/', apiLimiter);

async function requireFirebaseAuth(req: Request, res: Response, next: NextFunction) {
  const authHeader = req.headers.authorization;
  if (!authHeader || !authHeader.startsWith('Bearer ')) {
    res.status(401).json({ error: 'Missing or invalid Authorization header.' });
    return;
  }

  const idToken = authHeader.slice('Bearer '.length).trim();
  if (!idToken) {
    res.status(401).json({ error: 'Empty bearer token.' });
    return;
  }

  try {
    const decoded = await admin.auth().verifyIdToken(idToken);
    (req as Request & { uid?: string }).uid = decoded.uid;
    next();
  } catch {
    res.status(401).json({ error: 'Invalid or expired authentication token.' });
  }
}

// Health Check
app.get('/health', (_req, res) => {
  res.json({ status: 'ok', service: 'FinPilot 2.0 Backend', timestamp: Date.now() });
});

// AI Endpoints (Gemini API protected on server side)
app.post('/api/ai/categorize', requireFirebaseAuth, async (req, res) => {
  try {
    const { description, amount } = req.body ?? {};
    if (typeof description !== 'string' || description.trim().length === 0 || description.length > 300) {
      res.status(400).json({ error: 'Valid description (1-300 chars) is required.' });
      return;
    }
    const parsedAmount = typeof amount === 'number' && Number.isFinite(amount) ? amount : 0;
    const result = await categorizeTransaction(description.trim(), parsedAmount);
    res.json(result);
  } catch (err: any) {
    res.status(500).json({ error: err?.message || 'Categorization failed' });
  }
});

app.post('/api/ai/chat', requireFirebaseAuth, async (req, res) => {
  try {
    const { question, context } = req.body ?? {};
    if (typeof question !== 'string' || question.trim().length === 0 || question.length > 1000) {
      res.status(400).json({ error: 'Valid question (1-1000 chars) is required.' });
      return;
    }
    const safeContext = typeof context === 'string' ? context.slice(0, 4000) : '';
    const reply = await generateFinancialAdvice(question.trim(), safeContext);
    res.json({ reply });
  } catch (err: any) {
    res.status(500).json({ error: err?.message || 'AI assistant request failed' });
  }
});

// Google Sheets Endpoints
app.get('/api/sheets/auth-url', requireFirebaseAuth, (_req, res) => {
  try {
    const url = getAuthorizationUrl();
    res.json({ url });
  } catch (err: any) {
    res.status(500).json({ error: err?.message || 'Failed to generate auth URL' });
  }
});

app.post('/api/sheets/callback', requireFirebaseAuth, async (req, res) => {
  try {
    const { code } = req.body ?? {};
    if (typeof code !== 'string' || code.trim().length === 0) {
      res.status(400).json({ error: 'Authorization code is required.' });
      return;
    }
    const tokens = await exchangeCodeForTokens(code.trim());
    res.json({ tokens });
  } catch (err: any) {
    res.status(500).json({ error: err?.message || 'Token exchange failed' });
  }
});

app.post('/api/sheets/create', requireFirebaseAuth, async (req, res) => {
  try {
    const { accessToken, refreshToken } = req.body ?? {};
    if (typeof accessToken !== 'string' || accessToken.trim().length === 0) {
      res.status(400).json({ error: 'Access token is required.' });
      return;
    }
    const safeRefresh = typeof refreshToken === 'string' ? refreshToken : '';
    const spreadsheet = await createFinPilotSpreadsheet(accessToken, safeRefresh);
    res.json(spreadsheet);
  } catch (err: any) {
    res.status(500).json({ error: err?.message || 'Spreadsheet creation failed' });
  }
});

app.listen(port, () => {
  console.log(`FinPilot 2.0 secure backend running on port ${port}`);
});
