# roteirizador-sjrp

Roteirizador de cargas para São José do Rio Preto e região. É um site de um arquivo só (`index.html`).

## Salvar os dados no Supabase

> ⚠️ **Não cole o `index.html` no SQL Editor do Supabase.** O SQL Editor só entende SQL,
> por isso dava erro de sintaxe. O HTML é o site; o Supabase só guarda os dados.

1. No painel do Supabase, abra **SQL Editor → New query**, cole o conteúdo de
   [`supabase.sql`](supabase.sql) e clique em **Run**. Deve aparecer *Success. No rows returned*.
2. Em **Project Settings → API** (ou **Data API / API Keys**), copie:
   - a **Project URL** (`https://xxxx.supabase.co`)
   - a chave **anon public** (`eyJ...` ou `sb_publishable_...`). **Nunca** use a `service_role` / `sb_secret_`.
3. Abra o site, clique no botão **Nuvem** no topo, cole a URL e a chave, escolha um
   **código da operação** (ex.: `sjrp-7f3k9q2`) e clique em **Conectar e Testar**.
4. Pronto: cada alteração é enviada automaticamente. Em outro computador/celular, use
   a mesma URL, chave e código para ver os mesmos dados.

Qualquer pessoa com a URL + chave anon consegue ler e gravar nessa tabela, então use um
código de operação difícil de adivinhar.

## Publicar o site

O Supabase não hospeda páginas HTML. Para colocar o site no ar, use o GitHub Pages:
**Settings → Pages → Branch: `main` / pasta `/ (root)` → Save**.
