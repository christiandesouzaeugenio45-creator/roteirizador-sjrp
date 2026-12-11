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

## Histórico de Notas

Toda nota puxada (XML, foto, colada ou manual) fica guardada na aba **Histórico de Notas**,
mesmo depois de "Zerar Notas". Das notas em XML ficam guardados também chave de acesso,
emissão, CNPJ, telefone, produtos (com lote), pesos, duplicatas, transportadora etc.
Dá para buscar, filtrar por dia e exportar para Excel (CSV).

Com o Supabase conectado, o histórico vai para a tabela `roteirizador_notas`
(uma linha por nota). Se você já tinha rodado o `supabase.sql` antes, **rode de novo**
para criar essa tabela.

## Seus dados estão protegidos

- Tudo é salvo na hora, a cada alteração.
- Quando sai uma versão nova, aparece **"Nova versão disponível → Salvar e atualizar"**: o app
  salva tudo, faz um backup e só então atualiza. Ao voltar, está tudo como você deixou.
- Backups automáticos: na troca de versão, antes de baixar da nuvem, antes de zerar notas,
  antes de restaurar e uma vez por dia. Veja e restaure pelo botão **Backup** no topo.
- No botão **Backup** você também baixa um arquivo `.json` com tudo, para guardar fora do navegador.

## Publicar o site

O Supabase não hospeda páginas HTML. Para colocar o site no ar, use o GitHub Pages:
**Settings → Pages → Branch: `main` / pasta `/ (root)` → Save**.
