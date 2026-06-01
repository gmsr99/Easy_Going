# Master Plan — Arquitetura da Plataforma Easy Going
### De "RAP Nova Escola" (app de um projeto) a "Easy Going" (SaaS multi-cliente para gestão de equipas no terreno)

> Versão 1.0 · Junho 2026
> Documento de **arquitetura**. Complementa, não substitui, o `PLANO_PRODUTO.md` (produto/módulos) e o `Análise App BPM_v2.docx` (negócio, mercado, pricing, go-to-market).

---

## 0. Como ler este documento

Este é o plano da **engenharia**. A tua equipa já tem a estratégia de negócio decidida (marca Easy Going, IPSS como mercado de entrada, pricing, parcerias). O que faltava era o desenho técnico que transforma a app atual — feita para *um* projeto — numa plataforma que serve *muitas* organizações sem reescrever código a cada cliente.

Três decisões foram fixadas para este plano:

1. **Posicionamento:** vertical no terceiro setor (IPSS/associações) como mercado de entrada. *Mas* — e isto é importante — o **motor** é genérico. A verticalização é de *conteúdo e linguagem*, não de código. É o que permite saltar para o Target 2 (empresas de serviços) sem reconstruir nada, como o próprio `Análise BPM` prevê.
2. **Modelo de serviço:** **SaaS partilhado multi-tenant** — uma única instância, todos os clientes na mesma base de dados, isolados por organização com Row Level Security do Supabase.
3. **Entregável desta sessão:** este documento.

Uma frase para guardar: **tudo o que hoje distingue "RAP Nova Escola" de qualquer outro cliente tem de deixar de ser código e passar a ser configuração.**

---

## 1. Visão e objetivos

### Visão
Uma camada operacional para equipas no terreno: cada organização configura a sua própria realidade (nomes, hierarquia, módulos, aparência, documentos) sem nos contactar, e nós operamos uma só plataforma para todas.

### Objetivos de arquitetura (o que tem de ser verdade no fim)
- **Isolamento total** entre organizações: os dados de uma nunca são visíveis a outra, garantido pela base de dados e não apenas pelo código da aplicação.
- **Zero hardcode de cliente:** nomenclatura, módulos ativos, papéis, aparência e templates de documento vivem em configuração por organização.
- **Modularidade comercial:** ligar/desligar módulos por organização é o que sustenta os dois modelos de preço do `Análise BPM` (flat-fee por equipa no social; por módulo/utilizador no privado).
- **Onboarding self-service:** uma nova organização entra, escolhe o tipo de programa, e a plataforma configura-se sozinha com nomenclatura e templates adequados.
- **Evolução sem rutura:** o RAP Nova Escola está em produção e em uso. A transformação é incremental — nunca uma reescrita "big bang".

### O que NÃO é objetivo (âmbito)
Não vamos reescrever a app de raiz, nem mudar de stack, nem construir já todos os módulos do `PLANO_PRODUTO`. Este plano cobre as **fundações** que tornam tudo o resto possível.

---

## 2. Diagnóstico honesto do estado atual

A boa notícia: **já construíste muito mais fundação do que provavelmente tens consciência.** O código atual é uma app FastAPI (Python) + React/TypeScript (Vite, PWA) sobre Supabase (Postgres + Auth + Storage). E já existem peças claramente pensadas para configurabilidade:

| Já existe | Onde | O que já faz |
|---|---|---|
| **Feature flags por módulo** | `system_settings` (migração 045) | `module_chat_enabled`, `module_financeiro_enabled`, `module_estatisticas_enabled`, etc. |
| **Branding configurável** | `system_settings` (045) | `app_name`, `app_logo_url`, `app_primary_color`, `app_support_email` |
| **Patentes (níveis de permissão) configuráveis** | `permission_levels` (046) | Hierarquia ordenada com `allowed_pages` e `allowed_actions` em JSONB — exatamente o conceito que descreveste |
| **Roles como tags** | `roles` (033) | Cargos custom, separados das permissões |
| **Permissões por página e por utilizador** | `role_page_permissions`, `user_page_permissions` (033) | Overrides finos por utilizador |
| **Acesso por projeto** | `user_project_access` (033) | Utilizadores limitados a certos projetos |
| **Sub-projetos opcionais** | `sub_projetos` (049) | Já com flag `usar_sub_projetos` por projeto |
| **Auditoria** | `audit_logs` (045) | Registo de ações admin |
| **Geração de documentos com header/footer configurável** | `pdf_service.py` | Corpo em Python (reportlab), logos por projeto vindos do Storage — **exatamente a abordagem que propuseste** |

A intuição que trouxeste está, na maioria, **já validada pelo teu próprio código.** Não estamos a começar do zero; estamos a generalizar e a multiplicar por N organizações.

A má notícia (o trabalho real):

1. **Não existe multi-tenancy.** Zero referências a "organização/tenant" em todo o código. Toda a configuração acima é **global** — há um só `app_name`, um só conjunto de `permission_levels`, uma só lista de módulos ativos. Para SaaS, cada um destes tem de passar a ser **por organização**.
2. **A nomenclatura está colada à música.** Tabelas `aulas`, `musicas`, `mentores`; patentes chamadas "mentor/produtor"; a página Produção é um kanban de 5 fases de construção de músicas.
3. **A hierarquia é fixa:** `Projeto → Estabelecimento → Turma → Aula`. Falta a flexibilidade que descreveste.
4. **IDs inteiros sequenciais** nas tabelas core. Funciona, mas exige cuidado no isolamento (ver §5).
5. **Sem billing.** Não há ligação entre "módulo ativo" e "subscrição paga".

O salto conceptual mais importante deste plano: **a configuração deixa de ser global e passa a ser por organização.** É a coluna vertebral de tudo o resto.

---

## 3. Princípios de arquitetura (as regras que guiam todas as decisões)

1. **Multi-tenant por defeito.** Toda a tabela de dados de negócio tem `organizacao_id`. Toda a query é, implícita ou explicitamente, filtrada por organização. A regra de isolamento vive na base de dados (RLS), não na confiança do código.
2. **Config sobre código.** Antes de adicionar um `if projeto == "PIS"`, perguntar: "isto devia ser uma definição que o cliente controla?". Quase sempre a resposta é sim.
3. **Núcleo fixo, periferia configurável.** O modelo de dados do núcleo (organização → projeto → … → sessão → registo) é estável. O que é configurável são *nomes*, *campos extra*, *módulos*, *regras* e *aparência* — não a forma das tabelas.
4. **Defaults sensatos, override raro.** Cada organização nova arranca com um preset (ex.: "Terceiro Setor / Educação não-formal") que já traz nomenclatura e módulos adequados. O cliente só mexe no que precisa.
5. **A exceção é um serviço, não uma feature.** Quando um cliente precisa de algo verdadeiramente único (ex.: um template PDF fixo e inalterável imposto por um financiador), isso é **consultoria paga e instalada como configuração**, nunca um ramo de código no produto. Validaste esta lógica e está correta.
6. **Não partir produção.** Cada mudança estrutural é uma migração reversível, testada, com os dados existentes preservados.

---

## 4. Modelo de dados — a entidade "Organização" (tenant)

A peça nova e central. Uma **Organização** é o cliente (uma IPSS, uma associação, uma empresa). Tudo o resto pendura nela.

```
Organização (tenant)  ← a unidade de faturação, isolamento e configuração
├── Configuração da org (nomenclatura, aparência, preset, definições)
├── Módulos contratados (entitlements + billing)
├── Patentes (níveis de permissão)  ← hoje globais; passam a por-org
├── Cargos / Roles (tags)            ← hoje globais; passam a por-org
├── Utilizadores (profiles)
└── Projetos
    └── [Sub-projeto] (opcional)
        └── Estabelecimento
            └── Grupo
                └── [Matéria / Atividade]
                    └── Sessão  ← o objeto operacional principal (hoje "Aula")
                        ├── Registos (foto/PDF/digitalização)
                        ├── Presenças (por beneficiário)
                        └── Avaliação
```

Regra de ouro: **`organizacao_id` em todas as tabelas de dados de negócio e de configuração.** Inclusive nas tabelas que hoje são globais (`system_settings`, `permission_levels`, `roles`).

---

## 5. Multi-tenancy com Supabase RLS (o coração do plano)

### 5.1 Como funciona, em linguagem simples
Row Level Security (RLS) é uma funcionalidade do Postgres/Supabase: defines uma *política* na tabela que diz "uma linha só é visível se a sua `organizacao_id` for igual à organização do utilizador autenticado". A partir daí, **mesmo que o código tenha um bug e esqueça o filtro, a base de dados recusa devolver linhas de outra organização.** É segurança ao nível dos dados, não da aplicação. É o padrão da indústria para SaaS e é exatamente para isto que o Supabase é bom.

A organização do utilizador vem dentro do token de autenticação (JWT). Em SQL fica algo como:

```sql
-- Política aplicada a cada tabela core
CREATE POLICY "isolamento_por_org" ON sessoes
  USING (organizacao_id = (auth.jwt() ->> 'organizacao_id')::int);

-- Super-admin da plataforma (nós) vê tudo:
-- (auth.jwt() ->> 'is_platform_admin')::boolean = true
```

### 5.2 Decisão: RLS partilhado (não schema-por-cliente)
Há três formas de fazer multi-tenancy. Recomendação clara:

| Abordagem | Veredicto |
|---|---|
| **Coluna `organizacao_id` + RLS** (mesmas tabelas, partilhadas) | ✅ **Escolhida.** Simples de operar, escala para centenas de clientes, updates instantâneos para todos, custo mínimo. Ideal para PMEs/IPSS. |
| Schema por cliente | ❌ Complexo de migrar, multiplica manutenção. Só faz sentido com requisitos de isolamento extremos. |
| Base de dados por cliente | ❌ É o "instância dedicada" que descartámos — caro e lento. Fica reservado para o Enterprise pago (a tal exceção-serviço). |

### 5.3 A migração mais delicada — como fazer sem partir produção
O RAP Nova Escola está vivo. A transição para multi-tenant faz-se pelo padrão **"strangler" (estrangulamento gradual)**:

1. **Criar a tabela `organizacoes`** e inserir uma linha: a organização "RAP Nova Escola" (id 1).
2. **Adicionar `organizacao_id` a todas as tabelas core**, com default temporário = 1. Os dados existentes ficam todos atribuídos à organização 1. Nada parte.
3. **Backfill e tornar a coluna obrigatória** (NOT NULL) depois de confirmado.
4. **Injetar `organizacao_id` no JWT** dos utilizadores (via Supabase Auth hook / custom claims).
5. **Ativar RLS tabela a tabela**, testando cada uma. Enquanto não ativas, nada muda no comportamento.
6. **Migrar a configuração global para por-org:** copiar os `system_settings`, `permission_levels` e `roles` atuais para a organização 1.
7. Só depois disto **criar a segunda organização** (o primeiro piloto) e validar o isolamento com testes automáticos que tentam, de propósito, aceder a dados cruzados.

Este é o **caminho crítico** de toda a transformação. Tudo o resto (nomenclatura, kanban genérico, billing) depende de existir o conceito de organização. É a primeira coisa a construir.

### 5.4 Isolamento no Storage (ficheiros)
Os registos (fotos, PDFs) vivem no Supabase Storage. Hoje em buckets partilhados. Passa a haver **prefixo por organização** no caminho (`org_{id}/projeto_{id}/...`) e políticas de Storage que espelham o RLS. Um utilizador da org A nunca lê um ficheiro da org B.

---

## 6. Modularidade e billing (entitlements)

Hoje os módulos são flags globais (`module_financeiro_enabled = true`). Para SaaS, "módulo ligado" tem de significar "módulo **contratado por esta organização**".

**Proposta:** tabela `organizacao_modulos` (entitlements):

```
organizacao_modulos
├── organizacao_id
├── modulo (ex.: "financeiro", "estatisticas", "material", "relatorios_iss")
├── estado (ativo / trial / suspenso)
├── trial_termina_em
└── origem (incluído_no_plano / addon_pago)
```

O frontend e o backend consultam isto para mostrar/esconder módulos e para autorizar endpoints. A app já tem a lógica de esconder páginas por permissão (`permission_levels.allowed_pages`); aqui adiciona-se uma segunda camada: **a página só aparece se o módulo estiver contratado E o utilizador tiver permissão.**

**Sobre os dois modelos de preço do `Análise BPM`:** esta estrutura suporta ambos sem contorções —
- *Social (flat-fee por equipa):* o plano define um bundle de módulos incluídos; o nº de utilizadores controla o tier de preço, não os módulos.
- *Privado (por módulo/utilizador):* cada módulo é um addon com preço próprio; conta-se por utilizador.

**Billing (faseado):** começar **manual** (faturação à parte, ativação dos entitlements à mão no super-admin) durante os pilotos. Integrar Stripe só quando houver volume que justifique. Não construir billing automático antes de ter clientes a pagar — é esforço desperdiçado cedo demais.

---

## 7. Configurabilidade e nomenclatura genérica

### 7.1 Camada de nomenclatura (terminologia por organização)
O objeto "Aula" não pode chamar-se "Aula" para um clube desportivo ou uma equipa de apoio domiciliário. Solução: uma **camada de tradução de termos por organização**, guardada na configuração. As tabelas mantêm nomes técnicos internos (estáveis); a interface mostra o termo que cada organização escolheu.

Proposta de mapa — termos internos vs. rótulos configuráveis:

| Interno (tabela/código, **não muda**) | Hoje (RAP) | Rótulo configurável (default genérico) | Exemplos noutros setores |
|---|---|---|---|
| `projeto` | Projeto | Projeto / Programa | Programa, Contrato, Campanha |
| `sub_projeto` | Sub-projeto | Sub-projeto | Lote, Fase |
| `estabelecimento` | Estabelecimento | Local / Estabelecimento | Escola, Cliente, Obra |
| `grupo` | Turma | Grupo | Turma, Equipa, Rota |
| `materia` | Disciplina | Matéria / Categoria | Disciplina, Serviço, Especialidade |
| `atividade` | Atividade | Atividade | Modalidade, Tipo de visita |
| `sessao` | **Aula** | **Sessão** | Aula, Visita, Intervenção, Consulta |
| `pessoa_terreno` | Mentor | Agente | Técnico, Formador, Auxiliar |
| `beneficiario` | Aluno | Participante / Beneficiário | Utente, Cliente, Aluno |

Recomendação: **renomear internamente "aula" → "sessão"** (é o objeto principal e a mudança é barata agora; só fica mais cara depois), e introduzir desde já a camada de rótulos. Os restantes nomes internos podem ficar como estão e ganhar rótulos.

### 7.2 A hierarquia que propuseste
Propuseste: `SubProjeto (opcional) → Estabelecimento → Grupo → Matéria → Atividade`. Comparando com o que existe (`Projeto → Estabelecimento → Turma → Disciplina → Aula`), está quase lá. A minha opinião, com duas afinações:

- **"Projeto" continua acima do Sub-projeto** (o sub-projeto é opcional, já tens a flag `usar_sub_projetos`). Mantém-se.
- **Distinguir "Atividade" de "Sessão".** Vale a pena separar dois conceitos que se confundem:
  - **Atividade / Matéria** = o *modelo recorrente* ("Aula de Guitarra do Grupo A", "Visita domiciliária semanal ao utente X"). É o template/configuração.
  - **Sessão** = a *ocorrência datada* dessa atividade (a aula de terça às 15h; a visita de 3 de junho). É o que se regista, avalia e exporta.

  Esta separação é o que torna a app útil em qualquer setor: o que muda entre música e apoio domiciliário é o *nome* e os *campos* da atividade, não a mecânica de "agendar ocorrências e registá-las".

- **Tornar cada nível ativável.** Nem toda a organização precisa de "Matéria". A hierarquia deve permitir saltar níveis por configuração (como o sub-projeto já faz).

### 7.3 Campos personalizados (custom fields)
Para não andar a adicionar colunas por cada cliente, as entidades principais (sessão, beneficiário) ganham **campos extra definidos em configuração** (guardados em JSONB). É a abordagem que o próprio `PLANO_PRODUTO` já documenta (config-driven, à la Aam Digital). Isto evita 90% dos pedidos de "preciso de um campo só meu" virarem trabalho de engenharia.

---

## 8. Permissões: patentes + cargos (generalizar o que já tens)

O teu modelo mental — **Admin → Direção → Coordenação → Agente Produtor → Agente no Campo** como *níveis*, e os cargos como *tags livres* — é exatamente o que a migração 046 já implementa, só que com nomes de música. O trabalho é:

1. **Tornar `permission_levels` e `roles` por-organização** (adicionar `organizacao_id`).
2. **Renomear as patentes-base para termos genéricos** e neutros:

   | Nível (genérico) | Hoje (RAP) |
   |---|---|
   | Administrador (plataforma) | root / IT support |
   | Direção | direcao |
   | Coordenação | coordenador |
   | Agente sénior / Produtor | produtor |
   | Agente no terreno | mentor |

3. **Manter os cargos (`roles`) como tags 100% livres** que cada organização escreve à sua maneira ("Educador Social", "Fisioterapeuta", "Monitor"), independentes do nível de permissão. Já está assim modelado — só falta o `organizacao_id` e a edição no backoffice.

Resumindo: a **patente** decide *o que podes fazer*; o **cargo** decide *como te chamas*. Esta separação que descreveste é a correta e já está meio-construída.

---

## 9. Produção → motor de workflow (kanban genérico)

A página Produção é hoje um kanban fixo de 5 fases de construção de músicas. A generalização: um **motor de workflow configurável** por organização (ou por tipo de objeto). Cada organização define:

- O **objeto** que percorre o fluxo (música, candidatura, processo de utente, peça de equipamento…).
- As **fases/colunas** (nomes, ordem, cores).
- Que **patente/cargo** pode mover um objeto de cada fase para a seguinte (as permissões de transição que mencionaste).
- Regras simples opcionais ("ao entrar na fase X, notificar Y"; "só avança se o campo Z estiver preenchido").

Tecnicamente é o que o `PLANO_PRODUTO` chama "Program Rules Engine": um conjunto de fases + transições + condições guardado em configuração e avaliado no frontend, validado no backend. O kanban atual de músicas torna-se *uma instância* deste motor, não um caso especial em código.

---

## 10. Geração de documentos (a tua preocupação — e estás certo)

A abordagem que descreveste é a correta, e **já a tens implementada** no `pdf_service.py`: corpo do documento construído em Python (reportlab), com header e footer configuráveis por projeto (logos carregados do Storage). Confirmação e plano:

- **Manter o corpo em código, parametrizado.** Folhas de registo, notas de honorário, mapas de atividade — o *layout* do corpo é nosso, em Python; os *dados* são injetados na hora da exportação; o *header/footer/logos/cores* são configuração por organização (e por projeto).
- **A exceção PIS (template PDF fixo e inalterável imposto por um terceiro) é tratada como serviço pago.** O cliente que precisa de um PDF mapeado campo-a-campo, imposto por um financiador, contrata-nos a instalação dessa configuração específica. Não entra no produto-base como ramo de código. **Esta decisão é sólida** e protege a manutenibilidade do produto.
- **Onde guardar a config do documento:** por organização/projeto — quais os logos, cores, textos de cabeçalho, e que "tipos de documento" estão disponíveis. O motor de geração lê esta config e produz o PDF.

A única evolução a planear: hoje a config de logos está por projeto; passa a estar dentro do guarda-chuva da organização (org → projeto), coerente com o resto.

---

## 11. Backoffice / Admin — dois níveis distintos

Hoje tens uma página "Admin". Para SaaS, o backoffice tem de se separar em **dois âmbitos** com audiências diferentes:

1. **Super-admin da plataforma (nós, Easy Going).** Gestão de organizações, ativação de módulos/entitlements, faturação, suporte, auditoria global, criação de presets. Os clientes nunca veem isto. Idealmente uma área separada (ex.: `/platform`), protegida pela claim `is_platform_admin` no JWT.
2. **Admin da organização (o cliente).** Dentro da app de cada cliente: aparência (nome, logo, cores — já existe), nomenclatura, patentes e cargos, utilizadores, módulos contratados (ver/gerir trials), configuração de documentos, definições do workflow. Pode continuar a chamar-se "Admin" ou, mais claro, **"Definições"** / **"Configurações da Organização"**.

Sobre o nome: "Admin" funciona, mas à medida que cresce convém a distinção visual entre *configurar a minha organização* (cliente) e *gerir a plataforma* (nós). Recomendo **"Definições" para o cliente** e uma área **"Plataforma" separada para nós**.

---

## 12. Stack e infraestrutura

### 12.1 Supabase — sim, manter
Manter o Supabase é a escolha certa, e por uma razão de fundo: **o RLS que sustenta todo o multi-tenancy é nativo do Supabase.** Trocar agora seria deitar fora a fundação. Notas:

- **Free tier:** ótimo para desenvolvimento e primeiros pilotos. Mas tem limites (pausa o projeto por inatividade, limites de storage/conexões) **incompatíveis com produção a sério.** Plano: passar a **Supabase Pro (~25 USD/mês)** quando o primeiro cliente pagante entrar. É custo operacional previsível e baixo.
- **Backups e residência de dados:** o Pro traz backups diários. Para o argumento RGPD do sector social, confirmar a região (UE) do projeto Supabase. É um ponto de venda, não só compliance.

### 12.2 Backend FastAPI + Frontend React PWA — manter
A separação backend (FastAPI) / frontend (React) está bem. O frontend já é uma **PWA** (tens `manifest.json` e `sw.js`). Isto liga-se diretamente à decisão em aberto do `Análise BPM`:

### 12.3 A decisão "App nativa vs. Web" — recomendação
O `Análise BPM` deixa-a em aberto e é uma boa pergunta. A minha recomendação, equilibrando o custo de uma equipa pequena com a necessidade de funcionar no terreno:

**Não construir nativo agora. Reforçar a PWA, e só depois embrulhá-la em nativo se for preciso — via Capacitor — em vez de reescrever.**

Raciocínio:
- A maior parte do que se atribui ao "nativo" (instalável no telemóvel, ícone no ecrã, notificações push, geolocalização, câmara) uma **PWA já faz**, e a tua já está a meio caminho.
- O *offline real* (registar no terreno sem rede e sincronizar depois) é o argumento mais forte para nativo — mas também é alcançável numa PWA bem feita (IndexedDB + fila de sincronização + service worker). É trabalho, mas não exige duas apps nativas.
- **Capacitor** permite, mais tarde, empacotar a mesma base de código React numa app iOS/Android publicável nas stores, ganhando acesso nativo onde a PWA fica curta — sem reescrever. É a ponte custo/capacidade que o próprio documento sugere ("abordagem híbrida com base única").
- Reescrever em nativo agora, com 3 pessoas e produto ainda por validar, é o caminho mais caro e arriscado. Fica para quando a base instalada justificar.

Resumo: **PWA-first → offline robusto → Capacitor quando necessário.** Não duas apps nativas de raiz.

---

## 13. Roadmap arquitetural faseado

Alinhado com as fases do `Análise BPM`, mas na ótica da engenharia. **A ordem importa: cada fase desbloqueia a seguinte.**

### Fase A — Fundação multi-tenant (o caminho crítico)
*Sem isto, nada do resto faz sentido.*
- Tabela `organizacoes`; `organizacao_id` em todas as tabelas core; migração strangler (§5.3).
- `organizacao_id` no JWT; ativação de RLS tabela a tabela; isolamento de Storage.
- Migrar configuração global → por-organização (`system_settings`, `permission_levels`, `roles`).
- Testes automáticos de isolamento (tentar aceder a dados cruzados deve falhar).
- **Critério de pronto:** criar uma 2ª organização vazia e provar que não vê nada da 1ª.

### Fase B — Generalização do núcleo
- Renomear "aula" → "sessão" internamente; introduzir a camada de rótulos (§7.1).
- Tornar a hierarquia configurável e os níveis ativáveis (§7.2); separar Atividade (modelo) de Sessão (ocorrência).
- Renomear patentes-base para termos genéricos; backoffice de patentes e cargos por org (§8).
- Campos personalizados (JSONB) em sessão e beneficiário (§7.3).

### Fase C — Configurabilidade comercial
- `organizacao_modulos` (entitlements) + verificação no front/back (§6).
- Backoffice em dois níveis: Plataforma (nós) e Definições (cliente) (§11).
- Onboarding self-service com presets por tipo de programa.
- Config de documentos por organização (§10).

### Fase D — Diferenciação de produto (a partir do `PLANO_PRODUTO`)
- Motor de workflow genérico (kanban configurável) (§9).
- Módulos verticais do terceiro setor (Beneficiários, Relatórios ISS/FSE, Assinaturas, RGPD Pro) — a "barreira de contexto" que o `Análise BPM` identifica como vantagem.
- Offline robusto na PWA; geolocalização/geofence.

### Fase E — Escala
- Billing automático (Stripe); marketplace de módulos self-service.
- Capacitor (nativo) se/quando a adoção justificar.
- Portal do beneficiário; integrações (Google/Microsoft, faturação).

---

## 14. Riscos e decisões ainda em aberto

| Tema | Risco / decisão | Recomendação |
|---|---|---|
| **Migração multi-tenant** | É a mudança mais arriscada; toca em produção | Fazer em ambiente de teste primeiro (branch Supabase), com backup, e só depois em produção. Testes de isolamento obrigatórios. |
| **Esforço vs. equipa pequena** | 3 pessoas, muito por construir | Disciplina de fases. Não construir Fase D/E antes de A/B estarem sólidas. Resistir à tentação de features bonitas cedo demais (o próprio `Análise BPM` avisa isto). |
| **Renomear "aula"→"sessão"** | Toca em muitos ficheiros | Vale a pena agora (barato); fica caro depois. Mas depende da Fase A estar feita. |
| **Free tier Supabase** | Pausa projetos inativos; impróprio para produção | Migrar para Pro ao primeiro cliente pagante. |
| **Billing** | Construir cedo demais é desperdício | Manual durante pilotos; Stripe só com volume. |
| **Nativo vs. web** | Decisão estratégica do `Análise BPM` | PWA-first + Capacitor depois (§12.3). Não reescrever em nativo agora. |
| **Onde correr o backend** | FastAPI precisa de hosting | Avaliar (Railway/Render/Fly) na Fase C; fora do âmbito desta sessão. |
| **Modelo de dados de billing dual** | Flat-fee (social) vs. por-utilizador (privado) | A estrutura de entitlements (§6) suporta ambos; decidir os bundles concretos com a equipa comercial. |

---

## 15. O primeiro passo concreto

Se concordares com este plano, o arranque natural — e o único que faz sentido tecnicamente fazer primeiro — é a **Fase A**: desenhar em detalhe a tabela `organizacoes`, a lista exata de tabelas que recebem `organizacao_id`, as políticas RLS, e o script de migração strangler que não parte o RAP Nova Escola em produção. Posso preparar esse desenho técnico detalhado (schema + migrações + plano de rollout) quando quiseres avançar.

---

*Documento vivo. Próxima revisão sugerida: após validação em equipa e antes de iniciar a Fase A.*
