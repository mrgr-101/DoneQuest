import { useEffect, useState } from 'react'
import { supabase } from '../lib/supabaseClient'

function getTitle(level) {
  if (level >= 11) return 'Explorer'
  if (level >= 6) return 'Adventurer'
  return 'Newbie'
}

const getInitials = (username = '') => username.slice(0, 2).toUpperCase()
const formatXp = (xp) => `${Number(xp ?? 0).toLocaleString('id-ID')} XP`

const TAB_ACTIVE = 'border-amber-500 bg-amber-500 text-[#0b0f19] font-bold'
const TAB_INACTIVE =
  'border-gray-800 bg-transparent text-gray-300 font-semibold hover:bg-gray-800/50'

const TABS = [
  { key: 'global', label: 'Global' },
  { key: 'friends', label: 'Teman' },
]

const PROFILE_COLUMNS = 'id, username, level, xp'

export default function Leaderboard() {
  const [mode, setMode] = useState('global')
  const [userId, setUserId] = useState(null)
  const [globalRows, setGlobalRows] = useState([])
  const [friendRows, setFriendRows] = useState([])
  const [loading, setLoading] = useState(true)
  const [loadError, setLoadError] = useState('')

  useEffect(() => {
    let active = true

    function fail() {
      if (!active) return
      setLoadError('Gagal memuat leaderboard.')
      setLoading(false)
    }

    async function init() {
      const {
        data: { user },
      } = await supabase.auth.getUser()
      const uid = user?.id ?? null

      const { data: top, error: topError } = await supabase
        .from('profiles')
        .select(PROFILE_COLUMNS)
        .order('xp', { ascending: false })
        .order('username', { ascending: true })
        .limit(50)

      if (!active) return
      if (topError) {
        fail()
        return
      }

      setUserId(uid)
      setGlobalRows(top)

      if (uid) {
        const { data: relations, error: relError } = await supabase
          .from('friendships')
          .select('user_id, friend_id')
          .eq('status', 'accepted')
          .or(`user_id.eq.${uid},friend_id.eq.${uid}`)

        if (!active) return
        if (relError) {
          fail()
          return
        }

        const ids = [
          ...new Set([uid, ...relations.map((r) => (r.user_id === uid ? r.friend_id : r.user_id))]),
        ]

        const { data: mine, error: mineError } = await supabase
          .from('profiles')
          .select(PROFILE_COLUMNS)
          .in('id', ids)
          .order('xp', { ascending: false })
          .order('username', { ascending: true })

        if (!active) return
        if (mineError) {
          fail()
          return
        }

        setFriendRows(mine)
      }

      setLoading(false)
    }

    init()
    return () => {
      active = false
    }
  }, [])

  const rows = mode === 'global' ? globalRows : friendRows
  const needLogin = mode === 'friends' && !userId
  const noFriends = mode === 'friends' && userId && friendRows.length <= 1

  return (
    <div className="min-h-screen bg-[#0b0f19] text-gray-200 font-['Inter']">
      <main className="max-w-7xl mx-auto px-6 py-10">
        <section
          className="bg-[#192338] border border-gray-800/60 rounded-xl p-6 sm:p-7"
          aria-labelledby="leaderboard-title"
        >
          <div className="flex flex-col sm:flex-row sm:items-center justify-between gap-4 border-b border-gray-800/60 pb-4">
            <h1 id="leaderboard-title" className="text-xl sm:text-2xl font-bold text-gray-100">
              Leaderboard
            </h1>
            <div className="flex gap-2" role="group" aria-label="Jenis leaderboard">
              {TABS.map((tab) => (
                <button
                  key={tab.key}
                  type="button"
                  onClick={() => setMode(tab.key)}
                  aria-pressed={mode === tab.key}
                  className={`cursor-pointer rounded-xl border px-5 py-2 text-sm transition-colors ${
                    mode === tab.key ? TAB_ACTIVE : TAB_INACTIVE
                  }`}
                >
                  {tab.label}
                </button>
              ))}
            </div>
          </div>

          {loadError && <p className="mt-4 text-xs font-medium text-red-400">{loadError}</p>}

          {loading ? (
            <p className="mt-6 p-6 text-center text-xs text-gray-400">Memuat leaderboard...</p>
          ) : needLogin ? (
            <p className="mt-6 p-6 text-center text-xs text-gray-400 border border-dashed border-gray-800 rounded-xl">
              Silakan login terlebih dahulu untuk melihat leaderboard teman.
            </p>
          ) : rows.length === 0 ? (
            <p className="mt-6 p-6 text-center text-xs text-gray-400 border border-dashed border-gray-800 rounded-xl">
              Belum ada data peringkat.
            </p>
          ) : (
            <>
              <ol className="mt-6 space-y-3" aria-live="polite">
                {rows.map((p, index) => {
                  const isMe = p.id === userId
                  const title = getTitle(p.level ?? 1)

                  return (
                    <li
                      key={p.id}
                      aria-current={isMe ? 'true' : undefined}
                      className={`flex items-center gap-4 rounded-xl border px-5 py-4 ${
                        isMe
                          ? 'border-amber-500/70 bg-amber-500/10'
                          : 'border-gray-800/60 bg-[#0f1523]'
                      }`}
                    >
                      <span className="w-6 shrink-0 text-center text-lg font-bold text-amber-500">
                        {index + 1}
                      </span>
                      <div
                        className="flex h-12 w-12 shrink-0 items-center justify-center rounded-full bg-[#1e2b45] text-xs font-bold text-amber-500"
                        aria-hidden="true"
                      >
                        {getInitials(p.username)}
                      </div>
                      <div className="flex-1 min-w-0">
                        <p className="font-semibold text-sm text-gray-200 truncate">
                          @{p.username}
                          {isMe ? ' (kamu)' : ''}
                        </p>
                        <p className="text-xs text-gray-400 truncate mt-0.5">
                          {isMe ? `Level ${p.level ?? 1} — ${title}` : title}
                        </p>
                      </div>
                      <p className="shrink-0 font-bold text-sm text-amber-500">{formatXp(p.xp)}</p>
                    </li>
                  )
                })}
              </ol>
              {noFriends && (
                <p className="mt-4 text-center text-xs text-gray-400">
                  Belum ada teman. Tambahkan teman di halaman Friends.
                </p>
              )}
            </>
          )}
        </section>
      </main>
    </div>
  )
}