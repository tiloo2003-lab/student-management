import react from '@vitejs/plugin-react'
import { defineConfig, loadEnv } from 'vite'

// https://vite.dev/config/
export default defineConfig(({ mode, command }) => {
  const url = loadEnv(mode, process.cwd()).VITE_PRODUCTION_API_URL || '/api'
  if (command === 'build' && url !== '/api') {
    const endpoint = new URL(url)
    if (endpoint.protocol !== 'https:' || /^(localhost|127\.|\[::1\])/.test(endpoint.hostname)
      || endpoint.username || endpoint.password || endpoint.search || endpoint.hash) {
      throw new Error('VITE_PRODUCTION_API_URL must be /api or a remote HTTPS API URL.')
    }
  }
  return { plugins: [react()] }
})
