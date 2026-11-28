import { BrowserRouter, Routes, Route, Navigate, useLocation, Link } from 'react-router-dom'
import Login from './pages/Login'
import Dashboard from './pages/Dashboard'
import QuestPage from './pages/QuestPage'
import Profile from './pages/Profile'
import Leaderboard from './pages/Leaderboard'
import Friends from './pages/Friends'

function Layout({ children }) {
  const location = useLocation()
  const isLoginPage = location.pathname === '/login'

  return (
    <div className="min-h-screen bg-[#0b0f19] text-slate-100">
      {!isLoginPage && (
        <nav className="flex gap-4 p-4 border-b border-slate-800 text-sm">
          <Link to="/dashboard" className="hover:text-indigo-400">Dashboard</Link>
          <Link to="/quests" className="hover:text-indigo-400">Quests</Link>
          <Link to="/leaderboard" className="hover:text-indigo-400">Leaderboard</Link>
          <Link to="/friends" className="hover:text-indigo-400">Friends</Link>
          <Link to="/profile" className="hover:text-indigo-400">Profile</Link>
          <Link to="/login" className="ml-auto text-rose-400 hover:text-rose-300">Logout</Link>
        </nav>
      )}
      {children}
    </div>
  )
}

export default function App() {
  return (
    <BrowserRouter>
      <Layout>
        <Routes>
          <Route path="/" element={<Navigate to="/login" replace />} />
          <Route path="/login" element={<Login />} />
          <Route path="/dashboard" element={<Dashboard />} />
          <Route path="/quests" element={<QuestPage />} />
          <Route path="/profile" element={<Profile />} />
          <Route path="/leaderboard" element={<Leaderboard />} />
          <Route path="/friends" element={<Friends />} />
        </Routes>
      </Layout>
    </BrowserRouter>
  )
}