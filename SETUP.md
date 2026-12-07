# ICE CINEMA — versão gratuita com backend

## O que vem pronto
- Interface responsiva para celular e computador.
- Catálogo compartilhado via Supabase.
- Busca e filtro por gênero.
- Cadastro/login por e-mail e senha.
- Votação compartilhada (um voto por conta, pode alterar).
- Sugestões de filmes para usuários autenticados.
- Painel de administrador para cadastrar/remover filmes e configurar LIVE.
- Player HTML5 para MP4/HLS e embed de vídeo YouTube.
- Botão para copiar PIX e link de apoio configuráveis.
- Termos iniciais e PWA básico.

## Limites reais do modo gratuito
O site pode ser publicado em camadas gratuitas, mas não significa streaming de filmes sem limite.
- Supabase Free tem cotas de banco, autenticação, armazenamento e tráfego; projetos gratuitos podem pausar após uma semana de inatividade.
- Vercel Hobby é gratuito para projetos pessoais e tem limites de uso.
- Não hospede filmes completos no Supabase: o plano grátis tem armazenamento e tráfego pequenos, inadequados para vídeo longo. Use player/hosting que você tenha direito de usar, com licença e limites claros.
- Uma LIVE gratuita pode ser incorporada de uma plataforma como YouTube, desde que a conta do canal e a transmissão estejam configuradas. O site não cria a live por si só.
- PIX voluntário pode ser mostrado como chave para copiar; não há cobrança automática nem confirmação de pagamento integrada.
- Domínio próprio .com.br normalmente custa; use o subdomínio gratuito da hospedagem.

## Publicar sem pagar

### 1. Criar Supabase
1. Acesse https://supabase.com/ e crie conta/projeto no plano Free.
2. Abra SQL Editor > New query.
3. Cole e execute todo o arquivo `supabase-schema.sql`.
4. Em Project Settings > API, copie Project URL e anon/public key.

### 2. Configurar o site
1. Abra `config.js`.
2. Substitua `https://SEU-PROJETO.supabase.co` pela Project URL.
3. Substitua `SUA-CHAVE-ANON-PUBLICA` pela anon/public key.
4. Opcional: informe uma chave PIX em `PIX_KEY` e um link de apoio em `DONATION_URL`.
5. Não coloque `service_role` key, senha ou segredo no site.

### 3. Criar administrador
1. Faça deploy do site e crie uma conta pelo botão Entrar > Criar conta.
2. No Supabase, Authentication > Users, copie o UUID dessa conta.
3. No SQL Editor execute:
   `update public.profiles set is_admin = true where id = 'SEU-UUID';`
4. Saia e entre novamente. O botão de topo passará a abrir o painel administrativo.

### 4. Publicar gratuitamente
Opção simples: GitHub Pages.
1. Crie um repositório público no GitHub.
2. Envie os arquivos desta pasta para a raiz do repositório.
3. Em Settings > Pages, escolha Deploy from a branch, branch `main`, folder `/root`.
4. Aguarde o endereço `https://SEU-USUARIO.github.io/SEU-REPOSITORIO/`.

Alternativa: Vercel Hobby (uso pessoal): https://vercel.com/
Importe o repositório e faça deploy. Use o endereço gratuito `*.vercel.app`.

### 5. Vídeos e LIVE
- No painel Admin, adicione filmes somente depois de confirmar os direitos de exibição da versão exata (filme, áudio, dublagem, legendas, restauração e cartaz).
- Vídeos MP4/HLS: informe URL HTTPS direta de um arquivo ou playlist que você controla ou está autorizado a incorporar.
- YouTube: cole o link do vídeo; o player converte links youtube.com/watch e youtu.be para embed.
- LIVE: no painel admin, use URL `https://www.youtube.com/embed/VIDEO_ID` da transmissão autorizada. Para live futura, confirme se o vídeo já está disponível para incorporação.
- Não use links de sites de streaming de terceiros sem autorização de retransmissão.

## Segurança
- RLS é habilitado no SQL. Não desative.
- `anon/public key` é feita para uso no navegador; a proteção depende das políticas RLS.
- Nunca exponha a chave `service_role`.
- A conta de administrador é promovida manualmente via SQL.
- Antes de uso comercial, revise privacidade, termos, suporte, moderação, licenças e segurança.

## Arquivos
- `index.html`: aplicação.
- `config.js`: chaves públicas e configurações públicas.
- `supabase-schema.sql`: tabelas, view, trigger e políticas RLS.
- `termos.html`: termos/privacidade iniciais para editar.
- `manifest.webmanifest`: metadados PWA.
- `icon.svg`: ícone vetorial.
