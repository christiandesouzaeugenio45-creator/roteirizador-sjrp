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

-- =====================================================================
-- LOGIN COM SENHA (só e-mails autorizados leem e gravam)
-- ---------------------------------------------------------------------
-- Depois de rodar este arquivo:
--   1. Authentication -> Users -> Add user -> Create new user
--      (e-mail + senha; deixe marcado "Auto Confirm User").
--   2. Authentication -> Sign In / Providers: desative "Allow new users to sign up".
--   3. Numa nova query, autorize o e-mail (troque pelo seu):
--        insert into public.roteirizador_usuarios (email) values ('seu@email.com') on conflict do nothing;
--   4. No app: Configurações -> Nuvem -> preencha e-mail e senha -> Conectar e Testar.
-- Nada é apagado: as tabelas e os dados continuam; só as regras de acesso mudam.
-- =====================================================================

create table if not exists public.roteirizador_usuarios (
  email     text primary key,
  criado_em timestamptz not null default now()
);
alter table public.roteirizador_usuarios enable row level security;
revoke all on public.roteirizador_usuarios from anon, authenticated;

create or replace function public.roteirizador_autorizado()
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (
    select 1 from public.roteirizador_usuarios u
    where lower(u.email) = lower(coalesce(auth.jwt() ->> 'email', ''))
  );
$$;
revoke all on function public.roteirizador_autorizado() from public, anon;
grant execute on function public.roteirizador_autorizado() to authenticated;

-- Troca as regras abertas (anon) por regras que exigem login autorizado
drop policy if exists "roteirizador_select" on public.roteirizador_estado;
drop policy if exists "roteirizador_insert" on public.roteirizador_estado;
drop policy if exists "roteirizador_update" on public.roteirizador_estado;
create policy "roteirizador_select" on public.roteirizador_estado
  for select to authenticated using (public.roteirizador_autorizado());
create policy "roteirizador_insert" on public.roteirizador_estado
  for insert to authenticated with check (public.roteirizador_autorizado());
create policy "roteirizador_update" on public.roteirizador_estado
  for update to authenticated using (public.roteirizador_autorizado()) with check (public.roteirizador_autorizado());

drop policy if exists "notas_select" on public.roteirizador_notas;
drop policy if exists "notas_insert" on public.roteirizador_notas;
drop policy if exists "notas_update" on public.roteirizador_notas;
drop policy if exists "notas_delete" on public.roteirizador_notas;
create policy "notas_select" on public.roteirizador_notas
  for select to authenticated using (public.roteirizador_autorizado());
create policy "notas_insert" on public.roteirizador_notas
  for insert to authenticated with check (public.roteirizador_autorizado());
create policy "notas_update" on public.roteirizador_notas
  for update to authenticated using (public.roteirizador_autorizado()) with check (public.roteirizador_autorizado());
create policy "notas_delete" on public.roteirizador_notas
  for delete to authenticated using (public.roteirizador_autorizado());

revoke select, insert, update, delete on public.roteirizador_estado from anon;
revoke select, insert, update, delete on public.roteirizador_notas from anon;
grant select, insert, update on public.roteirizador_estado to authenticated;
grant select, insert, update, delete on public.roteirizador_notas to authenticated;

-- =====================================================================
-- APRENDIZADO COMPARTILHADO (aberto para leitura, só e-mail autorizado grava)
-- ---------------------------------------------------------------------
-- Guarda só os "costumes" que o app aprendeu, com clientes, CEPs, bairros e
-- motoristas CODIFICADOS (não dá para ler os nomes). Quem abrir o app, mesmo
-- sem login, baixa este aprendizado. Só quem tem login autorizado atualiza.
-- =====================================================================
create table if not exists public.roteirizador_aprendizado (
  id            text primary key,
  dados         jsonb not null default '{}'::jsonb,
  atualizado_em timestamptz not null default now()
);
alter table public.roteirizador_aprendizado enable row level security;

drop policy if exists "aprendizado_select" on public.roteirizador_aprendizado;
drop policy if exists "aprendizado_insert" on public.roteirizador_aprendizado;
drop policy if exists "aprendizado_update" on public.roteirizador_aprendizado;
create policy "aprendizado_select" on public.roteirizador_aprendizado
  for select to anon, authenticated using (true);
create policy "aprendizado_insert" on public.roteirizador_aprendizado
  for insert to authenticated with check (public.roteirizador_autorizado());
create policy "aprendizado_update" on public.roteirizador_aprendizado
  for update to authenticated using (public.roteirizador_autorizado()) with check (public.roteirizador_autorizado());

grant select on public.roteirizador_aprendizado to anon, authenticated;
grant insert, update on public.roteirizador_aprendizado to authenticated;

-- =====================================================================
-- FINALIZAÇÃO DO DIA: uma linha por dia de operação (só login autorizado)
-- =====================================================================
create table if not exists public.roteirizador_operacoes (
  id            text primary key,              -- "<código da operação>:<AAAA-MM-DD>"
  operacao      text not null,
  dia           date not null,
  dados         jsonb not null default '{}'::jsonb,
  atualizado_em timestamptz not null default now()
);
create index if not exists roteirizador_operacoes_operacao_idx on public.roteirizador_operacoes (operacao, dia);
alter table public.roteirizador_operacoes enable row level security;

drop policy if exists "operacoes_select" on public.roteirizador_operacoes;
drop policy if exists "operacoes_insert" on public.roteirizador_operacoes;
drop policy if exists "operacoes_update" on public.roteirizador_operacoes;
create policy "operacoes_select" on public.roteirizador_operacoes
  for select to authenticated using (public.roteirizador_autorizado());
create policy "operacoes_insert" on public.roteirizador_operacoes
  for insert to authenticated with check (public.roteirizador_autorizado());
create policy "operacoes_update" on public.roteirizador_operacoes
  for update to authenticated using (public.roteirizador_autorizado()) with check (public.roteirizador_autorizado());

revoke all on public.roteirizador_operacoes from anon;
grant select, insert, update on public.roteirizador_operacoes to authenticated;
