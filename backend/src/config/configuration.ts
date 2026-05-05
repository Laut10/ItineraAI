export default () => ({
  port: parseInt(process.env.PORT ?? '3000', 10),
  nodeEnv: process.env.NODE_ENV ?? 'development',
  jwt: {
    secret: process.env.JWT_SECRET,
    expiresIn: process.env.JWT_EXPIRES_IN ?? '15m',
    refreshSecret: process.env.JWT_REFRESH_SECRET,
    refreshExpiresIn: process.env.JWT_REFRESH_EXPIRES_IN ?? '7d',
  },
  // Mapbox (optional — fallback to Nominatim/OSM if not set)
  mapbox: {
    token: process.env.MAPBOX_TOKEN,
  },
  // Supabase Storage
  supabase: {
    url: process.env.SUPABASE_URL,
    serviceKey: process.env.SUPABASE_SERVICE_KEY,
  },
  // AI — provider: 'lmstudio' (default) | 'huggingface'
  ai: {
    provider: process.env.AI_PROVIDER ?? 'lmstudio',
    lmStudioUrl: process.env.LM_STUDIO_URL ?? 'http://localhost:1234/v1',
    lmStudioModel: process.env.LM_STUDIO_MODEL ?? 'local-model',
    hfToken: process.env.HF_TOKEN,
    hfModel: process.env.HF_MODEL ?? 'mistralai/Mistral-7B-Instruct-v0.3',
  },
  // Firebase Admin (notifications — free tier)
  firebase: {
    projectId: process.env.FIREBASE_PROJECT_ID,
    privateKey: process.env.FIREBASE_PRIVATE_KEY?.replace(/\\n/g, '\n'),
    clientEmail: process.env.FIREBASE_CLIENT_EMAIL,
  },
});
