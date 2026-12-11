-- =====================================================================
-- Roteirizador SJRP - tabela para salvar os dados na nuvem (Supabase)
-- ---------------------------------------------------------------------
-- COMO USAR:
--   1. Abra seu projeto em https://supabase.com/dashboard
--   2. Menu lateral: "SQL Editor" -> "New query"
--   3. Cole ESTE arquivo inteiro (NÃO cole o index.html aqui!) e clique em "Run"
--   4. Deve aparecer "Success. No rows returned".
-- Pode rodar mais de uma vez sem problema.
-- =====================================================================

create table if not exists public.roteirizador_estado (
  id            text primary key,              -- "código da operação" digitado no app
  dados         jsonb not null default '{}'::jsonb,
  atualizado_em timestamptz not null default now()
);

alter table public.roteirizador_estado enable row level security;

-- O app usa a chave pública "anon". Estas regras permitem ler/gravar
-- qualquer linha para quem tiver a URL + chave anon do projeto.
-- Use um código de operação difícil de adivinhar (ex.: sjrp-7f3k9q2).
drop policy if exists "roteirizador_select" on public.roteirizador_estado;
drop policy if exists "roteirizador_insert" on public.roteirizador_estado;
drop policy if exists "roteirizador_update" on public.roteirizador_estado;

create policy "roteirizador_select" on public.roteirizador_estado
  for select to anon, authenticated using (true);

create policy "roteirizador_insert" on public.roteirizador_estado
  for insert to anon, authenticated with check (true);

create policy "roteirizador_update" on public.roteirizador_estado
  for update to anon, authenticated using (true) with check (true);

grant select, insert, update on public.roteirizador_estado to anon, authenticated;
