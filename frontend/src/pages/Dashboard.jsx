import { useEffect, useState } from 'react'
import { Link } from 'react-router-dom'
import { supabase } from '../lib/supabaseClient'

function StatIcon({ type }) {
  if (type === 'xp') {
    return (
      <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="1.8" className="h-6 w-6" aria-hidden="true">
        <path strokeLinecap="round" strokeLinejoin="round" d="m13 2-9 12h7l-1 8 10-13h-7l1-7Z" />
      </svg>
    )
  }

  if (type === 'quests') {
    return (
      <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="1.8" className="h-6 w-6" aria-hidden="true">
        <circle cx="12" cy="12" r="9" />
        <path strokeLinecap="round" strokeLinejoin="round" d="m8 12 2.5 2.5L16 9" />
      </svg>
    )
  }

  return (
    <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="1.8" className="h-6 w-6" aria-hidden="true">
      <circle cx="12" cy="8" r="6" />
      <path strokeLinecap="round" strokeLinejoin="round" d="M8.2 13 7 22l5-3 5 3-1.2-9" />
    </svg>
  )
}

function WelcomeArtwork() {
  return (
    <svg viewBox="0 0 240 240" className="h-48 w-48 drop-shadow-[0_12px_30px_rgba(245,158,11,0.2)] sm:h-56 sm:w-56" aria-hidden="true">
      <circle cx="120" cy="120" r="92" fill="#f59e0b" fillOpacity=".06" />
      <circle cx="120" cy="120" r="72" fill="#f59e0b" fillOpacity=".08" />
      <path d="M50 46 54 57 65 61 54 65 50 76 46 65 35 61 46 57Z" fill="#fbbf24" />
      <path d="M192 174 195 182 203 185 195 188 192 196 189 188 181 185 189 182Z" fill="#fbbf24" />
      <path d="M81 91h78v57a22 22 0 0 1-22 22h-34a22 22 0 0 1-22-22V91Z" fill="#f59e0b" />
      <path d="M82 103H61v19a24 24 0 0 0 24 24M158 103h21v19a24 24 0 0 1-24 24" fill="none" stroke="#fbbf24" strokeWidth="11" strokeLinecap="round" />
      <path d="M108 170h24v22h-24z" fill="#d97706" />
      <path d="M96 191h48v10H96z" rx="3" fill="#fbbf24" />
      <path d="m120 103 5.2 10.6 11.7 1.7-8.5 8.3 2 11.7-10.4-5.5-10.4 5.5 2-11.7-8.5-8.3 11.7-1.7L120 103Z" fill="#fde68a" />
      <path d="m194 53 5 10 11 1.6-8 7.8 1.9 11-9.9-5.2-9.9 5.2 1.9-11-8-7.8 11-1.6 5-10Z" fill="#f59e0b" stroke="#fbbf24" strokeWidth="4" strokeLinejoin="round" />
      <circle cx="194" cy="67" r="4" fill="#fde68a" />
      <path d="m48 154 18-11 18 11v21l-18 11-18-11v-21Z" fill="#b45309" stroke="#fbbf24" strokeWidth="4" />
      <path d="m58 165 6-2 2-7 3 6 7 1-5 5 1 7-6-4-6 3 1-7-3-2Z" fill="#fcd34d" />
    </svg>
  )
}

function getJakartaTodayDateStr() {
  return new Intl.DateTimeFormat('en-CA', {
    timeZone: 'Asia/Jakarta',
    year: 'numeric',
    month: '2-digit',
    day: '2-digit',
  }).format(new Date())
}

function getDayDiffFromJakartaToday(lastActiveDateStr) {
  if (!lastActiveDateStr) return Infinity
  const todayStr = getJakartaTodayDateStr()
  const lastMs = new Date(`${lastActiveDateStr}T00:00:00`).getTime()
  const todayMs = new Date(`${todayStr}T00:00:00`).getTime()
  return Math.floor((todayMs - lastMs) / (1000 * 60 * 60 * 24))
}

export default function Dashboard() {
  const [profile, setProfile] = useState(null)
  const [questStats, setQuestStats] = useState({ total: 0, completed: 0 })
  const [loading, setLoading] = useState(true)
  const [loadError, setLoadError] = useState('')

  useEffect(() => {
    let active = true

    async function loadDashboard() {
      setLoading(true)
      setLoadError('')

      try {
        const { data: { user }, error: userError } = await supabase.auth.getUser()
        if (userError) throw userError
        if (!user) throw new Error('Sesi login tidak ditemukan. Silakan login kembali.')

        // Pastikan Daily Quest untuk tanggal Jakarta hari ini sudah dibuat.
        const { error: generateError } = await supabase.rpc('generate_daily_quests')
        if (generateError) throw generateError

        const [profileResult, questsResult] = await Promise.all([
          supabase
            .from('profiles')
            .select('username, xp, level, streak, last_active_date')
            .eq('id', user.id)
            .maybeSingle(),
          supabase
            .from('quests')
            .select('status, is_completed')
            .eq('user_id', user.id),
        ])

        if (profileResult.error) throw profileResult.error
        if (questsResult.error) throw questsResult.error
        if (!profileResult.data) throw new Error('Profil akun tidak ditemukan.')

        let resolvedProfile = profileResult.data
        const currentStreak = Number(resolvedProfile.streak ?? 0)
        const dayDiff = getDayDiffFromJakartaToday(resolvedProfile.last_active_date)

        if (currentStreak > 0 && dayDiff > 1) {
          const { error: resetError } = await supabase
            .from('profiles')
            .update({ streak: 0 })
            .eq('id', user.id)

          if (!resetError) {
            resolvedProfile = { ...resolvedProfile, streak: 0 }
          }
        }

        if (!active) return
        const completed = questsResult.data.filter(
          (quest) => quest.status === 'completed' || quest.is_completed === true,
        ).length
        setProfile(resolvedProfile)
        setQuestStats({ total: questsResult.data.length, completed })
      } catch (error) {
        if (active) setLoadError(error.message || 'Gagal memuat ringkasan dashboard.')
      } finally {
        if (active) setLoading(false)
      }
    }

    loadDashboard()
    return () => {
      active = false
    }
  }, [])

  const activityStats = [
    {
      type: 'xp',
      title: 'Total XP',
      value: profile ? `${Number(profile.xp ?? 0).toLocaleString('id-ID')} XP` : '—',
      detail: 'XP akun kamu',
      to: '/profile',
    },
    {
      type: 'quests',
      title: 'Quest Selesai',
      value: profile ? questStats.completed.toLocaleString('id-ID') : '—',
      detail: `dari ${questStats.total.toLocaleString('id-ID')} quest`,
      to: '/quests',
    },
    {
      type: 'rank',
      title: 'Level',
      value: profile ? Number(profile.level ?? 1).toLocaleString('id-ID') : '—',
      detail: 'Level saat ini',
      to: '/profile',
    },
  ]

  return (
    <main className="mx-auto grid max-w-7xl grid-cols-1 items-start gap-6 px-6 py-10 lg:grid-cols-12">
        <div className="space-y-6 lg:col-span-7">
          <section className="relative flex min-h-[300px] items-center overflow-hidden rounded-xl border border-gray-800/60 bg-[#192338] p-6 sm:min-h-[348px] sm:p-7">
            <div className="relative z-10 max-w-md">
              <h1 className="text-4xl font-bold tracking-tight text-gray-100 sm:text-5xl">
                {profile?.username ? `Selamat datang, ${profile.username}!` : 'Selamat datang!'}
              </h1>
              <p className="mt-5 max-w-sm text-base leading-relaxed text-gray-400 sm:text-lg">
                Pantau progresmu, selesaikan quest, dan naikkan level setiap hari.
              </p>
            </div>
            <div className="pointer-events-none absolute -right-4 top-1/2 -translate-y-1/2 opacity-90 sm:right-2">
              <WelcomeArtwork />
            </div>
          </section>

          {loadError && (
            <p role="alert" className="rounded-xl border border-red-500/30 bg-red-500/10 p-4 text-sm text-red-300">
              Gagal memuat statistik: {loadError}
            </p>
          )}

          <section className="rounded-xl border border-gray-800/60 bg-[#192338] p-6 sm:p-7">
            <h2 className="mb-5 text-lg font-bold text-gray-100">Ringkasan Aktivitas</h2>
            {loading ? (
              <p className="p-6 text-center text-sm text-gray-400">Memuat statistik...</p>
            ) : (
              <div className="grid grid-cols-1 gap-4 sm:grid-cols-3">
                {activityStats.map((stat) => (
                  <Link
                    key={stat.title}
                    to={stat.to}
                    className="rounded-xl border border-gray-800/60 bg-[#0f1523] p-5 transition-colors hover:border-amber-500/60 hover:bg-[#0f1523]"
                  >
                    <div className="mb-3 flex items-center gap-2.5 text-amber-400">
                      <StatIcon type={stat.type} />
                      <span className="text-sm text-gray-400">{stat.title}</span>
                    </div>
                    <p className="text-2xl font-bold text-gray-100 sm:text-3xl">{stat.value}</p>
                    <p className="mt-1.5 text-sm text-gray-400">{stat.detail}</p>
                  </Link>
                ))}
              </div>
            )}
          </section>
        </div>

        <aside className="space-y-6 lg:col-span-5">
          <section className="rounded-xl border border-gray-800/60 bg-[#192338] p-6 sm:p-7">
            <p className="mb-1 text-sm text-gray-400">Level kamu</p>
            <h2 className="text-2xl font-bold text-gray-100 sm:text-3xl">
              {loading ? 'Memuat...' : `Level ${profile?.level ?? '—'}`}
            </h2>
          </section>

          <section className="rounded-xl border border-gray-800/60 bg-[#192338] p-6 sm:p-7">
            <p className="mb-1 text-sm text-gray-400">Streak</p>
            <h2 className="mb-2 text-2xl font-bold text-gray-100 sm:text-3xl">
              {loading ? 'Memuat...' : `${profile?.streak ?? 0} hari`}
            </h2>
            <p className="text-sm text-gray-400">
              {Number(profile?.streak ?? 0) > 0
                ? 'Pertahankan dengan menyelesaikan minimal 1 quest hari ini'
                : 'Selesaikan 1 quest hari ini untuk memulai streak'}
            </p>
          </section>
        </aside>
    </main>
  )
}