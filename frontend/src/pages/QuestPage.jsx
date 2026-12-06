import { useEffect, useMemo, useState } from 'react'
import { supabase } from '../lib/supabaseClient'

const CATEGORIES = [
  'Learning',
  'Fitness',
  'Health',
  'Reading',
  'Mindset',
  'Productivity',
  'Other',
]

const DIFFICULTIES = ['Easy', 'Medium', 'Hard', 'Epic']
const FILTERS = ['Semua', 'Harian', 'Custom', 'Selesai']

const CUSTOM_DAILY_XP_CAP = 150

const EMPTY_FORM = {
  title: '',
  description: '',
  category: 'Learning',
  difficulty: 'Easy',
  xp_reward: '60',
}

function Icon({ name, className = 'h-5 w-5' }) {
  const common = {
    className,
    fill: 'none',
    stroke: 'currentColor',
    strokeWidth: 1.8,
    strokeLinecap: 'round',
    strokeLinejoin: 'round',
    viewBox: '0 0 24 24',
    'aria-hidden': true,
  }

  const paths = {
    plus: <><path d="M12 5v14M5 12h14" /></>,
    check: <><path d="m5 12 4 4L19 6" /></>,
    clock: <><circle cx="12" cy="12" r="9" /><path d="M12 7v5l3 2" /></>,
    trophy: <><path d="M8 21h8M12 17v4M7 4h10v5a5 5 0 0 1-10 0V4Z" /><path d="M7 6H4v2a4 4 0 0 0 4 4M17 6h3v2a4 4 0 0 1-4 4" /></>,
    trash: <><path d="M3 6h18M8 6V4h8v2m3 0-1 14H6L5 6m4 4v6m6-6v6" /></>,
    edit: <><path d="m15 5 4 4M4 20l4-.8L19 8a2.8 2.8 0 0 0-4-4L4 15l-.8 5Z" /></>,
    close: <><path d="m18 6-12 12M6 6l12 12" /></>,
    spark: <><path d="m12 3 1.8 5.2L19 10l-5.2 1.8L12 17l-1.8-5.2L5 10l5.2-1.8L12 3Z" /><path d="m19 14 1 2.5 2.5 1-2.5 1L19 21l-1-2.5-2.5-1 2.5-1L19 14Z" /></>,
    refresh: <><path d="M20 7v5h-5M4 17v-5h5" /><path d="M5.5 9A7 7 0 0 1 18 6l2 6M4 12l2 6a7 7 0 0 0 12.5-3" /></>,
    calendar: <><rect x="3" y="5" width="18" height="16" rx="2" /><path d="M16 3v4M8 3v4M3 10h18" /></>,
    target: <><circle cx="12" cy="12" r="9" /><circle cx="12" cy="12" r="5" /><circle cx="12" cy="12" r="1" /></>,
  }

  return <svg {...common}>{paths[name] || paths.spark}</svg>
}

function getJakartaDateString(date = new Date()) {
  const parts = new Intl.DateTimeFormat('en-CA', {
    timeZone: 'Asia/Jakarta',
    year: 'numeric',
    month: '2-digit',
    day: '2-digit',
  }).formatToParts(date)
  const values = Object.fromEntries(parts.map((part) => [part.type, part.value]))
  return `${values.year}-${values.month}-${values.day}`
}

function isTimestampToday(dateString, todayDate) {
  if (!dateString) return false
  return getJakartaDateString(new Date(dateString)) === todayDate
}

function formatDate(dateString) {
  if (!dateString) return 'Belum selesai'
  return new Intl.DateTimeFormat('id-ID', {
    day: 'numeric',
    month: 'short',
    hour: '2-digit',
    minute: '2-digit',
  }).format(new Date(dateString))
}

function statusLabel(status) {
  if (status === 'completed') return 'Selesai'
  if (status === 'in_progress') return 'Sedang dikerjakan'
  return 'Belum dimulai'
}

function statusClasses(status) {
  if (status === 'completed') return 'border-emerald-400/20 bg-emerald-400/10 text-emerald-300'
  if (status === 'in_progress') return 'border-sky-400/20 bg-sky-400/10 text-sky-300'
  return 'border-slate-500/30 bg-slate-500/10 text-slate-300'
}

function difficultyClasses(difficulty) {
  if (difficulty === 'Epic') return 'text-fuchsia-300'
  if (difficulty === 'Hard') return 'text-rose-300'
  if (difficulty === 'Medium') return 'text-amber-300'
  return 'text-emerald-300'
}

export default function QuestPage() {
  const [userId, setUserId] = useState(null)
  const [quests, setQuests] = useState([])
  const [activeFilter, setActiveFilter] = useState('Semua')
  const [form, setForm] = useState(EMPTY_FORM)
  const [editingId, setEditingId] = useState(null)
  const [loading, setLoading] = useState(true)
  const [saving, setSaving] = useState(false)
  const [busyQuestId, setBusyQuestId] = useState(null)
  const [pageError, setPageError] = useState('')
  const [formError, setFormError] = useState('')
  const [notice, setNotice] = useState('')

  async function fetchQuests(id) {
    // Idempotent: memastikan lima Daily Quest sistem tersedia untuk tanggal Jakarta hari ini.
    const { error: generateError } = await supabase.rpc('generate_daily_quests')
    if (generateError) throw generateError

    const { data, error } = await supabase
      .from('quests')
      .select('*')
      .eq('user_id', id)
      .order('created_at', { ascending: false })

    if (error) throw error
    setQuests(data || [])
  }

  useEffect(() => {
    let active = true

    async function initialize() {
      setLoading(true)
      setPageError('')

      const { data, error } = await supabase.auth.getUser()
      if (!active) return

      if (error || !data?.user) {
        setPageError(error?.message || 'Sesi pengguna tidak ditemukan. Silakan login kembali.')
        setLoading(false)
        return
      }

      setUserId(data.user.id)

      try {
        const { error: generateError } = await supabase.rpc('generate_daily_quests')
        if (generateError) throw generateError

        const { data: questData, error: questError } = await supabase
          .from('quests')
          .select('*')
          .eq('user_id', data.user.id)
          .order('created_at', { ascending: false })

        if (questError) throw questError
        if (active) setQuests(questData || [])
      } catch (fetchError) {
        if (active) setPageError(fetchError.message || 'Gagal mengambil data quest.')
      } finally {
        if (active) setLoading(false)
      }
    }

    initialize()
    return () => {
      active = false
    }
  }, [])

  const todayDate = getJakartaDateString()

  const normalizedQuests = useMemo(() => quests.map((quest) => {
    const rawCompleted = quest.status === 'completed' || quest.is_completed === true
    return {
      ...quest,
      effectiveStatus: rawCompleted ? 'completed' : quest.status,
      effectiveCompleted: rawCompleted,
    }
  }), [quests])

  const todayQuests = useMemo(() => normalizedQuests.filter((quest) => {
    if (quest.quest_source === 'system_daily') {
      return quest.daily_quest_date === todayDate
    }
    if (!quest.effectiveCompleted) return true
    return isTimestampToday(quest.completed_at, todayDate)
  }), [normalizedQuests, todayDate])

  const todayCompleted = useMemo(() => normalizedQuests.filter(
    (quest) => quest.effectiveCompleted && isTimestampToday(quest.completed_at, todayDate),
  ), [normalizedQuests, todayDate])

  const dailyQuests = useMemo(
    () => normalizedQuests.filter(
      (quest) => quest.quest_source === 'system_daily' && quest.daily_quest_date === todayDate,
    ),
    [normalizedQuests, todayDate],
  )

  const dailyCompletedToday = dailyQuests.filter((quest) => quest.effectiveCompleted).length
  const todayXp = todayCompleted.reduce((total, quest) => total + Number(quest.xp_reward || 0), 0)
  const todayCustomXp = todayCompleted
    .filter((quest) => quest.quest_source !== 'system_daily' && !quest.is_daily)
    .reduce((total, quest) => total + Number(quest.xp_reward || 0), 0)
  const remainingCustomXp = Math.max(0, CUSTOM_DAILY_XP_CAP - todayCustomXp)
  const dailyProgress = dailyQuests.length
    ? Math.min(100, Math.round((dailyCompletedToday / dailyQuests.length) * 100))
    : 0

  const filteredQuests = useMemo(() => {
    if (activeFilter === 'Selesai') {
      return normalizedQuests.filter((quest) => quest.status === 'completed' || quest.is_completed)
    }
    return todayQuests.filter((quest) => {
      if (activeFilter === 'Harian') return quest.quest_source === 'system_daily' && quest.daily_quest_date === todayDate
      if (activeFilter === 'Custom') return quest.quest_source !== 'system_daily'
      return true
    })
  }, [todayQuests, normalizedQuests, activeFilter, todayDate])

  function updateForm(field, value) {
    setForm((current) => ({ ...current, [field]: value }))
  }

  function resetForm() {
    setForm(EMPTY_FORM)
    setEditingId(null)
    setFormError('')
  }

  async function handleSubmit(event) {
    event.preventDefault()
    setFormError('')
    setNotice('')

    const title = form.title.trim()
    const xpReward = Number(form.xp_reward)

    if (!title) {
      setFormError('Judul quest wajib diisi.')
      return
    }
    if (!Number.isInteger(xpReward) || xpReward < 5 || xpReward > 150) {
      setFormError('XP reward harus berupa angka bulat antara 5–150.')
      return
    }
    if (!userId) {
      setFormError('User belum terdeteksi. Coba login kembali.')
      return
    }

    const payload = {
      title,
      description: form.description.trim() || null,
      category: form.category,
      difficulty: form.difficulty,
      xp_reward: xpReward,
      is_daily: false,
      quest_source: 'custom',
    }

    setSaving(true)
    try {
      if (editingId) {
        const { data, error } = await supabase
          .from('quests')
          .update(payload)
          .eq('id', editingId)
          .eq('user_id', userId)
          .select('*')
          .single()

        if (error) throw error
        setQuests((current) => current.map((quest) => quest.id === editingId ? data : quest))
        setNotice('Quest berhasil diperbarui.')
      } else {
        const { data, error } = await supabase
          .from('quests')
          .insert({
            ...payload,
            user_id: userId,
            status: 'pending',
            is_completed: false,
          })
          .select('*')
          .single()

        if (error) throw error
        setQuests((current) => [data, ...current])
        setNotice('Quest berhasil ditambahkan!')
      }

      resetForm()
      setActiveFilter('Semua')
    } catch (error) {
      setFormError(error.message || 'Tidak dapat menyimpan quest.')
    } finally {
      setSaving(false)
    }
  }

  function startEditing(quest) {
    if (quest.quest_source === 'system_daily') {
      setNotice('Daily Quest standar dikelola oleh sistem dan tidak dapat diedit.')
      return
    }
    if (quest.effectiveCompleted) {
      setNotice('Quest yang sudah selesai tidak dapat diedit.')
      return
    }

    setEditingId(quest.id)
    setForm({
      title: quest.title || '',
      description: quest.description || '',
      category: quest.category || 'Other',
      difficulty: quest.difficulty || 'Easy',
      xp_reward: String(quest.xp_reward ?? 60),
    })
    setFormError('')
    setNotice('Mode edit aktif. Perbarui informasi quest di formulir.')
    window.scrollTo({ top: 0, behavior: 'smooth' })
  }

  async function changeStatus(quest, nextStatus) {
    if (!userId || busyQuestId) return
    setBusyQuestId(quest.id)
    setPageError('')
    setNotice('')

    try {
      const payload = {
        status: nextStatus,
        is_completed: nextStatus === 'completed',
        completed_at: nextStatus === 'completed' ? new Date().toISOString() : null,
      }

      const { data, error } = await supabase
        .from('quests')
        .update(payload)
        .eq('id', quest.id)
        .eq('user_id', userId)
        .select('*')
        .single()

      if (error) throw error
      setQuests((current) => current.map((item) => item.id === quest.id ? data : item))

      if (nextStatus === 'completed') {
        const actualXp = Number(data.xp_reward || 0)
        const requestedXp = Number(quest.xp_reward || 0)

        const { data: profileData, error: profileError } = await supabase
          .from('profiles')
          .select('xp, level, streak')
          .eq('id', userId)
          .maybeSingle()

        const statsMessage = !profileError && profileData
          ? ` Total XP: ${Number(profileData.xp || 0).toLocaleString('id-ID')} XP • Level ${profileData.level ?? 1} • Streak ${profileData.streak ?? 0} hari.`
          : ''

        if (!quest.is_daily && actualXp < requestedXp) {
          setNotice(`Quest selesai. Reward disesuaikan database menjadi ${actualXp} XP karena batas Custom Quest 150 XP/hari.${statsMessage}`)
        } else {
          setNotice(`Quest selesai! Reward: +${actualXp} XP.${statsMessage}`)
        }
      } else {
        setNotice('Status quest berhasil diperbarui.')
      }
    } catch (error) {
      setPageError(error.message || 'Gagal memperbarui status quest.')
    } finally {
      setBusyQuestId(null)
    }
  }

  async function deleteQuest(quest) {
    if (quest.quest_source === 'system_daily') {
      setNotice('Daily Quest standar dikelola oleh sistem dan tidak dapat dihapus.')
      return
    }
    if (!userId || busyQuestId) return
    const confirmed = window.confirm(`Hapus quest “${quest.title}”? Tindakan ini tidak dapat dibatalkan.`)
    if (!confirmed) return

    setBusyQuestId(quest.id)
    setPageError('')
    setNotice('')
    try {
      const { error } = await supabase
        .from('quests')
        .delete()
        .eq('id', quest.id)
        .eq('user_id', userId)

      if (error) throw error
      setQuests((current) => current.filter((item) => item.id !== quest.id))
      if (editingId === quest.id) resetForm()
      setNotice('Quest berhasil dihapus.')
    } catch (error) {
      setPageError(error.message || 'Gagal menghapus quest.')
    } finally {
      setBusyQuestId(null)
    }
  }

  async function reloadQuests() {
    if (!userId) return
    setLoading(true)
    setPageError('')
    try {
      await fetchQuests(userId)
      setNotice('Data quest berhasil dimuat ulang.')
    } catch (error) {
      setPageError(error.message || 'Gagal memuat ulang quest.')
    } finally {
      setLoading(false)
    }
  }

  const completedTodayCount = todayCompleted.length
  const inProgressCount = todayQuests.filter((quest) => quest.effectiveStatus === 'in_progress').length

  return (
    <main className="min-h-[calc(100vh-4rem)] bg-[#0b0f19] px-4 py-7 text-slate-200 sm:px-6 lg:py-9">
      <div className="mx-auto max-w-7xl">
        <section className="mb-7 flex flex-col justify-between gap-4 sm:flex-row sm:items-end">
          <div>
            <div className="mb-2 flex items-center gap-2 text-xs font-semibold uppercase tracking-[0.22em] text-amber-400">
              <Icon name="spark" className="h-4 w-4" /> YOUR GREAT PRODUCTIVITY STARTS HERE
            </div>
            <h1 className="text-3xl font-extrabold tracking-tight text-white sm:text-4xl">Quest Saya</h1>
            <p className="mt-2 max-w-2xl text-sm leading-6 text-slate-400 sm:text-base">
              Selesaikan tantangan, bangun kebiasaan baik, dan kumpulkan XP setiap hari.
            </p>
          </div>
          <button
            type="button"
            onClick={reloadQuests}
            disabled={loading}
            className="inline-flex items-center justify-center gap-2 self-start rounded-xl border border-slate-700 bg-[#131b2e] px-4 py-2.5 text-sm font-semibold text-slate-300 transition hover:border-amber-400/50 hover:text-amber-300 disabled:cursor-not-allowed disabled:opacity-50 sm:self-auto"
          >
            <Icon name="refresh" className="h-4 w-4" />
            Muat ulang
          </button>
        </section>

        <section className="mb-6 grid grid-cols-2 gap-3 lg:grid-cols-4">
          <div className="rounded-2xl border border-slate-800 bg-[#131b2e] p-4 sm:p-5">
            <div className="flex items-center justify-between text-slate-400">
              <span className="text-xs font-medium sm:text-sm">Quest Hari Ini</span>
              <Icon name="target" className="h-5 w-5 text-amber-400" />
            </div>
            <p className="mt-3 text-2xl font-bold text-white sm:text-3xl">{todayQuests.length}</p>
            <p className="mt-1 text-xs text-slate-500">Tantangan aktif hari ini</p>
          </div>
          <div className="rounded-2xl border border-slate-800 bg-[#131b2e] p-4 sm:p-5">
            <div className="flex items-center justify-between text-slate-400">
              <span className="text-xs font-medium sm:text-sm">Sedang Berjalan</span>
              <Icon name="clock" className="h-5 w-5 text-sky-400" />
            </div>
            <p className="mt-3 text-2xl font-bold text-white sm:text-3xl">{inProgressCount}</p>
            <p className="mt-1 text-xs text-slate-500">Quest in progress</p>
          </div>
          <div className="rounded-2xl border border-slate-800 bg-[#131b2e] p-4 sm:p-5">
            <div className="flex items-center justify-between text-slate-400">
              <span className="text-xs font-medium sm:text-sm">Selesai Hari Ini</span>
              <Icon name="check" className="h-5 w-5 text-emerald-400" />
            </div>
            <p className="mt-3 text-2xl font-bold text-white sm:text-3xl">{completedTodayCount}</p>
            <p className="mt-1 text-xs text-slate-500">Pencapaian hari ini</p>
          </div>
          <div className="rounded-2xl border border-amber-400/20 bg-gradient-to-br from-[#292238] to-[#131b2e] p-4 sm:p-5">
            <div className="flex items-center justify-between text-slate-300">
              <span className="text-xs font-medium sm:text-sm">XP Hari Ini</span>
              <Icon name="trophy" className="h-5 w-5 text-amber-400" />
            </div>
            <p className="mt-3 text-2xl font-bold text-amber-300 sm:text-3xl">{todayXp}</p>
            <p className="mt-1 text-xs text-slate-500">Dari quest yang selesai hari ini</p>
          </div>
        </section>

        {(pageError || notice) && (
          <div className={`mb-5 flex items-start justify-between gap-3 rounded-xl border px-4 py-3 text-sm ${pageError ? 'border-rose-500/30 bg-rose-500/10 text-rose-200' : 'border-emerald-500/25 bg-emerald-500/10 text-emerald-200'}`}>
            <p role={pageError ? 'alert' : 'status'}>{pageError || notice}</p>
            <button type="button" onClick={() => { setPageError(''); setNotice('') }} aria-label="Tutup pesan" className="shrink-0 opacity-70 hover:opacity-100">
              <Icon name="close" className="h-4 w-4" />
            </button>
          </div>
        )}

        <div className="grid items-start gap-6 lg:grid-cols-[minmax(0,1.55fr)_minmax(320px,0.85fr)]">
          <section className="min-w-0 rounded-2xl border border-slate-800 bg-[#131b2e] p-4 shadow-xl shadow-black/10 sm:p-6 lg:p-7">
            <div className="mb-5 flex flex-col justify-between gap-3 sm:flex-row sm:items-center">
              <div>
                <h2 className="text-xl font-bold text-white">
                  {activeFilter === 'Selesai' ? 'Riwayat Quest Selesai' : 'Daftar Quest Hari Ini'}
                </h2>
                <p className="mt-1 text-xs text-slate-500">Pilih tantangan dan lanjutkan progresmu.</p>
              </div>
              <span className="w-fit rounded-full border border-slate-700 bg-slate-800/60 px-3 py-1 text-xs font-semibold text-slate-300">
                {filteredQuests.length} quest
              </span>
            </div>

            <div className="mb-5 flex flex-wrap gap-2" role="group" aria-label="Filter quest">
              {FILTERS.map((filter) => (
                <button
                  key={filter}
                  type="button"
                  onClick={() => setActiveFilter(filter)}
                  aria-pressed={activeFilter === filter}
                  className={`rounded-full border px-4 py-2 text-xs font-bold transition sm:text-sm ${activeFilter === filter ? 'border-amber-400 bg-amber-400 text-slate-950 shadow-lg shadow-amber-500/10' : 'border-slate-700 bg-transparent text-slate-400 hover:border-slate-500 hover:text-white'}`}
                >
                  {filter}
                </button>
              ))}
            </div>

            {loading ? (
              <div className="space-y-3" aria-live="polite">
                {[1, 2, 3].map((item) => <div key={item} className="h-24 animate-pulse rounded-xl border border-slate-800 bg-[#192338]" />)}
                <p className="py-2 text-center text-sm text-slate-500">Memuat quest dari Supabase...</p>
              </div>
            ) : filteredQuests.length === 0 ? (
              <div className="rounded-2xl border border-dashed border-slate-700 px-5 py-12 text-center">
                <div className="mx-auto mb-3 flex h-12 w-12 items-center justify-center rounded-2xl bg-amber-400/10 text-amber-300">
                  <Icon name="target" className="h-6 w-6" />
                </div>
                <h3 className="font-semibold text-white">Belum ada quest di sini</h3>
                <p className="mx-auto mt-1 max-w-sm text-sm text-slate-500">Tambahkan quest baru melalui formulir di samping untuk memulai tantanganmu.</p>
              </div>
            ) : (
              <div className="space-y-3" aria-live="polite">
                {filteredQuests.map((quest) => {
                  const completed = activeFilter === 'Selesai'
                    ? (quest.status === 'completed' || quest.is_completed)
                    : quest.effectiveCompleted
                  const currentStatus = activeFilter === 'Selesai' ? 'completed' : quest.effectiveStatus
                  const busy = busyQuestId === quest.id
                  return (
                    <article key={quest.id} className={`rounded-xl border p-4 transition duration-200 ${completed ? 'border-emerald-500/15 bg-[#172438]/80' : 'border-slate-700/70 bg-[#192338] hover:border-amber-400/30 hover:bg-[#1e2b45]'}`}>
                      <div className="flex flex-col gap-4 sm:flex-row sm:items-start sm:justify-between">
                        <div className="flex min-w-0 gap-3">
                          <div className={`mt-0.5 flex h-9 w-9 shrink-0 items-center justify-center rounded-xl ${completed ? 'bg-emerald-400/10 text-emerald-300' : 'bg-amber-400/10 text-amber-300'}`}>
                            {completed ? <Icon name="check" /> : <Icon name="target" />}
                          </div>
                          <div className="min-w-0">
                            <h3 className={`break-words text-sm font-bold sm:text-base ${completed ? 'text-slate-400 line-through' : 'text-white'}`}>{quest.title}</h3>
                            {quest.description && <p className="mt-1 whitespace-pre-wrap break-words text-xs leading-5 text-slate-400">{quest.description}</p>}
                            <div className="mt-2 flex flex-wrap items-center gap-2 text-[11px] font-medium">
                              <span className="rounded-md bg-slate-700/60 px-2 py-1 text-slate-300">{quest.category || 'Other'}</span>
                              <span className="rounded-md bg-slate-700/60 px-2 py-1 text-slate-300">{quest.quest_source === 'system_daily' ? 'Daily Quest' : 'Custom'}</span>
                              <span className={`px-1 py-1 ${difficultyClasses(quest.difficulty)}`}>{quest.difficulty || 'Easy'}</span>
                              <span className={`rounded-full border px-2 py-1 ${statusClasses(currentStatus)}`}>{statusLabel(currentStatus)}</span>
                            </div>
                            {completed && quest.completed_at && <p className="mt-2 text-[11px] text-slate-500">Selesai: {formatDate(quest.completed_at)}</p>}
                          </div>
                        </div>

                        <div className="flex shrink-0 items-center justify-between gap-3 border-t border-slate-700/60 pt-3 sm:flex-col sm:items-end sm:border-0 sm:pt-0">
                          <span className="whitespace-nowrap text-sm font-extrabold text-amber-400">+{Number(quest.xp_reward || 0)} XP</span>
                          <div className="flex items-center gap-1.5">
                            {!completed && quest.quest_source !== 'system_daily' && (
                              <>
                                <button
                                  type="button"
                                  onClick={() => startEditing(quest)}
                                  title="Edit quest"
                                  aria-label={`Edit ${quest.title}`}
                                  disabled={busy}
                                  className="rounded-lg p-2 text-slate-400 transition hover:bg-slate-700 hover:text-amber-300 disabled:opacity-40"
                                ><Icon name="edit" className="h-4 w-4" /></button>
                                <button
                                  type="button"
                                  onClick={() => deleteQuest(quest)}
                                  title="Hapus quest"
                                  aria-label={`Hapus ${quest.title}`}
                                  disabled={busy}
                                  className="rounded-lg p-2 text-slate-400 transition hover:bg-rose-500/10 hover:text-rose-300 disabled:opacity-40"
                                ><Icon name="trash" className="h-4 w-4" /></button>
                              </>
                            )}
                            {!completed && (
                              <button
                                type="button"
                                disabled={busy}
                                onClick={() => changeStatus(quest, currentStatus === 'in_progress' ? 'completed' : 'in_progress')}
                                className="ml-1 inline-flex items-center gap-1.5 rounded-lg bg-amber-400 px-3 py-2 text-xs font-bold text-slate-950 transition hover:bg-amber-300 disabled:cursor-wait disabled:opacity-60"
                              >
                                {busy ? 'Memproses...' : currentStatus === 'in_progress' ? <><Icon name="check" className="h-3.5 w-3.5" /> Selesaikan</> : 'Mulai quest'}
                              </button>
                            )}
                            {completed && <span className="inline-flex items-center gap-1 rounded-lg bg-emerald-400/10 px-3 py-2 text-xs font-bold text-emerald-300"><Icon name="check" className="h-3.5 w-3.5" /> Selesai</span>}
                          </div>
                        </div>
                      </div>
                    </article>
                  )
                })}
              </div>
            )}

            <p className="mt-5 text-xs leading-5 text-slate-500">Quest yang selesai akan menyimpan waktu penyelesaian di database. Reward Custom Quest mengikuti batas maksimal 150 XP per hari dari trigger Supabase.</p>
          </section>

          <aside className="flex min-w-0 flex-col gap-6">
            <section id="quest-form" className="rounded-2xl border border-slate-800 bg-[#131b2e] p-5 shadow-xl shadow-black/10 sm:p-6">
              <div className="mb-5 flex items-center justify-between gap-3">
                <div>
                  <div className="mb-1 flex items-center gap-2 text-xs font-semibold uppercase tracking-wider text-amber-400">
                    <Icon name={editingId ? 'edit' : 'plus'} className="h-4 w-4" /> {editingId ? 'Update challenge' : 'Create challenge'}
                  </div>
                  <h2 className="text-lg font-bold text-white">{editingId ? 'Edit Quest' : 'Buat Custom Quest'}</h2>
                </div>
                {editingId && <button type="button" onClick={resetForm} className="rounded-lg p-2 text-slate-400 hover:bg-slate-800 hover:text-white" aria-label="Batalkan edit"><Icon name="close" className="h-4 w-4" /></button>}
              </div>

              <form onSubmit={handleSubmit} className="space-y-4">
                <div>
                  <label htmlFor="quest-title" className="mb-1.5 block text-xs font-semibold text-slate-300">Judul quest <span className="text-rose-400">*</span></label>
                  <input id="quest-title" type="text" maxLength={150} required value={form.title} onChange={(event) => updateForm('title', event.target.value)} placeholder="Contoh: Belajar coding 1 jam" className="w-full rounded-xl border border-slate-700 bg-[#192338] px-3.5 py-3 text-sm text-white outline-none transition placeholder:text-slate-600 focus:border-amber-400 focus:ring-2 focus:ring-amber-400/10" />
                </div>

                <div>
                  <label htmlFor="quest-description" className="mb-1.5 block text-xs font-semibold text-slate-300">Deskripsi <span className="font-normal text-slate-500">(opsional)</span></label>
                  <textarea id="quest-description" rows={3} maxLength={1000} value={form.description} onChange={(event) => updateForm('description', event.target.value)} placeholder="Jelaskan target quest yang ingin kamu capai..." className="w-full resize-y rounded-xl border border-slate-700 bg-[#192338] px-3.5 py-3 text-sm text-white outline-none transition placeholder:text-slate-600 focus:border-amber-400 focus:ring-2 focus:ring-amber-400/10" />
                </div>

                <div className="grid grid-cols-2 gap-3">
                  <div>
                    <label htmlFor="quest-category" className="mb-1.5 block text-xs font-semibold text-slate-300">Kategori</label>
                    <select id="quest-category" value={form.category} onChange={(event) => updateForm('category', event.target.value)} className="w-full rounded-xl border border-slate-700 bg-[#192338] px-3 py-3 text-sm text-white outline-none focus:border-amber-400">
                      {CATEGORIES.map((category) => <option key={category} value={category}>{category}</option>)}
                    </select>
                  </div>
                  <div>
                    <label htmlFor="quest-difficulty" className="mb-1.5 block text-xs font-semibold text-slate-300">Kesulitan</label>
                    <select id="quest-difficulty" value={form.difficulty} onChange={(event) => updateForm('difficulty', event.target.value)} className="w-full rounded-xl border border-slate-700 bg-[#192338] px-3 py-3 text-sm text-white outline-none focus:border-amber-400">
                      {DIFFICULTIES.map((difficulty) => <option key={difficulty} value={difficulty}>{difficulty}</option>)}
                    </select>
                  </div>
                </div>

                <div className="rounded-xl border border-amber-400/15 bg-amber-400/5 px-3.5 py-3">
                  <p className="text-xs font-semibold text-amber-300">Custom Quest</p>
                  <p className="mt-1 text-[11px] leading-5 text-slate-400">Lima Daily Quest standar disediakan otomatis oleh sistem. Quest yang kamu buat di sini akan menjadi Custom Quest.</p>
                </div>

                <div>
                  <label htmlFor="quest-xp" className="mb-1.5 block text-xs font-semibold text-slate-300">XP Reward</label>
                  <div className="relative">
                    <input id="quest-xp" type="number" min="5" max="150" step="5" required value={form.xp_reward} onChange={(event) => updateForm('xp_reward', event.target.value)} className="w-full rounded-xl border border-slate-700 bg-[#192338] px-3.5 py-3 pr-14 text-sm text-white outline-none focus:border-amber-400" />
                    <span className="pointer-events-none absolute inset-y-0 right-4 flex items-center text-xs font-bold text-amber-400">XP</span>
                  </div>
                  <p className="mt-1.5 text-[11px] text-slate-500">Masukkan 5–150 XP. Reward akhir mengikuti aturan database.</p>
                  <p className="mt-1 text-[11px] font-semibold text-amber-300">Sisa kuota Custom hari ini: {remainingCustomXp}/{CUSTOM_DAILY_XP_CAP} XP</p>
                </div>

                {formError && <p role="alert" className="rounded-lg border border-rose-500/20 bg-rose-500/10 px-3 py-2 text-xs text-rose-300">{formError}</p>}

                <div className="flex gap-2 pt-1">
                  {editingId && <button type="button" onClick={resetForm} disabled={saving} className="flex-1 rounded-xl border border-slate-700 px-3 py-3 text-sm font-semibold text-slate-300 transition hover:bg-slate-800">Batal</button>}
                  <button type="submit" disabled={saving} className="inline-flex flex-1 items-center justify-center gap-2 rounded-xl bg-amber-400 px-4 py-3 text-sm font-extrabold text-slate-950 shadow-lg shadow-amber-500/10 transition hover:bg-amber-300 disabled:cursor-wait disabled:opacity-60">
                    <Icon name={editingId ? 'check' : 'plus'} className="h-4 w-4" />
                    {saving ? 'Menyimpan...' : editingId ? 'Simpan Perubahan' : 'Simpan Quest'}
                  </button>
                </div>
              </form>
            </section>

            <section className="rounded-2xl border border-slate-800 bg-[#131b2e] p-5 sm:p-6">
              <div className="mb-4 flex items-center justify-between gap-3">
                <div>
                  <h2 className="text-lg font-bold text-white">Progres Hari Ini</h2>
                  <p className="mt-1 text-xs text-slate-500">Penyelesaian quest harian</p>
                </div>
                <div className="flex h-10 w-10 items-center justify-center rounded-xl bg-amber-400/10 text-amber-300"><Icon name="calendar" /></div>
              </div>
              <div className="mb-3 flex items-end justify-between">
                <p className="text-3xl font-extrabold text-white">{dailyProgress}<span className="text-lg text-slate-500">%</span></p>
                <p className="text-xs font-semibold text-amber-300">{dailyCompletedToday}/{dailyQuests.length} selesai</p>
              </div>
              <div className="h-3 overflow-hidden rounded-full bg-slate-800">
                <div className="h-full rounded-full bg-gradient-to-r from-amber-500 to-yellow-300 transition-all duration-500" style={{ width: `${dailyProgress}%` }} />
              </div>
              <div className="mt-4 flex items-center justify-between border-t border-slate-800 pt-4">
                <span className="text-xs text-slate-500">XP diperoleh hari ini</span>
                <span className="text-sm font-extrabold text-amber-300">+{todayXp} XP</span>
              </div>
              {dailyQuests.length === 0 && <p className="mt-3 text-xs leading-5 text-slate-500">Daily Quest hari ini belum tersedia. Tekan Muat ulang untuk mencoba lagi.</p>}
            </section>

            <section className="rounded-2xl border border-amber-400/15 bg-gradient-to-br from-[#292238] to-[#131b2e] p-5 sm:p-6">
              <div className="flex gap-3">
                <div className="flex h-10 w-10 shrink-0 items-center justify-center rounded-xl bg-amber-400/10 text-amber-300"><Icon name="spark" /></div>
                <div>
                  <h3 className="font-bold text-white">Keep your streak alive!</h3>
                  <p className="mt-1 text-xs leading-5 text-slate-400">Selesaikan quest sedikit demi sedikit. Konsistensi kecil setiap hari bisa membawa progres besar.</p>
                </div>
              </div>
            </section>
          </aside>
        </div>
      </div>
    </main>
  )
}