import { useState } from 'react';
import { useNavigate } from 'react-router-dom';
import { login as apiLogin, register as apiRegister, ApiError } from '../api/brdApi';
import { useToast } from '../components/Toast';

const EMPTY_LOGIN = { email: '', password: '' };
const EMPTY_REGISTER = { firstName: '', lastName: '', email: '', phone: '', password: '' };

function validateLogin(form) {
  const errs = {};
  if (!form.email.trim()) errs.email = 'Email is required';
  else if (!/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(form.email.trim())) errs.email = 'Enter a valid email address';
  if (!form.password) errs.password = 'Password is required';
  return errs;
}

function validateRegister(form) {
  const errs = {};
  if (!form.firstName.trim()) errs.firstName = 'First name is required';
  if (!form.lastName.trim()) errs.lastName = 'Last name is required';
  if (!form.email.trim()) errs.email = 'Email is required';
  else if (!/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(form.email.trim())) errs.email = 'Enter a valid email address';
  if (form.phone.trim() && !/^[+]?[\d\s\-().]{7,25}$/.test(form.phone.trim()))
    errs.phone = 'Enter a valid phone number';
  if (!form.password) errs.password = 'Password is required';
  else if (form.password.length < 8) errs.password = 'Password must be at least 8 characters';
  return errs;
}

function Field({ label, error, children, style }) {
  return (
    <div className="field" style={{ marginBottom: 14, ...style }}>
      <label>{label}</label>
      {children}
      {error && <span className="error-text">{error}</span>}
    </div>
  );
}

export default function Login({ onAuthSuccess }) {
  const navigate = useNavigate();
  const toast = useToast();

  const [mode, setMode] = useState('login');
  const [loginForm, setLoginForm] = useState(EMPTY_LOGIN);
  const [regForm, setRegForm] = useState(EMPTY_REGISTER);
  const [errors, setErrors] = useState({});
  const [loading, setLoading] = useState(false);

  function setLogin(key, value) {
    setLoginForm(f => ({ ...f, [key]: value }));
    if (errors[key]) setErrors(e => ({ ...e, [key]: undefined }));
  }

  function setReg(key, value) {
    setRegForm(f => ({ ...f, [key]: value }));
    if (errors[key]) setErrors(e => ({ ...e, [key]: undefined }));
  }

  function switchMode(m) {
    setMode(m);
    setErrors({});
  }

  async function handleSubmit(e) {
    e.preventDefault();
    const errs = mode === 'login' ? validateLogin(loginForm) : validateRegister(regForm);
    if (Object.keys(errs).length) { setErrors(errs); return; }

    setLoading(true);
    try {
      let res;
      if (mode === 'login') {
        res = await apiLogin({ email: loginForm.email.trim(), password: loginForm.password });
      } else {
        res = await apiRegister({
          firstName: regForm.firstName.trim(),
          lastName:  regForm.lastName.trim(),
          email:     regForm.email.trim(),
          phone:     regForm.phone.trim() || undefined,
          password:  regForm.password,
        });
      }
      onAuthSuccess(res.token, `${res.firstName} ${res.lastName}`);
      toast(
        mode === 'login'
          ? `Welcome back, ${res.firstName}!`
          : `Account created — welcome, ${res.firstName}!`,
        'success'
      );
      navigate('/');
    } catch (err) {
      const msg = err instanceof ApiError ? err.message : 'Something went wrong — please try again';
      toast(msg, 'error');
    } finally {
      setLoading(false);
    }
  }

  return (
    <div style={{
      minHeight: '100vh', display: 'flex', alignItems: 'center', justifyContent: 'center',
      background: 'var(--bg)',
    }}>
      <div className="panel" style={{ width: 420, padding: 32 }}>
        <div style={{ fontSize: 22, fontWeight: 800, marginBottom: 4, color: 'var(--accent)' }}>
          ✦ Grubby
        </div>
        <div style={{ fontSize: 13, color: 'var(--dimmed)', marginBottom: 28 }}>
          AI-powered BRD generation
        </div>

        <div style={{ display: 'flex', gap: 8, marginBottom: 24 }}>
          {[['login', 'Sign In'], ['register', 'Register']].map(([m, label]) => (
            <button
              key={m}
              type="button"
              className={`btn ${mode === m ? 'btn-primary' : 'btn-ghost'} btn-sm`}
              style={{ flex: 1 }}
              onClick={() => switchMode(m)}
            >
              {label}
            </button>
          ))}
        </div>

        <form onSubmit={handleSubmit} noValidate>
          {mode === 'login' ? (
            <>
              <Field label="Email" error={errors.email}>
                <input
                  type="email"
                  value={loginForm.email}
                  onChange={e => setLogin('email', e.target.value)}
                  placeholder="you@example.com"
                  autoComplete="email"
                  autoFocus
                  className={errors.email ? 'error-input' : ''}
                />
              </Field>
              <Field label="Password" error={errors.password} style={{ marginBottom: 22 }}>
                <input
                  type="password"
                  value={loginForm.password}
                  onChange={e => setLogin('password', e.target.value)}
                  placeholder="••••••••"
                  autoComplete="current-password"
                  className={errors.password ? 'error-input' : ''}
                />
              </Field>
            </>
          ) : (
            <>
              <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr', gap: '0 14px' }}>
                <Field label="First Name" error={errors.firstName}>
                  <input
                    type="text"
                    value={regForm.firstName}
                    onChange={e => setReg('firstName', e.target.value)}
                    placeholder="Jane"
                    autoComplete="given-name"
                    autoFocus
                    className={errors.firstName ? 'error-input' : ''}
                  />
                </Field>
                <Field label="Last Name" error={errors.lastName}>
                  <input
                    type="text"
                    value={regForm.lastName}
                    onChange={e => setReg('lastName', e.target.value)}
                    placeholder="Smith"
                    autoComplete="family-name"
                    className={errors.lastName ? 'error-input' : ''}
                  />
                </Field>
              </div>
              <Field label="Email" error={errors.email}>
                <input
                  type="email"
                  value={regForm.email}
                  onChange={e => setReg('email', e.target.value)}
                  placeholder="you@example.com"
                  autoComplete="email"
                  className={errors.email ? 'error-input' : ''}
                />
              </Field>
              <Field
                label={<>Phone <span style={{ color: 'var(--dimmed)', fontWeight: 400, textTransform: 'none' }}>(optional)</span></>}
                error={errors.phone}
              >
                <input
                  type="tel"
                  value={regForm.phone}
                  onChange={e => setReg('phone', e.target.value)}
                  placeholder="+1 555 000 0000"
                  autoComplete="tel"
                  className={errors.phone ? 'error-input' : ''}
                />
              </Field>
              <Field label="Password" error={errors.password} style={{ marginBottom: 22 }}>
                <input
                  type="password"
                  value={regForm.password}
                  onChange={e => setReg('password', e.target.value)}
                  placeholder="••••••••"
                  autoComplete="new-password"
                  className={errors.password ? 'error-input' : ''}
                />
                {!errors.password && <span className="hint">At least 8 characters</span>}
              </Field>
            </>
          )}

          <button type="submit" className="btn btn-primary" style={{ width: '100%' }} disabled={loading}>
            {loading
              ? <><span className="spinner" /> {mode === 'login' ? 'Signing in…' : 'Creating account…'}</>
              : mode === 'login' ? 'Sign In' : 'Create Account'}
          </button>
        </form>

        <p style={{ marginTop: 16, fontSize: 12, color: 'var(--dimmed)', textAlign: 'center' }}>
          Sessions expire after 15 minutes.
        </p>
      </div>
    </div>
  );
}
