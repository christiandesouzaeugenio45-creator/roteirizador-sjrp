# Instruções para o Claude — roteirizador-sjrp

App de página única (`index.html`) publicado pelo GitHub Pages a partir da branch `main`.
Os dados do usuário ficam no navegador (localStorage + backups no IndexedDB) e, opcionalmente,
no Supabase (`supabase.sql`). Responda ao usuário em português.

## REGRA Nº 1 — NUNCA PERDER DADOS DO USUÁRIO (pedido explícito do dono do app)

O usuário não pode perder **nenhum** dado salvo dentro do app, em **nenhum** momento.
Toda atualização lançada no app deve: salvar o estado atual → atualizar → ao reabrir, estar
exatamente como o usuário deixou, apenas com as novidades.

Antes de publicar QUALQUER mudança:

1. **Aumente `APP_VERSION`** no `index.html` (formato `AAAA.MM.DD-N`). É isso que faz o app:
   - mostrar o aviso "Nova versão disponível → Salvar e atualizar" para quem está com ele aberto;
   - gravar um backup completo (IndexedDB) na primeira abertura da versão nova, antes de qualquer código mexer nos dados.
2. **Nunca renomeie nem apague chaves do localStorage** (`roteirizador_dinamico_v7`,
   `roteirizador_historico_v1`, `roteirizador_supabase_cfg_v1`, `roteirizador_gemini_key_v1`, `sjrp-theme`…).
   Se o formato precisar mudar, escreva uma migração que leia o formato antigo, converta e
   mantenha a chave antiga intacta.
3. **Nunca descarte campos desconhecidos nem dados que não conseguiu ler**: guarde uma cópia
   (`saveSnapshot(...)`) antes de qualquer substituição/limpeza.
4. Ações destrutivas (zerar, restaurar, baixar da nuvem) precisam de confirmação **e**
   `saveSnapshot()` antes.
5. Não mude tabelas/colunas do Supabase de forma destrutiva (`drop table`, `drop column`, `truncate`).
   O `supabase.sql` deve continuar podendo ser rodado de novo sem apagar nada.
6. Teste a atualização com dados da versão anterior no navegador (Playwright) antes de publicar:
   dados antigos carregados → versão nova abre → tudo continua lá + backup criado.

## Mecanismos de proteção que já existem no `index.html` (não remover)

- `BOOT_SNAPSHOT` / `BOOT_BACKUP`: cópia de tudo ao abrir; backup na troca de versão e diário.
- `saveSnapshot()` + painel **Backup** (restaurar, baixar arquivo .json, restaurar de arquivo).
- Aviso de versão nova (`checkForUpdate`, botão "Salvar e atualizar").
- `loadState` guarda dados ilegíveis em `roteirizador_dinamico_v7_recuperar_*` em vez de descartar.
- `state.updatedAt`: a nuvem só sobrescreve os dados locais se for mais nova (com backup antes).
- Evento `storage`: abas diferentes do app não gravam uma por cima da outra.
