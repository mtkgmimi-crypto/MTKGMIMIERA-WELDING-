// ============================================================
// supabase.config.js  –  MTKGMIMIERAS
// Replace the values below with your own Supabase project keys.
// Find them in: Supabase Dashboard → Project Settings → API
// ============================================================

const SUPABASE_URL  = "https://YOUR_PROJECT_REF.supabase.co";
const SUPABASE_ANON = "YOUR_ANON_PUBLIC_KEY";

// ── Helper: lazy-load the Supabase JS SDK via CDN ──────────
let _supabase = null;
async function getSupabase() {
  if (_supabase) return _supabase;
  if (!window.supabase) {
    await new Promise((res, rej) => {
      const s = document.createElement('script');
      s.src = 'https://cdn.jsdelivr.net/npm/@supabase/supabase-js@2/dist/umd/supabase.min.js';
      s.onload = res; s.onerror = rej;
      document.head.appendChild(s);
    });
  }
  _supabase = window.supabase.createClient(SUPABASE_URL, SUPABASE_ANON);
  return _supabase;
}

// ── Auth helpers ────────────────────────────────────────────
const Auth = {
  async signUp(email, password, fullName) {
    const sb = await getSupabase();
    return sb.auth.signUp({ email, password, options: { data: { full_name: fullName } } });
  },
  async signIn(email, password) {
    const sb = await getSupabase();
    return sb.auth.signInWithPassword({ email, password });
  },
  async signOut() {
    const sb = await getSupabase();
    return sb.auth.signOut();
  },
  async getUser() {
    const sb = await getSupabase();
    const { data } = await sb.auth.getUser();
    return data?.user ?? null;
  },
  async getSession() {
    const sb = await getSupabase();
    const { data } = await sb.auth.getSession();
    return data?.session ?? null;
  },
};

// ── Address helpers ─────────────────────────────────────────
const Addresses = {
  async list(userId) {
    const sb = await getSupabase();
    return sb.from('addresses').select('*').eq('user_id', userId).order('is_default', { ascending: false });
  },
  async create(userId, payload) {
    const sb = await getSupabase();
    if (payload.is_default) {
      await sb.from('addresses').update({ is_default: false }).eq('user_id', userId);
    }
    return sb.from('addresses').insert({ ...payload, user_id: userId }).select().single();
  },
  async setDefault(id, userId) {
    const sb = await getSupabase();
    await sb.from('addresses').update({ is_default: false }).eq('user_id', userId);
    return sb.from('addresses').update({ is_default: true }).eq('id', id);
  },
  async remove(id) {
    const sb = await getSupabase();
    return sb.from('addresses').delete().eq('id', id);
  },
};

// ── Order helpers ───────────────────────────────────────────
const Orders = {
  async create(payload) {
    const sb = await getSupabase();
    return sb.from('orders').insert(payload).select().single();
  },
  async list(userId) {
    const sb = await getSupabase();
    return sb.from('orders').select('*').eq('user_id', userId).order('placed_at', { ascending: false });
  },
  async get(id) {
    const sb = await getSupabase();
    return sb.from('orders').select('*, addresses(*)').eq('id', id).single();
  },
};
