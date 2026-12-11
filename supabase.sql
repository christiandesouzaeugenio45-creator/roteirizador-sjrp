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

-- ---------------------------------------------------------------------
-- Histórico permanente: uma linha por nota fiscal puxada no app
-- ---------------------------------------------------------------------
create table if not exists public.roteirizador_notas (
  id            text primary key,              -- "<código da operação>:<chave da nota>"
  operacao      text not null,                 -- código da operação digitado no app
  nf            text,
  dados         jsonb not null default '{}'::jsonb,
  atualizado_em timestamptz not null default now()
);

create index if not exists roteirizador_notas_operacao_idx on public.roteirizador_notas (operacao);
create index if not exists roteirizador_notas_nf_idx on public.roteirizador_notas (nf);

alter table public.roteirizador_notas enable row level security;

drop policy if exists "notas_select" on public.roteirizador_notas;
drop policy if exists "notas_insert" on public.roteirizador_notas;
drop policy if exists "notas_update" on public.roteirizador_notas;
drop policy if exists "notas_delete" on public.roteirizador_notas;

create policy "notas_select" on public.roteirizador_notas
  for select to anon, authenticated using (true);
create policy "notas_insert" on public.roteirizador_notas
  for insert to anon, authenticated with check (true);
create policy "notas_update" on public.roteirizador_notas
  for update to anon, authenticated using (true) with check (true);
create policy "notas_delete" on public.roteirizador_notas
  for delete to anon, authenticated using (true);

grant select, insert, update, delete on public.roteirizador_notas to anon, authenticated;
