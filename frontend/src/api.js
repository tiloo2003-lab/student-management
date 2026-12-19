import axios from 'axios';
import { checkSession, clearSession } from './session';

const api = axios.create({
  baseURL: import.meta.env.PORTAL_API_URL,
  headers: { Accept: 'application/json' },
  timeout: 15000,
});

api.interceptors.request.use((cfg) => {
  const token = ['/login', '/forgot-password', '/reset-password', '/account-support'].includes(cfg.url) ? null : checkSession();
  if (token) cfg.headers.Authorization = `Bearer ${token}`;
  return cfg;
});

api.interceptors.response.use(
  (r) => {
    if (r.headers['content-type']?.includes('text/html')) {
      throw new Error('The server returned a web page. Please check the API address.');
    }
    if (r.config.method !== 'get' && r.config.url?.includes('categories')) {
      window.dispatchEvent(new Event('categories-changed'));
    }
    return r;
  },
  (err) => {
    const authorization = err.config?.headers?.Authorization;
    if (err.response?.status === 401 && authorization?.startsWith('Bearer ')) {
      clearSession(authorization.slice(7));
    }
    return Promise.reject(err);
  }
);

export const errMsg = (e) => {
  const d = e.response?.data;
  if (d?.errors) return Object.values(d.errors).flat().join(' ');
  return d?.message || e.message || 'Something went wrong';
};

export const fieldErrors = (e) => e.response?.data?.errors || {};

export default api;
