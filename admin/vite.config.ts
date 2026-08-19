import { defineConfig } from 'vite';
import react from '@vitejs/plugin-react';

// The admin app talks to Supabase directly (same project as the Flutter app),
// so no dev proxy is needed — the Supabase client hits its own CORS-enabled API.
export default defineConfig({
  plugins: [react()],
  server: {
    port: 5174,
  },
});
