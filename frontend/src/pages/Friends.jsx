import { useCallback, useEffect, useMemo, useState } from 'react'
import { supabase } from '../lib/supabaseClient'

function getTitle(level) {
  if (level >= 11) return 'Explorer'
  if (level >= 6) return 'Adventurer'
  return 'Newbie'
}

const getInitials = (username = '') => username.slice(0, 2).toUpperCase()
const formatXp = (xp) => `${Number(xp ?? 0).toLocaleString('id-ID')} XP`

function Avatar({ username, className = 'h-12 w-12' }) {
  return (
    <div
      className={`flex ${className} shrink-0 items-center justify-center rounded-full bg-[#1e2b45] text-xs font-bold text-amber-500`}
    >
      {getInitials(username)}
    </div>
  )
}

export default function Friends() {
  const [userId, setUserId] = useState(null)
  const [relations, setRelations] = useState([])
  const [profiles, setProfiles] = useState({})
  const [loading, setLoading] = useState(true)
  const [loadError, setLoadError] = useState('')

  const [cari, setCari] = useState('')
  const [username, setUsername] = useState('')
  const [pesan, setPesan] = useState(null)
  const [sending, setSending] = useState(false)

  const loadData = useCallback(async (uid) => {
    const { data: rows, error } = await supabase
      .from('friendships')
      .select('id, requester_id, addressee_id, status')
      .or(`requester_id.eq.${uid},addressee_id.eq.${uid}`)

    if (error) {
      setLoadError('Gagal memuat data teman.')
      return
    }

    const otherIds = [
      ...new Set(rows.map((r) => (r.requester_id === uid ? r.addressee_id : r.requester_id))),
    ]

    let map = {}
    if (otherIds.length > 0) {
      const { data: profs, error: profError } = await supabase
        .from('profiles')
        .select('id, username, level, xp, streak')
        .in('id', otherIds)

      if (profError) {
        setLoadError('Gagal memuat profil teman.')
        return
      }
      map = Object.fromEntries(profs.map((p) => [p.id, p]))
    }

    setRelations(rows)
    setProfiles(map)
    setLoadError('')
  }, [])

  useEffect(() => {
    let active = true

    async function init() {
      const {
        data: { user },
      } = await supabase.auth.getUser()
      if (!active) return

      if (!user) {
        setLoading(false)
        return
      }

      setUserId(user.id)
      await loadData(user.id)
      if (active) setLoading(false)
    }

    init()
    return () => {
      active = false
    }
  }, [loadData])

  const teman = useMemo(
    () =>
      relations
        .filter((r) => r.status === 'accepted')
        .map((r) => {
          const otherId = r.requester_id === userId ? r.addressee_id : r.requester_id
          return { friendshipId: r.id, ...profiles[otherId] }
        })
        .filter((t) => t.username),
    [relations, profiles, userId],
  )

  const permintaan = useMemo(
    () =>
      relations
        .filter((r) => r.status === 'pending' && r.addressee_id === userId)
        .map((r) => ({ friendshipId: r.id, ...profiles[r.requester_id] }))
        .filter((p) => p.username),
    [relations, profiles, userId],
  )

  const temanTampil = teman.filter((t) =>
    t.username.toLowerCase().includes(cari.trim().toLowerCase()),
  )

  async function hapus(t) {
    if (!window.confirm(`Hapus @${t.username} dari daftar teman?`)) return

    const { error } = await supabase.from('friendships').delete().eq('id', t.friendshipId)
    if (error) {
      window.alert('Gagal menghapus teman. Coba lagi.')
      return
    }
    setRelations((prev) => prev.filter((r) => r.id !== t.friendshipId))
  }

  async function tolak(p) {
    const { error } = await supabase.from('friendships').delete().eq('id', p.friendshipId)
    if (error) {
      window.alert('Gagal menolak permintaan. Coba lagi.')
      return
    }
    setRelations((prev) => prev.filter((r) => r.id !== p.friendshipId))
  }

  async function terima(p) {
    const { error } = await supabase
      .from('friendships')
      .update({ status: 'accepted' })
      .eq('id', p.friendshipId)

    if (error) {
      window.alert('Gagal menerima permintaan. Coba lagi.')
      return
    }
    setRelations((prev) =>
      prev.map((r) => (r.id === p.friendshipId ? { ...r, status: 'accepted' } : r)),
    )
  }

  async function kirim(e) {
    e.preventDefault()
    const nama = username.trim()

    if (!nama) {
      setPesan({ type: 'error', text: 'Isi username terlebih dahulu.' })
      return
    }

    setSending(true)
    try {
      const { data: target, error } = await supabase
        .from('profiles')
        .select('id, username')
        .eq('username', nama)
        .maybeSingle()

      if (error) throw error

      if (!target) {
        setPesan({ type: 'error', text: `Username @${nama} tidak ditemukan.` })
        return
      }

      if (target.id === userId) {
        setPesan({ type: 'error', text: 'Kamu tidak bisa menambahkan dirimu sendiri.' })
        return
      }

      const existing = relations.find(
        (r) => r.requester_id === target.id || r.addressee_id === target.id,
      )
      if (existing) {
        let text = `@${target.username} sudah ada di daftar temanmu.`
        if (existing.status === 'pending') {
          text =
            existing.requester_id === userId
              ? `Permintaan ke @${target.username} sudah dikirim sebelumnya.`
              : `@${target.username} sudah mengirim permintaan ke kamu. Cek daftar permintaan.`
        }
        setPesan({ type: 'error', text })
        return
      }

      const { error: insertError } = await supabase
        .from('friendships')
        .insert({ requester_id: userId, addressee_id: target.id, status: 'pending' })

      if (insertError) throw insertError

      await loadData(userId)
      setPesan({ type: 'success', text: `Permintaan dikirim ke @${target.username}.` })
      setUsername('')
    } catch {
      setPesan({ type: 'error', text: 'Gagal mengirim permintaan. Coba lagi.' })
    } finally {
      setSending(false)
    }
  }

  return (
    <div className="min-h-screen bg-[#0b0f19] text-gray-200 font-['Inter']">
      <main className="max-w-7xl mx-auto px-6 py-10 grid grid-cols-1 lg:grid-cols-5 gap-6 items-start">
        {!loading && !userId ? (
          <p className="lg:col-span-5 text-center text-sm text-gray-400">
            Silakan login terlebih dahulu untuk melihat daftar teman.
          </p>
        ) : (
          <>
            <section className="lg:col-span-3 bg-[#192338] border border-gray-800/60 rounded-xl p-6 sm:p-7">
              <div className="flex items-baseline justify-between border-b border-gray-800/60 pb-4">
                <h1 className="text-xl sm:text-2xl font-bold text-gray-100">Daftar Teman</h1>
                <span className="text-sm text-gray-400">{teman.length} teman</span>
              </div>

              <input
                value={cari}
                onChange={(e) => setCari(e.target.value)}
                placeholder="Cari di daftar teman..."
                className="mt-6 w-full rounded-xl border border-gray-800 bg-[#0f1523] px-4 py-3 text-sm text-gray-200 placeholder:text-gray-500 focus:border-amber-500 focus:outline-none transition-colors"
              />

              {loadError && <p className="mt-4 text-xs font-medium text-red-400">{loadError}</p>}

              <ul className="mt-6 space-y-3">
                {loading ? (
                  <li className="p-6 text-center text-xs text-gray-400">Memuat teman...</li>
                ) : temanTampil.length === 0 ? (
                  <li className="p-6 text-center text-xs text-gray-400 border border-dashed border-gray-800 rounded-xl">
                    {teman.length === 0 ? 'Belum ada teman.' : 'Teman tidak ditemukan.'}
                  </li>
                ) : (
                  temanTampil.map((t) => (
                    <li
                      key={t.friendshipId}
                      className="flex items-center gap-4 rounded-xl border border-gray-800/60 bg-[#0f1523] px-5 py-4"
                    >
                      <Avatar username={t.username} />
                      <div className="flex-1 min-w-0">
                        <p className="font-semibold text-sm text-gray-200 truncate">@{t.username}</p>
                        <p className="text-xs text-gray-400 truncate mt-0.5">
                          Level {t.level ?? 1} — {getTitle(t.level ?? 1)} · Streak {t.streak ?? 0} hari
                        </p>
                      </div>
                      <div className="text-right shrink-0">
                        <p className="font-bold text-sm text-amber-500">{formatXp(t.xp)}</p>
                        <div className="mt-1 flex items-center justify-end gap-3 text-xs">
                          <a href="#" className="text-amber-500 hover:underline">
                            Profil
                          </a>
                          <button
                            type="button"
                            onClick={() => hapus(t)}
                            className="cursor-pointer text-gray-400 hover:text-red-400 transition-colors"
                          >
                            Hapus
                          </button>
                        </div>
                      </div>
                    </li>
                  ))
                )}
              </ul>
            </section>

            <div className="lg:col-span-2 space-y-6">
              <section className="bg-[#192338] border border-gray-800/60 rounded-xl p-6">
                <h2 className="text-base font-bold text-gray-100">Tambah Teman</h2>
                <form onSubmit={kirim}>
                  <label htmlFor="username" className="mt-4 block text-xs text-gray-400">
                    Username
                  </label>
                  <div className="mt-2 flex gap-3">
                    <input
                      id="username"
                      value={username}
                      onChange={(e) => setUsername(e.target.value)}
                      placeholder="Cari username..."
                      className="min-w-0 flex-1 rounded-xl border border-gray-800 bg-[#0f1523] px-4 py-2.5 text-sm text-gray-200 placeholder:text-gray-500 focus:border-amber-500 focus:outline-none transition-colors"
                    />
                    <button
                      type="submit"
                      disabled={sending || !userId}
                      className="cursor-pointer rounded-xl bg-amber-500 hover:bg-amber-400 px-6 text-sm font-bold text-[#0b0f19] transition-colors disabled:cursor-not-allowed disabled:opacity-60"
                    >
                      {sending ? '...' : 'Kirim'}
                    </button>
                  </div>
                </form>
                {pesan && (
                  <p
                    className={`mt-3 text-xs font-medium ${
                      pesan.type === 'error' ? 'text-red-400' : 'text-emerald-400'
                    }`}
                  >
                    {pesan.text}
                  </p>
                )}
              </section>

              <section className="bg-[#192338] border border-gray-800/60 rounded-xl p-6">
                <h2 className="text-base font-bold text-gray-100">
                  Permintaan Pertemanan ({permintaan.length})
                </h2>
                <ul className="mt-4 space-y-3">
                  {loading ? (
                    <li className="p-4 text-center text-xs text-gray-400">Memuat permintaan...</li>
                  ) : permintaan.length === 0 ? (
                    <li className="p-4 text-center text-xs text-gray-400 border border-dashed border-gray-800 rounded-xl">
                      Tidak ada permintaan pertemanan.
                    </li>
                  ) : (
                    permintaan.map((p) => (
                      <li
                        key={p.friendshipId}
                        className="rounded-xl border border-gray-800/60 bg-[#0f1523] p-4"
                      >
                        <div className="flex items-center gap-3">
                          <Avatar username={p.username} className="h-10 w-10" />
                          <div className="min-w-0">
                            <p className="text-sm font-semibold text-gray-200 truncate">
                              @{p.username}
                            </p>
                            <p className="text-xs text-gray-400 mt-0.5">Menunggu respons</p>
                          </div>
                        </div>
                        <div className="mt-3 flex gap-2">
                          <button
                            type="button"
                            onClick={() => terima(p)}
                            className="flex-1 cursor-pointer rounded-xl bg-amber-500 hover:bg-amber-400 py-2 text-center text-xs font-bold text-[#0b0f19] transition-colors"
                          >
                            Terima
                          </button>
                          <button
                            type="button"
                            onClick={() => tolak(p)}
                            className="flex-1 cursor-pointer rounded-xl border border-gray-800 hover:bg-gray-800/50 py-2 text-center text-xs font-semibold text-gray-300 transition-colors"
                          >
                            Tolak
                          </button>
                        </div>
                      </li>
                    ))
                  )}
                </ul>
              </section>
            </div>
          </>
        )}
      </main>
    </div>
  )
}