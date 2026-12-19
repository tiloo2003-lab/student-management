import { useState } from 'react';
import { Link, useLocation, useNavigate } from 'react-router-dom';
import { AccessLayout } from './Login';
import Icon from '../components/Icon';
import { useAuth } from '../useAuth';
import { clearSession } from '../session';
import api, { errMsg } from '../api';

const content = {
  forgot: {
    title: 'Forgot password?',
    intro: 'Enter your school email to receive a one-time reset link. The link expires after 60 minutes.',
    label: 'Send reset link',
    path: '/forgot-password',
  },
  reset: {
    title: 'Reset password',
    intro: 'Use at least 8 characters with letters and numbers. This will sign you out on all devices.',
    label: 'Update password',
    path: '/reset-password',
  },
  support: {
    title: 'Account support',
    intro: 'If your account is locked, ask the school to review it here. A password reset cannot unlock an account.',
    label: 'Send request',
    path: '/account-support',
  },
};

function Field({ name, label, type = 'text', ...props }) {
  return <>
    <label className="campus-label" htmlFor={name}>{label}</label>
    <div className="campus-input"><input id={name} name={name} type={type} required {...props} /></div>
  </>;
}

export default function AccessHelp({ mode }) {
  const { hash, state } = useLocation();
  const navigate = useNavigate();
  const { user } = useAuth();
  const reset = mode === 'reset';
  const support = mode === 'support';
  const params = new URLSearchParams(hash.slice(1));
  const token = params.get('token');
  const email = reset ? params.get('email') : state?.email;
  const missing = reset && (!email || !token);
  const [busy, setBusy] = useState(false);
  const [error, setError] = useState('');
  const [done, setDone] = useState(state?.completed || '');
  const { title, intro, label, path } = content[mode];

  const submit = async (event) => {
    event.preventDefault();
    if (busy) return;
    const values = Object.fromEntries(new FormData(event.currentTarget));
    if (reset) {
      if (values.password !== values.password_confirmation) {
        setError('The passwords do not match.');
        return;
      }
      values.token = token;
    }
    setBusy(true);
    setError('');
    try {
      const { data } = await api.post(path, values);
      setDone(data.message);
      if (reset) {
        navigate('/reset-password', { replace: true, state: { completed: data.message } });
        if (user?.email?.toLowerCase() === email.toLowerCase()) clearSession();
      }
    } catch (err) {
      setError(err.response?.status === 404 ? 'This server does not yet support this request. Return to sign in or contact your school directly.' :
        err.response?.status === 429 ? 'Too many requests. Please try again later.' :
        err.response?.status >= 500 ? 'The service is unavailable. Please try again later.' : errMsg(err));
    } finally {
      setBusy(false);
    }
  };

  return (
    <AccessLayout>
      <span className="campus-welcome-icon"><Icon name={support ? 'mail' : 'lock'} width="26" height="26" /></span>
      <h2>{title}</h2>
      {done ? <div className="alert ok" role="status">{done}</div> : missing ?
        <div className="alert" role="alert">This reset link is incomplete. Please request a new link.</div> :
        <>
          <p className="campus-form-description">{intro}</p>
          {error && <div className="alert" role="alert">{error}</div>}
          <form onSubmit={submit}>
            {support && <Field name="name" label="Full name" autoComplete="name" maxLength={100} />}
            <Field name="email" type="email" label={support ? 'Email for our reply' : 'School email'} autoComplete="email"
              defaultValue={email || ''} readOnly={reset} maxLength={150} />
            {support && <>
              <label className="campus-label" htmlFor="message">How can we help?</label>
              <textarea name="message" id="message" rows={4} maxLength={3000} required placeholder="Describe the problem. Never include passwords or reset links." />
            </>}
            {reset && <>
              <Field name="password" type="password" label="New password" minLength={8} autoComplete="new-password" />
              <Field name="password_confirmation" type="password" label="Confirm password" minLength={8} autoComplete="new-password" />
            </>}
            <button className="campus-submit" disabled={busy}>{busy ? 'Please wait…' : label}<Icon name="arrow" /></button>
          </form>
        </>}
      <div className="campus-help">
        <Link to="/login">Back to sign in</Link>
        {reset && !done && <Link to="/forgot-password">Request a new link</Link>}
        {!support && <Link to="/contact">Contact school support</Link>}
      </div>
    </AccessLayout>
  );
}
