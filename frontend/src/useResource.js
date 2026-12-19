import { useCallback, useEffect, useState } from 'react';
import api, { errMsg } from './api';

export default function useResource(url) {
  const [result, setResult] = useState(null);
  const [version, setVersion] = useState(0);
  const retry = useCallback(() => setVersion((v) => v + 1), []);

  useEffect(() => {
    if (!url) return;
    const ctrl = new AbortController();
    api.get(url, { signal: ctrl.signal }).then(({ data }) => {
      if (!ctrl.signal.aborted) setResult({ url, version, data, error: '' });
    }).catch((e) => {
      if (!ctrl.signal.aborted) setResult({ url, version, data: null, error: errMsg(e), status: e.response?.status });
    });
    return () => ctrl.abort();
  }, [url, version]);

  const setData = useCallback((update) => {
    setResult((prev) => {
      if (prev?.url !== url || prev.version !== version || prev.error) return prev;
      return { ...prev, data: typeof update === 'function' ? update(prev.data) : update };
    });
  }, [url, version]);

  const loading = result?.url !== url || result.version !== version;
  return {
    data: loading ? null : result.data, setData, error: loading ? '' : result.error,
    status: loading ? undefined : result.status, loading, retry,
  };
}
