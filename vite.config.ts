import react from '@vitejs/plugin-react';
import { defineConfig } from 'vite';
export default defineConfig(({ isSsrBuild }) => ({
  plugins: [react()],
  publicDir: false,
  build: {
    emptyOutDir: false,
    target: 'es2022',
    ...(!isSsrBuild && { manifest: true, rollupOptions: { input: 'src/client.tsx' } }),
  },
}));
