import { useState } from 'react'
import { Link, NavLink, useNavigate } from 'react-router-dom'
import { supabase } from '../lib/supabaseClient'

const links = [
  { to: '/dashboard', label: 'Dashboard' },
  { to: '/quests', label: 'Quest Saya' },
  { to: '/leaderboard', label: 'Leaderboard' },
  { to: '/friends', label: 'Teman' },
  { to: '/profile', label: 'Profil' },
]

export default function Navbar() {
  const [mobileMenuOpen, setMobileMenuOpen] = useState(false)
  const [loggingOut, setLoggingOut] = useState(false)
  const [logoutError, setLogoutError] = useState('')
  const navigate = useNavigate()

  async function handleLogout() {
    setLoggingOut(true)
    setLogoutError('')
    try {
      const { error } = await supabase.auth.signOut()
      if (error) throw error
      navigate('/login', { replace: true })
    } catch (error) {
      setLogoutError(error.message || 'Gagal logout. Silakan coba lagi.')
    } finally {
      setLoggingOut(false)
    }
  }

  function navLinkClass({ isActive }) {
    return `border-b-2 py-5 transition-colors ${
      isActive
        ? 'relative border-amber-500 text-white'
        : 'border-transparent text-gray-400 hover:text-gray-200'
    }`
  }

  return (
    <header className="sticky top-0 z-40 border-b border-gray-800/60 bg-[#0f1523]/80 backdrop-blur">
      <div className="mx-auto flex h-16 max-w-7xl items-center justify-between px-6">
        <div className="flex items-center space-x-12">
          <Link
            to="/dashboard"
            className="text-xl font-bold tracking-tight text-amber-500 transition-colors hover:text-amber-400"
          >
            DoneQuest
          </Link>
          <nav className="hidden items-center gap-8 text-sm font-semibold md:flex" aria-label="Navigasi utama">
            {links.map(({ to, label }) => (
              <NavLink key={to} to={to} className={navLinkClass}>
                {label}
              </NavLink>
            ))}
          </nav>
        </div>
        <div className="flex items-center gap-4">
          <button
            type="button"
            onClick={handleLogout}
            disabled={loggingOut}
            className="hidden text-sm text-gray-400 transition-colors hover:text-white disabled:opacity-60 sm:block"
          >
            {loggingOut ? 'Keluar...' : 'Logout'}
          </button>
          <button
            type="button"
            aria-label={mobileMenuOpen ? 'Tutup menu' : 'Buka menu'}
            aria-expanded={mobileMenuOpen}
            onClick={() => setMobileMenuOpen((open) => !open)}
            className="text-gray-400 hover:text-white focus:outline-none md:hidden"
          >
            <svg className="h-6 w-6" fill="none" stroke="currentColor" viewBox="0 0 24 24" aria-hidden="true">
              <path strokeLinecap="round" strokeLinejoin="round" strokeWidth="2" d="M4 6h16M4 12h16M4 18h16" />
            </svg>
          </button>
        </div>
      </div>
      {logoutError && <p role="alert" className="mx-auto max-w-7xl px-6 pb-2 text-xs text-red-400">{logoutError}</p>}
      {mobileMenuOpen && (
        <nav className="space-y-3 border-b border-gray-800 bg-[#131b2e] px-6 py-4 md:hidden" aria-label="Navigasi mobile">
          {links.map(({ to, label }) => (
            <NavLink
              key={to}
              to={to}
              onClick={() => setMobileMenuOpen(false)}
              className={({ isActive }) =>
                `block ${isActive ? 'font-medium text-amber-500' : 'text-gray-400 hover:text-gray-200'}`
              }
            >
              {label}
            </NavLink>
          ))}
          <button
            type="button"
            onClick={handleLogout}
            disabled={loggingOut}
            className="block text-rose-400 hover:text-rose-300 disabled:opacity-60"
          >
            {loggingOut ? 'Keluar...' : 'Logout'}
          </button>
        </nav>
      )}
    </header>
  )
}
