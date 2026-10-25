import { useState } from 'react';
import { useStore } from '../lib/store';
import { Alert, Spinner, TextField } from '../components/ui';
import { Icon } from '../components/icons';

export default function Login() {
  const { login } = useStore();
  const [email, setEmail] = useState('');
  const [password, setPassword] = useState('');
  const [error, setError] = useState<string | null>(null);
  const [busy, setBusy] = useState(false);

  async function submit(e: React.FormEvent) {
    e.preventDefault();
    setError(null);
    setBusy(true);
    try {
      await login(email.trim(), password);
    } catch (err) {
      setError(err instanceof Error ? err.message : 'Login failed');
    } finally {
      setBusy(false);
    }
  }

  return (
    <div className="login-wrap">
      <form className="login-card" onSubmit={submit}>
        <div className="login-head">
          <div className="brand-mark" style={{ margin: '0 auto 14px' }}>
            V
          </div>
          <h1 className="login-title">Vocab Admin</h1>
          <p className="login-sub">Sign in to manage lesson content</p>
        </div>

        {error ? <Alert kind="error">{error}</Alert> : null}

        <TextField
          label="Email"
          type="email"
          dir="ltr"
          value={email}
          onChange={setEmail}
          placeholder="you@example.com"
        />
        <TextField
          label="Password"
          type="password"
          dir="ltr"
          value={password}
          onChange={setPassword}
          placeholder="••••••••"
        />

        <button
          className="btn btn-primary"
          style={{ width: '100%', marginTop: 8 }}
          disabled={busy || !email.trim() || !password}
        >
          {busy ? <Spinner /> : <Icon name="check" size={15} />}
          {busy ? 'Signing in…' : 'Sign in'}
        </button>
      </form>
    </div>
  );
}
