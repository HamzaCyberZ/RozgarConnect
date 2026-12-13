import express from 'express';
import dotenv from 'dotenv';
import path from 'path';
import { fileURLToPath } from 'url';

dotenv.config();

const __filename = fileURLToPath(import.meta.url);
const __dirname = path.dirname(__filename);

async function startServer() {
  const app = express();
  const PORT = 3000;

  app.set('trust proxy', 1);
  app.use(express.json({ limit: '1mb' }));

  // Basic security headers compatible with AI Studio iframe
  app.use((_req, res, next) => {
    res.setHeader('X-Content-Type-Options', 'nosniff');
    res.setHeader('Referrer-Policy', 'strict-origin-when-cross-origin');
    next();
  });

  app.get('/api/health', (_req, res) => {
    res.json({ status: 'ok' });
  });

  // Exposes ONLY the public Supabase URL and public Anon Key (protected by Postgres RLS).
  // Never expose SUPABASE_SERVICE_ROLE_KEY or any private secrets here.
  app.get('/api/public-config', (_req, res) => {
    const rawUrl = (process.env.SUPABASE_URL || process.env.VITE_SUPABASE_URL || '')
      .trim()
      .replace(/^["']|["']$/g, '');
    const rawKey = (process.env.SUPABASE_ANON_KEY || process.env.VITE_SUPABASE_ANON_KEY || '')
      .trim()
      .replace(/^["']|["']$/g, '');

    let normalizedUrl = '';
    if (rawUrl && !/MY_SUPABASE_URL|your-project/i.test(rawUrl)) {
      const candidate = /^[a-z0-9]{15,30}$/i.test(rawUrl)
        ? `https://${rawUrl}.supabase.co`
        : rawUrl;
      try {
        const parsed = new URL(candidate);
        if (
          (parsed.protocol === 'https:' || parsed.protocol === 'http:') &&
          parsed.hostname.includes('.')
        ) {
          normalizedUrl = parsed.origin;
        }
      } catch {
        normalizedUrl = '';
      }
    }

    res.json({
      supabaseConfigured: Boolean(normalizedUrl && rawKey),
      supabaseUrl: normalizedUrl,
      supabaseAnonKey: normalizedUrl && rawKey ? rawKey : '',
    });
  });

  if (process.env.NODE_ENV !== 'production') {
    const { createServer: createViteServer } = await import('vite');
    const vite = await createViteServer({
      server: { middlewareMode: true },
      appType: 'spa',
    });
    app.use(vite.middlewares);
  } else {
    const distDir = path.resolve(__dirname, 'dist');
    app.use(express.static(distDir));
    app.get('*', (_req, res) => {
      res.sendFile(path.join(distDir, 'index.html'));
    });
  }

  app.listen(PORT, '0.0.0.0', () => {
    console.log(`RozgarConnect server listening on http://0.0.0.0:${PORT}`);
  });
}

startServer().catch((err) => {
  console.error('Failed to start server:', err);
  process.exit(1);
});
