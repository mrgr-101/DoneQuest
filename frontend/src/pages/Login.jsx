import { useState } from 'react'
import { useNavigate } from 'react-router-dom'
import { supabase } from '../lib/supabaseClient'

function LoginArtwork() {
  return (
    <svg viewBox="0 0 560 480" className="h-full w-full" aria-hidden="true">
      <circle cx="320" cy="248" r="118" fill="#f59e0b" fillOpacity=".035" />
      <circle cx="320" cy="248" r="88" fill="#f59e0b" fillOpacity=".07" />

      <g transform="rotate(-5 140 112)">
        <rect x="38" y="75" width="188" height="66" rx="14" fill="#192338" stroke="#374151" strokeWidth="2" />
        <circle cx="68" cy="108" r="14" fill="none" stroke="#f59e0b" strokeWidth="3" />
        <path d="m61 108 5 5 10-12" fill="none" stroke="#f59e0b" strokeWidth="3" strokeLinecap="round" strokeLinejoin="round" />
        <rect x="95" y="96" width="74" height="9" rx="4.5" fill="#475569" />
        <rect x="95" y="114" width="110" height="8" rx="4" fill="#30394c" />
      </g>

      <g transform="translate(405 130)">
        <path d="m34 0 8 16 18 3-13 12 3 18-16-9-16 9 3-18L8 19l18-3L34 0Z" fill="#f59e0b" fillOpacity=".55" />
      </g>

      <g transform="translate(338 125)">
        <path d="m32 0 10 18 20 3-15 14 4 20-19-10-19 10 4-20L2 21l20-3L32 0Z" fill="#d97706" stroke="#fbbf24" strokeWidth="4" strokeLinejoin="round" />
        <path d="m32 13 4 8 9 1-7 6 2 9-8-4-8 4 2-9-7-6 9-1 4-8Z" fill="#fde68a" />
      </g>

      <path d="M288 231h64v46a18 18 0 0 1-18 18h-28a18 18 0 0 1-18-18v-46Z" fill="#f59e0b" />
      <path d="M289 240h-19v15a20 20 0 0 0 20 20M351 240h19v15a20 20 0 0 1-20 20" fill="none" stroke="#fbbf24" strokeWidth="9" strokeLinecap="round" />
      <path d="M309 294h22v18h-22z" fill="#d97706" />
      <path d="M298 312h44v9h-44z" fill="#fbbf24" />
      <path d="m320 240 4 9 10 1-7 7 2 10-9-5-9 5 2-10-7-7 10-1 4-9Z" fill="#fde68a" />

      <g transform="translate(420 260)">
        <path d="m23 0 23 13v27L23 53 0 40V13L23 0Z" fill="#92400e" stroke="#fbbf24" strokeWidth="4" />
        <path d="m23 11 4 8 9 1-6 6 1 9-8-4-8 4 1-9-6-6 9-1 4-8Z" fill="#fcd34d" />
      </g>

      <g transform="translate(24 344)">
        <rect x="0" y="0" width="230" height="70" rx="14" fill="#192338" stroke="#374151" strokeWidth="2" />
        <path d="M18 37a12 12 0 1 1 4 9" fill="none" stroke="#f59e0b" strokeWidth="4" strokeLinecap="round" />
        <path d="m18 41 4 5 8-10" fill="none" stroke="#f59e0b" strokeWidth="3" strokeLinecap="round" strokeLinejoin="round" />
        <rect x="54" y="20" width="132" height="8" rx="4" fill="#30394c" />
        <rect x="54" y="38" width="144" height="9" rx="4.5" fill="#30394c" />
        <rect x="54" y="38" width="100" height="9" rx="4.5" fill="#f59e0b" />
      </g>

      <g transform="translate(442 336)">
        <rect x="0" y="0" width="152" height="62" rx="13" fill="#192338" stroke="#374151" strokeWidth="2" />
        <path d="M26 15c-10 10-5 23 1 30 10-5 14-16 6-25 1 7-2 10-4 11 2-8 1-12-3-16Z" fill="#f59e0b" />
        <rect x="50" y="17" width="82" height="8" rx="4" fill="#475569" />
        <rect x="50" y="35" width="65" height="8" rx="4" fill="#30394c" />
      </g>

      <path d="m202 200 5 11 11 5-11 5-5 11-5-11-11-5 11-5 5-11Z" fill="#fbbf24" />
      <path d="m423 48 4 9 9 4-9 4-4 9-4-9-9-4 9-4 4-9Z" fill="#fbbf24" fillOpacity=".6" />
      <path d="m383 360 4 8 8 4-8 4-4 8-4-8-8-4 8-4 4-8Z" fill="#fbbf24" fillOpacity=".5" />
    </svg>
  )
}

export default function Login() {
  const [mode, setMode] = useState('login')
  const [identifier, setIdentifier] = useState('')
  const [username, setUsername] = useState('')
  const [password, setPassword] = useState('')
  const [confirmPassword, setConfirmPassword] = useState('')
  const [showPassword, setShowPassword] = useState(false)
  const [showConfirmPassword, setShowConfirmPassword] = useState(false)
  const [errorMessage, setErrorMessage] = useState('')
  const [statusMessage, setStatusMessage] = useState('')
  const [submitting, setSubmitting] = useState(false)
  const navigate = useNavigate()
  const isSignup = mode === 'signup'

  async function handleSubmit(event) {
    event.preventDefault()
    setErrorMessage('')
    setStatusMessage('')

    if (isSignup) {
      await handleSignUp()
      return
    }

    const loginIdentifier = identifier.trim()
    if (!loginIdentifier || !password) {
      setErrorMessage('Email/username dan password wajib diisi.')
      return
    }

    setSubmitting(true)
    try {
      let email = loginIdentifier
      if (!loginIdentifier.includes('@')) {
        const { data: profile, error: profileError } = await supabase
          .from('profiles')
          .select('email')
          .eq('username', loginIdentifier)
          .maybeSingle()

        if (profileError) throw profileError
        if (!profile?.email) throw new Error('Username tidak ditemukan.')
        email = profile.email
      }

      const { error: signInError } = await supabase.auth.signInWithPassword({
        email,
        password,
      })
      if (signInError) throw signInError

      navigate('/dashboard', { replace: true })
    } catch (error) {
      setErrorMessage(error.message || 'Login gagal. Silakan coba lagi.')
    } finally {
      setSubmitting(false)
    }
  }

  async function handleSignUp() {
    const email = identifier.trim().toLowerCase()
    const signupUsername = username.trim()

    if (!email || !signupUsername || !password || !confirmPassword) {
      setErrorMessage('Semua kolom wajib diisi.')
      return
    }
    if (signupUsername.length > 50) {
      setErrorMessage('Username maksimal 50 karakter.')
      return
    }
    if (password.length < 6) {
      setErrorMessage('Password minimal 6 karakter.')
      return
    }
    if (password !== confirmPassword) {
      setErrorMessage('Konfirmasi password tidak cocok.')
      return
    }

    setSubmitting(true)
    try {
      const { data: existingProfile, error: profileError } = await supabase
        .from('profiles')
        .select('id')
        .eq('username', signupUsername)
        .maybeSingle()

      if (profileError) throw profileError
      if (existingProfile) throw new Error('Username sudah digunakan.')

      const { data, error: signUpError } = await supabase.auth.signUp({
        email,
        password,
        options: {
          data: { username: signupUsername },
          emailRedirectTo: `${window.location.origin}/dashboard`,
        },
      })
      if (signUpError) throw signUpError
      if (!data.user) throw new Error('Supabase tidak mengembalikan akun baru.')

      if (data.session) {
        navigate('/dashboard', { replace: true })
      } else if (data.user.identities?.length === 0) {
        setErrorMessage('Email sudah terdaftar atau pendaftaran belum dapat diproses.')
      } else {
        setStatusMessage('Pendaftaran berhasil. Periksa email untuk konfirmasi sebelum login.')
        setMode('login')
        setIdentifier(email)
        setPassword('')
        setConfirmPassword('')
        setShowPassword(false)
        setShowConfirmPassword(false)
      }
    } catch (error) {
      if (error.message?.toLowerCase().includes('email rate limit exceeded')) {
        setErrorMessage(
          'Batas email konfirmasi Supabase tercapai. Jangan daftar ulang; cek Authentication > Users untuk akun ini, lalu konfirmasi akun atau tunggu sebelum mengirim ulang email.',
        )
      } else {
        setErrorMessage(error.message || 'Pendaftaran gagal. Silakan coba lagi.')
      }
    } finally {
      setSubmitting(false)
    }
  }

  async function handlePasswordReset() {
    setErrorMessage('')
    setStatusMessage('')
    const loginIdentifier = identifier.trim()
    if (!loginIdentifier) {
      setErrorMessage('Masukkan email atau username untuk reset password.')
      return
    }

    setSubmitting(true)
    try {
      let email = loginIdentifier
      if (!loginIdentifier.includes('@')) {
        const { data: profile, error: profileError } = await supabase
          .from('profiles')
          .select('email')
          .eq('username', loginIdentifier)
          .maybeSingle()

        if (profileError) throw profileError
        if (!profile?.email) throw new Error('Username tidak ditemukan.')
        email = profile.email
      }

      const { error: resetError } = await supabase.auth.resetPasswordForEmail(email)
      if (resetError) throw resetError
      setStatusMessage('Jika akun terdaftar, tautan reset password akan dikirim ke email.')
    } catch (error) {
      setErrorMessage(error.message || 'Gagal mengirim tautan reset password.')
    } finally {
      setSubmitting(false)
    }
  }

  return (
    <div className="min-h-screen bg-[#0b0f19] text-gray-200">
      <header className="relative z-10 h-[72px] border-b border-gray-800/60 bg-[#0f1523]/80">
        <div className="mx-auto flex h-full max-w-7xl items-center px-6">
          <span className="text-xl font-bold tracking-tight text-amber-500">DoneQuest</span>
        </div>
      </header>

      <main className="relative flex min-h-[calc(100vh-72px)] items-center justify-center overflow-hidden px-4 py-10">
        <div
          className="pointer-events-none absolute inset-0 bg-[radial-gradient(ellipse_at_82%_42%,rgba(245,158,11,0.12),transparent_38%),radial-gradient(ellipse_at_15%_90%,rgba(245,158,11,0.08),transparent_32%)]"
          aria-hidden="true"
        />
        <div className="pointer-events-none absolute right-[-4rem] top-1/2 hidden h-[410px] w-[480px] -translate-y-1/2 opacity-50 lg:block">
          <LoginArtwork />
        </div>

        <section className="relative z-10 w-full max-w-[506px] rounded-xl border border-gray-800/60 bg-[#192338]/95 p-6 sm:p-8 lg:-translate-y-9">
          {isSignup && (
            <button
              type="button"
              onClick={() => {
                setMode('login')
                setErrorMessage('')
                setStatusMessage('')
              }}
              className="mb-4 inline-flex items-center gap-2 text-sm text-gray-400 transition-colors hover:text-amber-400"
            >
              <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" className="h-4 w-4" aria-hidden="true">
                <path strokeLinecap="round" strokeLinejoin="round" d="m15 18-6-6 6-6M9 12h12" />
              </svg>
              Kembali ke login
            </button>
          )}

          <div className="mb-5 flex items-center justify-center gap-2 text-sm text-amber-400">
            <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="1.8" className="h-5 w-5" aria-hidden="true">
              <circle cx="12" cy="8" r="6" />
              <path strokeLinecap="round" strokeLinejoin="round" d="M8.2 13 7 22l5-3 5 3-1.2-9" />
            </svg>
            <span>Level Up Your Life</span>
          </div>

          <h1 className="text-center text-3xl font-bold tracking-tight text-gray-100 sm:text-4xl">
            {isSignup ? 'Daftar ke DoneQuest' : 'Masuk ke DoneQuest'}
          </h1>
          <p className="mx-auto mt-2 max-w-md text-center text-base leading-relaxed text-gray-400">
            {isSignup
              ? 'Buat akun untuk mulai mencatat quest dan progresmu.'
              : 'Masuk ke akun DoneQuest kamu dan lanjutkan quest harianmu'}
          </p>

          <form className="mt-5 space-y-4" onSubmit={handleSubmit}>
            <div>
              <label htmlFor="login-email" className="mb-2 block text-sm font-medium text-gray-200">
                {isSignup ? 'Email' : 'Email atau Username'}
              </label>
              <input
                id="login-email"
                name="email"
                type={isSignup ? 'email' : 'text'}
                autoComplete={isSignup ? 'email' : 'username'}
                value={identifier}
                onChange={(event) => setIdentifier(event.target.value)}
                required
                placeholder={isSignup ? 'nama@email.com' : 'Masukkan email atau username kamu'}
                className="w-full rounded-xl border border-gray-800 bg-[#0f1523] px-4 py-3 text-sm text-gray-200 placeholder:text-gray-500 transition-colors focus:border-amber-500 focus:outline-none"
              />
            </div>

            {isSignup && (
              <div>
                <label htmlFor="signup-username" className="mb-2 block text-sm font-medium text-gray-200">
                  Username
                </label>
                <input
                  id="signup-username"
                  name="username"
                  type="text"
                  autoComplete="username"
                  value={username}
                  onChange={(event) => setUsername(event.target.value)}
                  maxLength={50}
                  required
                  placeholder="Pilih username"
                  className="w-full rounded-xl border border-gray-800 bg-[#0f1523] px-4 py-3 text-sm text-gray-200 placeholder:text-gray-500 transition-colors focus:border-amber-500 focus:outline-none"
                />
              </div>
            )}

            <div>
              <div className="mb-2 flex items-center justify-between gap-3">
                <label htmlFor="login-password" className="text-sm font-medium text-gray-200">
                  Password
                </label>
                {!isSignup && (
                  <button
                    type="button"
                    onClick={handlePasswordReset}
                    disabled={submitting}
                    className="text-sm text-amber-500 transition-colors hover:text-amber-400 disabled:opacity-60"
                  >
                    Lupa password?
                  </button>
                )}
              </div>
              <div className="relative">
                <input
                  id="login-password"
                  name="password"
                  type={showPassword ? 'text' : 'password'}
                  autoComplete={isSignup ? 'new-password' : 'current-password'}
                  value={password}
                  onChange={(event) => setPassword(event.target.value)}
                  minLength={isSignup ? 6 : undefined}
                  required
                  placeholder="Masukkan password kamu"
                  className="w-full rounded-xl border border-gray-800 bg-[#0f1523] px-4 py-3 pr-12 text-sm text-gray-200 placeholder:text-gray-500 transition-colors focus:border-amber-500 focus:outline-none"
                />
                <button
                  type="button"
                  onClick={() => setShowPassword((visible) => !visible)}
                  aria-label={showPassword ? 'Sembunyikan password' : 'Tampilkan password'}
                  aria-pressed={showPassword}
                  className="absolute inset-y-0 right-0 flex items-center px-4 text-gray-400 transition-colors hover:text-amber-400"
                >
                  <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="1.8" className="h-5 w-5" aria-hidden="true">
                    <path strokeLinecap="round" strokeLinejoin="round" d="M2 12s3.6-7 10-7 10 7 10 7-3.6 7-10 7-10-7-10-7Z" />
                    <circle cx="12" cy="12" r="3" />
                    {!showPassword && <path strokeLinecap="round" d="m3 3 18 18" />}
                  </svg>
                </button>
              </div>
            </div>

            {isSignup ? (
              <div>
                <label htmlFor="signup-password-confirm" className="mb-2 block text-sm font-medium text-gray-200">
                  Konfirmasi password
                </label>
                <div className="relative">
                  <input
                    id="signup-password-confirm"
                    name="password-confirm"
                    type={showConfirmPassword ? 'text' : 'password'}
                    autoComplete="new-password"
                    value={confirmPassword}
                    onChange={(event) => setConfirmPassword(event.target.value)}
                    minLength={6}
                    required
                    placeholder="Ulangi password"
                    className="w-full rounded-xl border border-gray-800 bg-[#0f1523] px-4 py-3 pr-12 text-sm text-gray-200 placeholder:text-gray-500 transition-colors focus:border-amber-500 focus:outline-none"
                  />
                  <button
                    type="button"
                    onClick={() => setShowConfirmPassword((visible) => !visible)}
                    aria-label={showConfirmPassword ? 'Sembunyikan password' : 'Tampilkan password'}
                    aria-pressed={showConfirmPassword}
                    className="absolute inset-y-0 right-0 flex items-center px-4 text-gray-400 transition-colors hover:text-amber-400"
                  >
                    <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="1.8" className="h-5 w-5" aria-hidden="true">
                      <path strokeLinecap="round" strokeLinejoin="round" d="M2 12s3.6-7 10-7 10 7 10 7-3.6 7-10 7-10-7-10-7Z" />
                      <circle cx="12" cy="12" r="3" />
                      {!showConfirmPassword && <path strokeLinecap="round" d="m3 3 18 18" />}
                    </svg>
                  </button>
                </div>
              </div>
            ) : (
              <label className="flex cursor-pointer items-center gap-2 text-sm text-gray-400">
                <input type="checkbox" className="h-4 w-4 rounded accent-amber-500" />
                Ingat saya
              </label>
            )}

            {errorMessage && (
              <p role="alert" className="text-sm text-red-400">
                {errorMessage}
              </p>
            )}
            {statusMessage && <p role="status" className="text-sm text-emerald-400">{statusMessage}</p>}

            <button
              type="submit"
              disabled={submitting}
              className="w-full rounded-xl bg-amber-500 px-5 py-3 text-sm font-bold text-[#0b0f19] transition-colors hover:bg-amber-400 disabled:cursor-not-allowed disabled:opacity-60"
            >
              {submitting ? 'Memproses...' : isSignup ? 'Buat Akun' : 'Masuk ke Dashboard'}
            </button>
          </form>

          <p className="mt-5 text-center text-sm text-gray-400">
            {isSignup ? 'Sudah punya akun? ' : 'Belum punya akun? '}
            <button
              type="button"
              onClick={() => {
                setMode(isSignup ? 'login' : 'signup')
                setErrorMessage('')
                setStatusMessage('')
              }}
              className="font-medium text-amber-500 transition-colors hover:text-amber-400"
            >
              {isSignup ? 'Masuk' : 'Daftar sekarang'}
            </button>
          </p>
        </section>
      </main>
    </div>
  )
}
