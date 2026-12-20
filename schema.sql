-- 國語生字互動遊戲：Supabase 資料庫建立與 RLS 安全設定
-- 使用方式：Supabase 控制台 → SQL Editor → New query → 貼上整份 → Run（可重複執行）

-- 1) 每位老師一筆：題庫文字與個人設定
create table if not exists public.workspaces (
  user_id       uuid primary key references auth.users(id) on delete cascade,
  account_name  text not null,
  bank_text     text not null default '',
  settings_json text not null default '',
  updated_at    timestamptz not null default now()
);

-- 2) 課文資料夾（每個資料夾含生字／注音／造詞文字內容）；刪除用 deleted_ms 標記，方便多裝置同步
create table if not exists public.lesson_folders (
  user_id    uuid   not null references auth.users(id) on delete cascade,
  id         text   not null,
  name       text   not null default '',
  content    text   not null default '',
  sort_order integer not null default 0,
  updated_ms bigint not null default 0,
  deleted_ms bigint,
  primary key (user_id, id)
);

-- 3) 忘記密碼用：以「安全答案」加密後的密碼（前端加密，資料庫不含明文密碼）
create table if not exists public.account_recovery (
  acct_id    text primary key,
  owner_id   uuid not null references auth.users(id) on delete cascade,
  sec_q      text not null,
  salt       text not null,
  enc_pin    text not null,
  updated_at timestamptz not null default now()
);

alter table public.workspaces       enable row level security;
alter table public.lesson_folders   enable row level security;
alter table public.account_recovery enable row level security;

-- 重新執行時先清掉舊政策
drop policy if exists ws_own_all  on public.workspaces;
drop policy if exists lf_own_all  on public.lesson_folders;
drop policy if exists rc_own_ins  on public.account_recovery;
drop policy if exists rc_own_upd  on public.account_recovery;
drop policy if exists rc_own_del  on public.account_recovery;

-- 老師只能讀／新增／修改／刪除自己的資料
create policy ws_own_all on public.workspaces
  for all to authenticated
  using (user_id = auth.uid()) with check (user_id = auth.uid());

create policy lf_own_all on public.lesson_folders
  for all to authenticated
  using (user_id = auth.uid()) with check (user_id = auth.uid());

-- recovery：不開放任何人直接 select（避免被列出所有帳號），只能由本人新增／修改／刪除
create policy rc_own_ins on public.account_recovery
  for insert to authenticated
  with check (owner_id = auth.uid() and (auth.jwt() ->> 'email') = ('u' || acct_id || '@hanzi-garden.app'));
create policy rc_own_upd on public.account_recovery
  for update to authenticated
  using (owner_id = auth.uid())
  with check (owner_id = auth.uid() and (auth.jwt() ->> 'email') = ('u' || acct_id || '@hanzi-garden.app'));
create policy rc_own_del on public.account_recovery
  for delete to authenticated using (owner_id = auth.uid());

-- 只能「以帳號 ID 查單一筆」的函式（登入前用來判斷帳號是否存在、取得安全問題）
create or replace function public.get_recovery(p_acct_id text)
returns table (sec_q text, salt text, enc_pin text)
language sql security definer set search_path = public as $$
  select sec_q, salt, enc_pin from public.account_recovery where acct_id = p_acct_id;
$$;
revoke all on function public.get_recovery(text) from public;
grant execute on function public.get_recovery(text) to anon, authenticated;

-- 老師刪除自己的帳號（連同所有資料）
create or replace function public.delete_my_account()
returns void language sql security definer set search_path = public, auth as $$
  delete from auth.users where id = auth.uid();
$$;
revoke all on function public.delete_my_account() from public;
grant execute on function public.delete_my_account() to authenticated;

-- 即時同步（讓另一台裝置幾秒內看到修改）
do $$ begin
  begin alter publication supabase_realtime add table public.workspaces;     exception when others then null; end;
  begin alter publication supabase_realtime add table public.lesson_folders; exception when others then null; end;
end $$;
