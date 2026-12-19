const demoApi = 'https://tungstudentdemo.alwaysdata.net/api';

export function resolveApiUrl(env, build) {
  const legacy = env.VITE_API_URL?.trim();
  if (!build) return legacy || 'http://127.0.0.1:8000/api';

  // A developer's .env.local can also be loaded during a production build.
  const remote = legacy && !/^https?:\/\/(localhost|127\.[\d.]+|\[::1\])[:/]/i.test(legacy) ? legacy : '';
  const url = (env.VITE_PRODUCTION_API_URL?.trim() || remote || '/api').replace(/\/+$/, '');
  if (url === '/api') return url;

  const endpoint = new URL(url);
  if (endpoint.protocol !== 'https:' || /^(localhost$|127\.|\[::1\]$)/.test(endpoint.hostname)
      || endpoint.username || endpoint.password || endpoint.search || endpoint.hash) {
    throw new Error('The production API must be /api or a remote HTTPS API URL.');
  }
  return url;
}

export function showDemoRoles(apiUrl, mode, dev, hostname) {
  if (mode === 'true' || mode === 'false') return mode === 'true';
  return dev || apiUrl === demoApi ||
    (apiUrl === '/api' && hostname === 'student-management-kohl-zeta.vercel.app');
}
