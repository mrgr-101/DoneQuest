import { useEffect, useMemo, useState } from 'react'
import { supabase } from '../lib/supabaseClient'

const USER_TZ = Intl.DateTimeFormat().resolvedOptions().timeZone

function dateKey(date) {
  return new Intl.DateTimeFormat('en-CA', {
    timeZone: USER_TZ,
    year: 'numeric',
    month: '2-digit',
    day: '2-digit',
  }).format(date)
}

function getLastSevenDays() {
  const today = new Date()

  return Array.from({ length: 7 }, (_, index) => {
    const date = new Date(today)
    date.setDate(today.getDate() - (6 - index))

    return {
      key: dateKey(date),
      label: new Intl.DateTimeFormat('id-ID', {
        timeZone: USER_TZ,
        weekday: 'short',
      }).format(date),
    }
  })
}

function getInitials(username = '') {
  const parts = username.replace(/^@/, '').split(/[._\s-]+/).filter(Boolean)
  return parts.slice(0, 2).map((part) => part[0]?.toUpperCase()).join('') || 'DQ'
}

function StatCard({ label, value, accent = false, helper }) {
  return (
    <div className="rounded-2xl border border-[#252b40] bg-[#171c2d] p-5 shadow-lg shadow-black/10">
      <p className="text-sm text-[#a3a9bd]">{label}</p>
      <p className={`mt-2 text-2xl font-bold sm:text-3xl ${accent ? 'text-[#f5b83d]' : 'text-white'}`}>
        {value}
      </p>
      {helper && <p className="mt-1 text-xs text-[#858da5]">{helper}</p>}
    </div>
  )
}

export default function Profile() {
  const [profile, setProfile] = useState(null)
  const [quests, setQuests] = useState([])
  const [friendCount, setFriendCount] = useState(0)
  const [loading, setLoading] = useState(true)
  const [error, setError] = useState('')

  useEffect(() => {
    let active = true

    async function loadProfile() {
      setLoading(true)
      setError('')

      const { data: authData, error: authError } = await supabase.auth.getUser()
      if (authError || !authData?.user) {
        if (active) {
          setError('Sesi login tidak ditemukan. Silakan login kembali.')
          setLoading(false)
        }
        return
      }

      const user = authData.user
      const [profileResult, questResult, friendResult] = await Promise.all([
        supabase.from('profiles').select('id, username, email, avatar_url, xp, level, streak, created_at').eq('id', user.id).maybeSingle(),
        supabase.from('quests').select('id, title, category, xp_reward, is_daily, status, is_completed, completed_at, created_at').eq('user_id', user.id),
        supabase
          .from('friendships')
          .select('id', { count: 'exact', head: true })
          .or(`user_id.eq.${user.id},friend_id.eq.${user.id}`)
          .eq('status', 'accepted'),
      ])

      if (!active) return

      if (profileResult.error) {
        setError(profileResult.error.message)
      } else {
        setProfile(profileResult.data || {
          id: user.id,
          username: user.user_metadata?.username || user.email?.split('@')[0] || 'User',
          email: user.email || '',
          avatar_url: null,
          xp: 0,
          level: 1,
          streak: 0,
          created_at: user.created_at,
        })
      }

      if (questResult.error) {
        setError((current) => current || `Gagal memuat statistik quest: ${questResult.error.message}`)
      } else {
        setQuests(questResult.data || [])
      }

      if (!friendResult.error) setFriendCount(friendResult.count || 0)
      setLoading(false)
    }

    loadProfile()
    return () => { active = false }
  }, [])

  const completedQuests = useMemo(
    () => quests.filter((quest) => quest.status === 'completed' || quest.is_completed),
    [quests],
  )

  const weeklyData = useMemo(() => {
    const days = getLastSevenDays()
    const totals = Object.fromEntries(days.map((day) => [day.key, 0]))

    completedQuests.forEach((quest) => {
      if (!quest.completed_at) return
      const key = dateKey(new Date(quest.completed_at))
      if (Object.prototype.hasOwnProperty.call(totals, key)) {
        totals[key] += Math.max(0, Number(quest.xp_reward) || 0)
      }
    })

    return days.map((day) => ({ ...day, xp: totals[day.key] }))
  }, [completedQuests])

  const weeklyXP = weeklyData.reduce((sum, day) => sum + day.xp, 0)
  const completionRate = quests.length ? Math.round((completedQuests.length / quests.length) * 100) : 0
  const activeQuests = quests.filter((quest) => quest.status === 'pending' || quest.status === 'in_progress').length
  const maxXP = Math.max(...weeklyData.map((day) => day.xp), 1)

  const achievements = useMemo(() => {
    const completedBeforeEight = completedQuests.some((quest) => {
      if (!quest.completed_at) return false

      const hour = Number(
        new Intl.DateTimeFormat('en-US', {
          timeZone: USER_TZ,
          hour: '2-digit',
          hourCycle: 'h23',
        }).format(new Date(quest.completed_at))
      )

      return hour < 8
    })
    const fitnessCount = completedQuests.filter((quest) => quest.category?.toLowerCase() === 'fitness').length
    const learningCount = completedQuests.filter((quest) => quest.category?.toLowerCase() === 'learning').length

    return [
      { title: '7 Day Streak', desc: 'Pertahankan streak selama 7 hari berturut-turut', icon: '🔥', unlocked: Number(profile?.streak || 0) >= 7 },
      { title: 'Early Bird', desc: 'Selesaikan quest sebelum jam 8 pagi', icon: '🌅', unlocked: completedBeforeEight },
      { title: 'Quest Master', desc: 'Selesaikan total 100 quest', icon: '🏆', unlocked: completedQuests.length >= 100 },
      { title: 'Fitness Enthusiast', desc: 'Selesaikan 10 quest kategori Fitness', icon: '💪', unlocked: fitnessCount >= 10 },
      { title: 'Scholar', desc: 'Selesaikan 20 quest kategori Learning', icon: '📚', unlocked: learningCount >= 20 },
      { title: 'Social Butterfly', desc: 'Miliki 5 pertemanan aktif', icon: '🤝', unlocked: friendCount >= 5 },
    ]
  }, [completedQuests, profile?.streak, friendCount])

  if (loading) {
    return <main className="mx-auto max-w-6xl px-5 py-12 text-center text-sm text-[#a3a9bd]">Memuat profil...</main>
  }

  const username = profile?.username || 'User'
  const level = Number(profile?.level) || 1
  const xp = Number(profile?.xp) || 0

  return (
    <main className="mx-auto max-w-6xl space-y-6 px-5 py-8 sm:px-6 sm:py-10">
      {error && (
        <div role="alert" className="rounded-xl border border-red-500/30 bg-red-500/10 px-4 py-3 text-sm text-red-300">
          {error}
        </div>
      )}

      {/* Profile header */}
      <section className="flex flex-col items-center justify-between gap-6 rounded-2xl border border-[#252b40] bg-gradient-to-br from-[#1d2438] to-[#171c2d] p-6 shadow-xl shadow-black/10 sm:flex-row sm:p-8">
        <div className="flex w-full items-center gap-5 sm:w-auto">
          {profile?.avatar_url ? (
            <img src={profile.avatar_url} alt={`Avatar ${username}`} className="h-20 w-20 shrink-0 rounded-full border-2 border-[#f5b83d] object-cover" />
          ) : (
            <div className="flex h-20 w-20 shrink-0 items-center justify-center rounded-full bg-[#f5b83d] text-2xl font-bold text-[#171c2d] sm:text-3xl">
              {getInitials(username)}
            </div>
          )}
          <div className="min-w-0">
            <p className="mb-1 text-xs font-semibold uppercase tracking-[0.18em] text-[#f5b83d]">Adventurer Profile</p>
            <h1 className="truncate text-2xl font-bold text-white sm:text-3xl">@{username.replace(/^@/, '')}</h1>
            <p className="mt-1 text-sm text-[#a3a9bd]">Level {level} · Total {xp.toLocaleString('id-ID')} XP</p>
            <p className="mt-1 truncate text-xs text-[#858da5]">{profile?.email || 'Email belum tersedia'}</p>
          </div>
        </div>
        <div className="w-full border-t border-[#30364b] pt-4 text-left sm:w-auto sm:border-l sm:border-t-0 sm:pl-8 sm:pt-0 sm:text-right">
          <p className="text-xs font-semibold uppercase tracking-wider text-[#a3a9bd]">Streak saat ini</p>
          <p className="mt-1 text-3xl font-bold text-[#f5b83d]">{Number(profile?.streak) || 0} hari</p>
        </div>
      </section>

      {/* Statistics */}
      <section className="grid grid-cols-2 gap-4 sm:gap-5 lg:grid-cols-5">
        <StatCard label="Total XP" value={xp.toLocaleString('id-ID')} accent helper="Akumulasi seluruh reward" />
        <StatCard label="XP minggu ini" value={weeklyXP.toLocaleString('id-ID')} />
        <StatCard label="Quest selesai" value={completedQuests.length.toLocaleString('id-ID')} />
        <StatCard label="Tingkat penyelesaian" value={`${completionRate}%`} helper={`${completedQuests.length} dari ${quests.length} quest`} />
        <StatCard label="Quest aktif" value={activeQuests.toLocaleString('id-ID')} helper="Pending atau sedang dikerjakan" />
      </section>

      {/* XP chart */}
      <section className="rounded-2xl border border-[#252b40] bg-[#171c2d] p-6 shadow-lg shadow-black/10 sm:p-8">
        <div className="mb-6 flex flex-wrap items-end justify-between gap-3">
          <div>
            <h2 className="text-lg font-bold text-white">XP per hari</h2>
            <p className="mt-1 text-sm text-[#a3a9bd]">Aktivitas XP dari quest yang selesai dalam 7 hari terakhir</p>
          </div>
          <div className="text-right">
            <p className="text-xs text-[#a3a9bd]">Total 7 hari</p>
            <p className="text-xl font-bold text-[#f5b83d]">{weeklyXP.toLocaleString('id-ID')} XP</p>
          </div>
        </div>

        <div className="flex h-56 items-end justify-between gap-2 border-b border-[#30364b] px-1 pt-5 sm:gap-4 sm:px-3">
          {weeklyData.map((day) => {
            const height = day.xp > 0 ? Math.max(8, (day.xp / maxXP) * 100) : 2
            return (
              <div key={day.key} className="flex h-full min-w-0 flex-1 flex-col items-center justify-end gap-2">
                <span className="min-h-4 text-[10px] font-semibold text-[#f5b83d] sm:text-xs">
                  {day.xp > 0 ? day.xp : ''}
                </span>
                <div className="flex h-[72%] w-full max-w-12 items-end overflow-hidden rounded-t-lg bg-[#252b40]">
                  <div
                    className="w-full rounded-t-lg bg-gradient-to-t from-[#d99a24] to-[#ffd36b] transition-all duration-500"
                    style={{ height: `${height}%` }}
                    title={`${day.label}: ${day.xp} XP`}
                  />
                </div>
                <span className="pb-2 text-xs text-[#a3a9bd]">{day.label}</span>
              </div>
            )
          })}
        </div>
        {completedQuests.length === 0 && (
          <p className="mt-4 text-center text-xs text-[#858da5]">Belum ada quest selesai dalam periode ini.</p>
        )}
      </section>

      {/* Account information */}
      <section className="rounded-2xl border border-[#252b40] bg-[#171c2d] p-6 shadow-lg shadow-black/10 sm:p-8">
        <h2 className="mb-5 text-lg font-bold text-white">Informasi akun</h2>
        <div className="grid gap-4 sm:grid-cols-2">
          <div className="rounded-xl bg-[#20263a] p-4">
            <p className="text-xs text-[#858da5]">Username</p>
            <p className="mt-1 break-words font-semibold text-white">@{username.replace(/^@/, '')}</p>
          </div>
          <div className="rounded-xl bg-[#20263a] p-4">
            <p className="text-xs text-[#858da5]">Email</p>
            <p className="mt-1 break-words font-semibold text-white">{profile?.email || '-'}</p>
          </div>
          <div className="rounded-xl bg-[#20263a] p-4">
            <p className="text-xs text-[#858da5]">Tanggal bergabung</p>
            <p className="mt-1 font-semibold text-white">
              {profile?.created_at ? new Date(profile.created_at).toLocaleDateString('id-ID', { day: 'numeric', month: 'long', year: 'numeric' }) : '-'}
            </p>
          </div>
          <div className="rounded-xl bg-[#20263a] p-4">
            <p className="text-xs text-[#858da5]">Tipe quest selesai</p>
            <p className="mt-1 font-semibold text-white">
              {completedQuests.filter((quest) => quest.is_daily).length} Daily · {completedQuests.filter((quest) => !quest.is_daily).length} Custom
            </p>
          </div>
        </div>
      </section>

      {/* Achievements */}
      <section className="rounded-2xl border border-[#252b40] bg-[#171c2d] p-6 shadow-lg shadow-black/10 sm:p-8">
        <div className="mb-6 flex flex-wrap items-center justify-between gap-2">
          <div>
            <h2 className="text-lg font-bold text-white">Koleksi achievement</h2>
            <p className="mt-1 text-sm text-[#a3a9bd]">Pencapaian dihitung dari data akun dan quest kamu</p>
          </div>
          <span className="rounded-full border border-[#f5b83d]/30 bg-[#f5b83d]/10 px-3 py-1 text-xs font-semibold text-[#f5b83d]">
            {achievements.filter((achievement) => achievement.unlocked).length}/{achievements.length} terbuka
          </span>
        </div>
        <div className="grid gap-4 sm:grid-cols-2 lg:grid-cols-3">
          {achievements.map((achievement) => (
            <article
              key={achievement.title}
              className={`flex items-start gap-4 rounded-xl border p-4 transition-colors ${
                achievement.unlocked
                  ? 'border-[#343b52] bg-[#20263a]'
                  : 'border-[#292f42] bg-[#141927] opacity-60'
              }`}
            >
              <div className="flex h-12 w-12 shrink-0 items-center justify-center rounded-xl bg-[#30364b] text-2xl">
                {achievement.icon}
              </div>
              <div>
                <h3 className={`text-sm font-bold sm:text-base ${achievement.unlocked ? 'text-white' : 'text-[#a3a9bd]'}`}>
                  {achievement.title}
                </h3>
                <p className="mt-1 text-xs leading-relaxed text-[#a3a9bd]">{achievement.desc}</p>
                <span className={`mt-3 inline-block rounded px-2 py-1 text-[10px] font-bold uppercase tracking-wider ${
                  achievement.unlocked ? 'bg-[#f5b83d]/15 text-[#f5b83d]' : 'bg-[#30364b] text-[#858da5]'
                }`}>
                  {achievement.unlocked ? 'Terbuka' : 'Terkunci'}
                </span>
              </div>
            </article>
          ))}
        </div>
      </section>
    </main>
  )
}
