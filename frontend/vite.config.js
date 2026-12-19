import react from '@vitejs/plugin-react'
import { defineConfig, loadEnv } from 'vite'
import { resolveApiUrl } from './src/portalConfig.js'

// https://vite.dev/config/
export default defineConfig(({ mode, command }) => {
  const apiUrl = resolveApiUrl(loadEnv(mode, process.cwd()), command === 'build')
  return {
    plugins: [react()],
    define: { 'import.meta.env.PORTAL_API_URL': JSON.stringify(apiUrl) },
  }
})
