-- ============================================================
-- RAP Nova Escola — Schema Completo (public schema)
-- Gerado em: 2026-06-01 10:51:05
-- INSTRUÇÕES: Colar e executar no SQL Editor de um novo projeto Supabase
-- O Supabase cria automaticamente: auth.users, storage, extensões base
-- ============================================================

SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;

-- ============================================================
-- TABLES
-- ============================================================

CREATE TABLE IF NOT EXISTS public."alunos" (
    "id" SERIAL NOT NULL,
    "turma_id" INTEGER NOT NULL,
    "nome" VARCHAR(255) NOT NULL,
    "criado_em" TIMESTAMPTZ DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public."atalhos" (
    "id" SERIAL NOT NULL,
    "titulo" TEXT NOT NULL,
    "descricao" TEXT,
    "url" TEXT NOT NULL,
    "imagem_url" TEXT,
    "ordem" INTEGER DEFAULT 0,
    "criado_em" TIMESTAMPTZ DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public."audit_logs" (
    "id" SERIAL NOT NULL,
    "user_id" UUID,
    "user_email" TEXT,
    "action" TEXT NOT NULL,
    "target_type" TEXT,
    "target_id" TEXT,
    "details" JSONB,
    "ip_address" TEXT,
    "created_at" TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public."aula_equipamento" (
    "id" SERIAL NOT NULL,
    "aula_id" INTEGER NOT NULL,
    "item_id" INTEGER NOT NULL
);

CREATE TABLE IF NOT EXISTS public."aula_evidencias" (
    "id" SERIAL NOT NULL,
    "aula_id" INTEGER NOT NULL,
    "storage_path" TEXT NOT NULL,
    "criado_por" UUID,
    "criado_em" TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public."aula_participantes" (
    "id" SERIAL NOT NULL,
    "aula_id" INTEGER NOT NULL,
    "user_id" TEXT NOT NULL,
    "criado_em" TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS public."aula_registos" (
    "id" SERIAL NOT NULL,
    "aula_id" INTEGER NOT NULL,
    "storage_path" TEXT NOT NULL,
    "criado_por" TEXT NOT NULL,
    "criado_em" TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS public."aulas" (
    "id" SERIAL NOT NULL,
    "projeto_id" INTEGER,
    "turma_id" INTEGER,
    "mentor_id" INTEGER,
    "tipo" VARCHAR(50) DEFAULT 'pratica_escrita'::character varying,
    "data_hora" TIMESTAMP NOT NULL,
    "duracao_minutos" INTEGER DEFAULT 90,
    "estado" VARCHAR(50) DEFAULT 'pendente'::character varying,
    "local" VARCHAR(255),
    "tema" VARCHAR(255),
    "objetivos" TEXT,
    "observacoes" TEXT,
    "criado_em" TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    "atualizado_em" TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    "is_autonomous" BOOLEAN NOT NULL DEFAULT false,
    "is_realized" BOOLEAN NOT NULL DEFAULT false,
    "tipo_atividade" TEXT,
    "responsavel_user_id" TEXT,
    "musica_id" INTEGER,
    "avaliacao" SMALLINT,
    "obs_termino" TEXT,
    "atividade_uuid" UUID,
    "sumario" TEXT,
    "codigo_sessao" TEXT,
    "tarefa_id" INTEGER,
    "feedback_audio_path" TEXT,
    "leva_carro" BOOLEAN
);

CREATE TABLE IF NOT EXISTS public."chat_channels" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "name" VARCHAR(100) NOT NULL DEFAULT ''::character varying,
    "type" VARCHAR(10) NOT NULL,
    "created_at" TIMESTAMPTZ DEFAULT now(),
    "description" TEXT
);

CREATE TABLE IF NOT EXISTS public."chat_members" (
    "id" SERIAL NOT NULL,
    "channel_id" UUID NOT NULL,
    "user_id" UUID NOT NULL,
    "joined_at" TIMESTAMPTZ DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public."chat_messages" (
    "id" SERIAL NOT NULL,
    "channel_id" UUID NOT NULL,
    "sender_id" UUID NOT NULL,
    "content" TEXT NOT NULL,
    "created_at" TIMESTAMPTZ DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public."chat_read_receipts" (
    "user_id" UUID NOT NULL,
    "channel_id" UUID NOT NULL,
    "last_read_at" TIMESTAMPTZ DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public."contactos_estabelecimento" (
    "id" SERIAL NOT NULL,
    "estabelecimento_id" INTEGER NOT NULL,
    "tipo" VARCHAR(20) NOT NULL,
    "valor" TEXT NOT NULL,
    "descricao" TEXT
);

CREATE TABLE IF NOT EXISTS public."disciplina_atividades" (
    "id" SERIAL NOT NULL,
    "disciplina_id" INTEGER NOT NULL,
    "nome" TEXT NOT NULL,
    "is_autonomous" BOOLEAN NOT NULL DEFAULT false,
    "horas" NUMERIC NOT NULL,
    "sessoes" INTEGER,
    "role" TEXT NOT NULL,
    "ordem" INTEGER DEFAULT 0,
    "criado_em" TIMESTAMPTZ DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public."disciplinas" (
    "id" SERIAL NOT NULL,
    "nome" VARCHAR(100) NOT NULL,
    "descricao" TEXT,
    "musicas_previstas" INTEGER DEFAULT 7,
    "horas_previstas" NUMERIC,
    "sessoes" INTEGER,
    "horas_trabalho_autonomo" NUMERIC,
    "horas_trabalho_autonomo_coordenador" NUMERIC,
    "duracao_minutos" INTEGER DEFAULT 120,
    "num_producoes" INTEGER DEFAULT 0,
    "ativo" BOOLEAN DEFAULT true,
    "ordem" INTEGER DEFAULT 0
);

CREATE TABLE IF NOT EXISTS public."equipamento_historico" (
    "id" SERIAL NOT NULL,
    "item_id" INTEGER NOT NULL,
    "user_id" UUID NOT NULL,
    "user_nome" VARCHAR(255),
    "data_utilizacao" TIMESTAMPTZ NOT NULL DEFAULT now(),
    "aula_id" INTEGER,
    "observacoes" TEXT
);

CREATE TABLE IF NOT EXISTS public."estabelecimentos" (
    "id" SERIAL NOT NULL,
    "nome" VARCHAR(255) NOT NULL,
    "tipo" VARCHAR(50) DEFAULT 'escola'::character varying,
    "morada" TEXT,
    "codigo_postal" VARCHAR(20),
    "cidade" VARCHAR(100),
    "telefone" VARCHAR(50),
    "email" VARCHAR(255),
    "pessoa_contacto" VARCHAR(255),
    "observacoes" TEXT,
    "ativa" BOOLEAN DEFAULT true,
    "criado_em" TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    "atualizado_em" TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    "sigla" VARCHAR(20),
    "latitude" FLOAT8,
    "longitude" FLOAT8,
    "nome_apresentacao" VARCHAR(255)
);

CREATE TABLE IF NOT EXISTS public."estudio_reservas" (
    "id" SERIAL NOT NULL,
    "data" DATE NOT NULL,
    "hora_inicio" TIME NOT NULL,
    "hora_fim" TIME NOT NULL,
    "tipo" VARCHAR(50) NOT NULL,
    "artista_turma" VARCHAR(255) NOT NULL,
    "projeto_musica" VARCHAR(255) NOT NULL,
    "responsavel_id" UUID,
    "criado_por_id" UUID,
    "notas" TEXT,
    "criado_em" TIMESTAMPTZ DEFAULT timezone('utc'::text, now())
);

CREATE TABLE IF NOT EXISTS public."kit_categorias" (
    "id" SERIAL NOT NULL,
    "nome" VARCHAR(255) NOT NULL
);

CREATE TABLE IF NOT EXISTS public."kit_itens" (
    "id" SERIAL NOT NULL,
    "categoria_id" INTEGER NOT NULL,
    "nome" VARCHAR(255) NOT NULL,
    "identificador" VARCHAR(100),
    "estado" VARCHAR(50) DEFAULT 'excelente'::character varying,
    "observacoes" TEXT,
    "localizacao_id" INTEGER,
    "ultimo_responsavel_id" UUID,
    "ultima_utilizacao" TIMESTAMPTZ,
    "uuid" UUID NOT NULL DEFAULT gen_random_uuid(),
    "localizacao_tipo" VARCHAR(50),
    "localizacao_ref_id" VARCHAR(255),
    "localizacao_nome" VARCHAR(255),
    "localizacao_atualizada_em" TIMESTAMPTZ,
    "localizacao_atualizada_por" UUID
);

CREATE TABLE IF NOT EXISTS public."logs" (
    "id" SERIAL NOT NULL,
    "tipo_acao" VARCHAR(50) NOT NULL,
    "entidade" VARCHAR(50) NOT NULL,
    "entidade_id" INTEGER,
    "descricao" TEXT NOT NULL,
    "usuario" VARCHAR(255),
    "dados_adicionais" TEXT,
    "criado_em" TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS public."mentores" (
    "id" SERIAL NOT NULL,
    "nome" VARCHAR(255) NOT NULL,
    "email" VARCHAR(255),
    "telefone" VARCHAR(50),
    "perfil" VARCHAR(50) DEFAULT 'generalista'::character varying,
    "biografia" TEXT,
    "disponibilidade" TEXT,
    "observacoes" TEXT,
    "ativo" BOOLEAN DEFAULT true,
    "criado_em" TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    "atualizado_em" TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    "user_id" UUID,
    "morada" TEXT,
    "latitude" FLOAT8,
    "longitude" FLOAT8
);

CREATE TABLE IF NOT EXISTS public."musicas" (
    "id" SERIAL NOT NULL,
    "titulo" VARCHAR(255) NOT NULL,
    "estado" VARCHAR(50) NOT NULL DEFAULT 'gravação'::character varying,
    "turma_id" INTEGER,
    "disciplina" VARCHAR(100),
    "arquivado" BOOLEAN DEFAULT false,
    "criado_em" TIMESTAMPTZ DEFAULT timezone('utc'::text, now()),
    "responsavel_id" UUID,
    "criador_id" UUID,
    "feedback" TEXT,
    "link_demo" TEXT,
    "updated_at" TIMESTAMPTZ DEFAULT timezone('utc'::text, now()),
    "misturado_por_id" UUID,
    "revisto_por_id" UUID,
    "finalizado_por_id" UUID,
    "deadline" DATE,
    "notas" TEXT,
    "projeto_id" INTEGER,
    "disciplina_id" INTEGER,
    "fase_deadline" DATE,
    "mistura_atribuida_em" TIMESTAMPTZ,
    "edicao_iniciada_em" TIMESTAMPTZ,
    "arquivado_em" TIMESTAMPTZ
);

CREATE TABLE IF NOT EXISTS public."notificacoes" (
    "id" SERIAL NOT NULL,
    "user_id" UUID NOT NULL,
    "tipo" VARCHAR(50) NOT NULL,
    "titulo" VARCHAR(255) NOT NULL,
    "mensagem" TEXT NOT NULL,
    "link" VARCHAR(255),
    "lida" BOOLEAN DEFAULT false,
    "criado_em" TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    "metadados" JSONB
);

CREATE TABLE IF NOT EXISTS public."permission_levels" (
    "id" SERIAL NOT NULL,
    "name" VARCHAR(50) NOT NULL,
    "label" VARCHAR(100) NOT NULL,
    "level_order" INTEGER NOT NULL,
    "allowed_pages" JSONB NOT NULL DEFAULT '[]'::jsonb,
    "allowed_actions" JSONB NOT NULL DEFAULT '{}'::jsonb,
    "is_system" BOOLEAN NOT NULL DEFAULT false,
    "color" VARCHAR(20) DEFAULT NULL::character varying,
    "created_at" TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public."produtores" (
    "id" SERIAL NOT NULL,
    "nome" VARCHAR(255) NOT NULL,
    "email" VARCHAR(255),
    "ativo" BOOLEAN DEFAULT true,
    "telefone" VARCHAR(50),
    "biografia" TEXT,
    "created_at" TIMESTAMPTZ DEFAULT timezone('utc'::text, now()),
    "user_id" UUID,
    "perfil" VARCHAR(50),
    "criado_em" TIMESTAMP DEFAULT now(),
    "atualizado_em" TIMESTAMP DEFAULT now(),
    "disponibilidade" TEXT,
    "observacoes" TEXT
);

CREATE TABLE IF NOT EXISTS public."profiles" (
    "id" UUID NOT NULL,
    "email" TEXT,
    "full_name" TEXT,
    "role" TEXT,
    "avatar_url" TEXT,
    "created_at" TIMESTAMPTZ NOT NULL DEFAULT timezone('utc'::text, now()),
    "updated_at" TIMESTAMPTZ NOT NULL DEFAULT timezone('utc'::text, now()),
    "is_root" BOOLEAN NOT NULL DEFAULT false,
    "project_scoped" BOOLEAN NOT NULL DEFAULT false,
    "producao_cols" text[],
    "is_coordenacao" BOOLEAN NOT NULL DEFAULT false,
    "is_direcao" BOOLEAN NOT NULL DEFAULT false,
    "nif" VARCHAR(20),
    "morada" TEXT,
    "cod_postal" VARCHAR(20),
    "funcao" TEXT,
    "permission_level_id" INTEGER,
    "matricula_viatura" VARCHAR(50)
);

CREATE TABLE IF NOT EXISTS public."projeto_estabelecimentos" (
    "projeto_id" INTEGER NOT NULL,
    "estabelecimento_id" INTEGER NOT NULL,
    "sub_projeto_id" INTEGER
);

CREATE TABLE IF NOT EXISTS public."projetos" (
    "id" SERIAL NOT NULL,
    "nome" VARCHAR(255) NOT NULL,
    "descricao" TEXT,
    "data_inicio" DATE,
    "data_fim" DATE,
    "estado" VARCHAR(50) DEFAULT 'planejamento'::character varying,
    "observacoes" TEXT,
    "criado_em" TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    "atualizado_em" TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    "requer_digitalizacao" BOOLEAN DEFAULT false,
    "tem_pre_registos" BOOLEAN NOT NULL DEFAULT false,
    "codigo_projeto" TEXT,
    "logo_esq_path" TEXT,
    "logo_dir_path" TEXT,
    "footer_path" TEXT,
    "usar_template_proprio" BOOLEAN NOT NULL DEFAULT false,
    "usa_template_pis" BOOLEAN NOT NULL DEFAULT false,
    "honorario_entidade" TEXT,
    "honorario_morada" TEXT,
    "honorario_cod_postal" VARCHAR(20),
    "honorario_nipc" VARCHAR(20),
    "honorario_designacao" TEXT,
    "usar_sub_projetos" BOOLEAN DEFAULT false,
    "usar_template_km_proprio" BOOLEAN DEFAULT false
);

CREATE TABLE IF NOT EXISTS public."push_subscriptions" (
    "id" SERIAL NOT NULL,
    "user_id" UUID NOT NULL,
    "endpoint" TEXT NOT NULL,
    "p256dh" TEXT NOT NULL,
    "auth" TEXT NOT NULL,
    "criado_em" TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS public."registos" (
    "id" SERIAL NOT NULL,
    "aula_id" INTEGER NOT NULL,
    "user_id" TEXT NOT NULL,
    "numero_sessao" TEXT,
    "objetivos_gerais" TEXT,
    "sumario" TEXT,
    "participantes" JSONB DEFAULT '[]'::jsonb,
    "criado_em" TIMESTAMPTZ DEFAULT now(),
    "atividade" TEXT,
    "data_registo" TEXT,
    "local_registo" TEXT,
    "horario" TEXT,
    "tecnicos" TEXT,
    "kms_percorridos" NUMERIC(8,2),
    "leva_carro" BOOLEAN
);

CREATE TABLE IF NOT EXISTS public."role_page_permissions" (
    "id" SERIAL NOT NULL,
    "role_id" INTEGER NOT NULL,
    "page_slug" VARCHAR(50) NOT NULL
);

CREATE TABLE IF NOT EXISTS public."roles" (
    "id" SERIAL NOT NULL,
    "name" VARCHAR(100) NOT NULL,
    "label" VARCHAR(100) NOT NULL,
    "is_system" BOOLEAN NOT NULL DEFAULT false,
    "created_at" TIMESTAMPTZ NOT NULL DEFAULT now(),
    "default_permission_level_id" INTEGER,
    "color" VARCHAR(20) DEFAULT NULL::character varying
);

CREATE TABLE IF NOT EXISTS public."sub_projetos" (
    "id" SERIAL NOT NULL,
    "projeto_id" INTEGER NOT NULL,
    "nome" VARCHAR(255) NOT NULL,
    "descricao" TEXT,
    "criado_em" TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    "atualizado_em" TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS public."system_settings" (
    "key" VARCHAR(100) NOT NULL,
    "value" JSONB NOT NULL,
    "label" VARCHAR(255),
    "description" TEXT,
    "updated_at" TIMESTAMPTZ NOT NULL DEFAULT now(),
    "updated_by" UUID
);

CREATE TABLE IF NOT EXISTS public."tarefa_atribuicoes" (
    "id" SERIAL NOT NULL,
    "tarefa_id" INTEGER NOT NULL,
    "user_id" UUID NOT NULL,
    "estado" VARCHAR(20) NOT NULL DEFAULT 'pendente'::character varying,
    "concluida_em" TIMESTAMP
);

CREATE TABLE IF NOT EXISTS public."tarefas" (
    "id" SERIAL NOT NULL,
    "titulo" TEXT NOT NULL,
    "descricao" TEXT,
    "prioridade" VARCHAR(10) NOT NULL DEFAULT 'medio'::character varying,
    "data_limite" DATE,
    "criado_por" UUID NOT NULL,
    "created_at" TIMESTAMP DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public."turma_atividades" (
    "uuid" UUID NOT NULL DEFAULT gen_random_uuid(),
    "turma_disciplina_id" INTEGER NOT NULL,
    "nome" VARCHAR(200) NOT NULL,
    "codigo" VARCHAR(50),
    "sessoes_previstas" INTEGER DEFAULT 0,
    "horas_por_sessao" NUMERIC DEFAULT 0,
    "musicas_previstas" INTEGER DEFAULT 0,
    "criado_em" TIMESTAMPTZ DEFAULT now(),
    "is_autonomous" BOOLEAN NOT NULL DEFAULT false,
    "role" TEXT
);

CREATE TABLE IF NOT EXISTS public."turma_disciplinas" (
    "id" SERIAL NOT NULL,
    "turma_id" INTEGER NOT NULL,
    "nome" VARCHAR(200) NOT NULL,
    "descricao" TEXT,
    "musicas_previstas" INTEGER DEFAULT 0,
    "criado_em" TIMESTAMPTZ DEFAULT now(),
    "disciplina_id" INTEGER
);

CREATE TABLE IF NOT EXISTS public."turma_disciplinas_old" (
    "id" SERIAL NOT NULL,
    "turma_id" INTEGER NOT NULL,
    "disciplina_id" INTEGER NOT NULL,
    "horas_previstas" INTEGER
);

CREATE TABLE IF NOT EXISTS public."turmas" (
    "id" SERIAL NOT NULL,
    "estabelecimento_id" INTEGER NOT NULL,
    "nome" VARCHAR(255) NOT NULL,
    "ano_escolar" VARCHAR(20),
    "numero_alunos" INTEGER,
    "faixa_etaria" VARCHAR(50),
    "nivel_rap" VARCHAR(50) DEFAULT 'iniciante'::character varying,
    "observacoes" TEXT,
    "ativa" BOOLEAN DEFAULT true,
    "criado_em" TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    "atualizado_em" TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    "sessoes_previstas" INTEGER,
    "musicas_previstas" INTEGER DEFAULT 7
);

CREATE TABLE IF NOT EXISTS public."user_page_permissions" (
    "id" SERIAL NOT NULL,
    "user_id" UUID NOT NULL,
    "page_slug" VARCHAR(50) NOT NULL,
    "granted" BOOLEAN NOT NULL DEFAULT true
);

CREATE TABLE IF NOT EXISTS public."user_project_access" (
    "id" SERIAL NOT NULL,
    "user_id" UUID NOT NULL,
    "projeto_id" INTEGER NOT NULL
);

CREATE TABLE IF NOT EXISTS public."user_projeto_rates" (
    "id" SERIAL NOT NULL,
    "user_id" UUID NOT NULL,
    "projeto_id" INTEGER NOT NULL,
    "valor_hora" NUMERIC(10,2) NOT NULL DEFAULT 0
);

-- ============================================================
-- PRIMARY KEYS
-- ============================================================
ALTER TABLE public."alunos" ADD CONSTRAINT "alunos_pkey" PRIMARY KEY ("id");
ALTER TABLE public."atalhos" ADD CONSTRAINT "atalhos_pkey" PRIMARY KEY ("id");
ALTER TABLE public."audit_logs" ADD CONSTRAINT "audit_logs_pkey" PRIMARY KEY ("id");
ALTER TABLE public."aula_equipamento" ADD CONSTRAINT "aula_equipamento_pkey" PRIMARY KEY ("id");
ALTER TABLE public."aula_evidencias" ADD CONSTRAINT "aula_evidencias_pkey" PRIMARY KEY ("id");
ALTER TABLE public."aula_participantes" ADD CONSTRAINT "aula_participantes_pkey" PRIMARY KEY ("id");
ALTER TABLE public."aula_registos" ADD CONSTRAINT "aula_registos_pkey" PRIMARY KEY ("id");
ALTER TABLE public."aulas" ADD CONSTRAINT "aulas_pkey" PRIMARY KEY ("id");
ALTER TABLE public."chat_channels" ADD CONSTRAINT "chat_channels_pkey" PRIMARY KEY ("id");
ALTER TABLE public."chat_members" ADD CONSTRAINT "chat_members_pkey" PRIMARY KEY ("id");
ALTER TABLE public."chat_messages" ADD CONSTRAINT "chat_messages_pkey" PRIMARY KEY ("id");
ALTER TABLE public."chat_read_receipts" ADD CONSTRAINT "chat_read_receipts_pkey" PRIMARY KEY ("user_id", "channel_id");
ALTER TABLE public."contactos_estabelecimento" ADD CONSTRAINT "contactos_estabelecimento_pkey" PRIMARY KEY ("id");
ALTER TABLE public."disciplina_atividades" ADD CONSTRAINT "disciplina_atividades_pkey" PRIMARY KEY ("id");
ALTER TABLE public."disciplinas" ADD CONSTRAINT "disciplinas_pkey" PRIMARY KEY ("id");
ALTER TABLE public."equipamento_historico" ADD CONSTRAINT "equipamento_historico_pkey" PRIMARY KEY ("id");
ALTER TABLE public."estabelecimentos" ADD CONSTRAINT "instituicoes_pkey" PRIMARY KEY ("id");
ALTER TABLE public."estudio_reservas" ADD CONSTRAINT "estudio_reservas_pkey" PRIMARY KEY ("id");
ALTER TABLE public."kit_categorias" ADD CONSTRAINT "kit_categorias_pkey" PRIMARY KEY ("id");
ALTER TABLE public."kit_itens" ADD CONSTRAINT "kit_itens_pkey" PRIMARY KEY ("id");
ALTER TABLE public."logs" ADD CONSTRAINT "logs_pkey" PRIMARY KEY ("id");
ALTER TABLE public."mentores" ADD CONSTRAINT "mentores_pkey" PRIMARY KEY ("id");
ALTER TABLE public."musicas" ADD CONSTRAINT "musicas_pkey" PRIMARY KEY ("id");
ALTER TABLE public."notificacoes" ADD CONSTRAINT "notificacoes_pkey" PRIMARY KEY ("id");
ALTER TABLE public."permission_levels" ADD CONSTRAINT "permission_levels_pkey" PRIMARY KEY ("id");
ALTER TABLE public."produtores" ADD CONSTRAINT "produtores_pkey" PRIMARY KEY ("id");
ALTER TABLE public."profiles" ADD CONSTRAINT "profiles_pkey" PRIMARY KEY ("id");
ALTER TABLE public."projeto_estabelecimentos" ADD CONSTRAINT "projeto_estabelecimentos_pkey" PRIMARY KEY ("projeto_id", "estabelecimento_id");
ALTER TABLE public."projetos" ADD CONSTRAINT "projetos_pkey" PRIMARY KEY ("id");
ALTER TABLE public."push_subscriptions" ADD CONSTRAINT "push_subscriptions_pkey" PRIMARY KEY ("id");
ALTER TABLE public."registos" ADD CONSTRAINT "registos_pkey" PRIMARY KEY ("id");
ALTER TABLE public."role_page_permissions" ADD CONSTRAINT "role_page_permissions_pkey" PRIMARY KEY ("id");
ALTER TABLE public."roles" ADD CONSTRAINT "roles_pkey" PRIMARY KEY ("id");
ALTER TABLE public."sub_projetos" ADD CONSTRAINT "sub_projetos_pkey" PRIMARY KEY ("id");
ALTER TABLE public."system_settings" ADD CONSTRAINT "system_settings_pkey" PRIMARY KEY ("key");
ALTER TABLE public."tarefa_atribuicoes" ADD CONSTRAINT "tarefa_atribuicoes_pkey" PRIMARY KEY ("id");
ALTER TABLE public."tarefas" ADD CONSTRAINT "tarefas_pkey" PRIMARY KEY ("id");
ALTER TABLE public."turma_atividades" ADD CONSTRAINT "turma_atividades_pkey" PRIMARY KEY ("uuid");
ALTER TABLE public."turma_disciplinas" ADD CONSTRAINT "turma_disciplinas_pkey1" PRIMARY KEY ("id");
ALTER TABLE public."turma_disciplinas_old" ADD CONSTRAINT "turma_disciplinas_pkey" PRIMARY KEY ("id");
ALTER TABLE public."turmas" ADD CONSTRAINT "turmas_pkey" PRIMARY KEY ("id");
ALTER TABLE public."user_page_permissions" ADD CONSTRAINT "user_page_permissions_pkey" PRIMARY KEY ("id");
ALTER TABLE public."user_project_access" ADD CONSTRAINT "user_project_access_pkey" PRIMARY KEY ("id");
ALTER TABLE public."user_projeto_rates" ADD CONSTRAINT "user_projeto_rates_pkey" PRIMARY KEY ("id");

-- ============================================================
-- UNIQUE CONSTRAINTS
-- ============================================================
ALTER TABLE public."aula_equipamento" ADD CONSTRAINT "aula_equipamento_aula_id_item_id_key" UNIQUE ("aula_id", "item_id");
ALTER TABLE public."aula_participantes" ADD CONSTRAINT "aula_participantes_aula_id_user_id_key" UNIQUE ("aula_id", "user_id");
ALTER TABLE public."aula_registos" ADD CONSTRAINT "aula_registos_aula_id_key" UNIQUE ("aula_id");
ALTER TABLE public."chat_members" ADD CONSTRAINT "chat_members_channel_id_user_id_key" UNIQUE ("channel_id", "user_id");
ALTER TABLE public."disciplinas" ADD CONSTRAINT "disciplinas_nome_key" UNIQUE ("nome");
ALTER TABLE public."kit_categorias" ADD CONSTRAINT "kit_categorias_nome_key" UNIQUE ("nome");
ALTER TABLE public."mentores" ADD CONSTRAINT "mentores_email_key" UNIQUE ("email");
ALTER TABLE public."permission_levels" ADD CONSTRAINT "permission_levels_level_order_key" UNIQUE ("level_order");
ALTER TABLE public."permission_levels" ADD CONSTRAINT "permission_levels_name_key" UNIQUE ("name");
ALTER TABLE public."produtores" ADD CONSTRAINT "produtores_email_key" UNIQUE ("email");
ALTER TABLE public."push_subscriptions" ADD CONSTRAINT "push_subscriptions_user_id_endpoint_key" UNIQUE ("user_id", "endpoint");
ALTER TABLE public."registos" ADD CONSTRAINT "unique_aula_registo" UNIQUE ("aula_id");
ALTER TABLE public."role_page_permissions" ADD CONSTRAINT "role_page_permissions_role_id_page_slug_key" UNIQUE ("role_id", "page_slug");
ALTER TABLE public."roles" ADD CONSTRAINT "roles_name_key" UNIQUE ("name");
ALTER TABLE public."tarefa_atribuicoes" ADD CONSTRAINT "tarefa_atribuicoes_tarefa_id_user_id_key" UNIQUE ("tarefa_id", "user_id");
ALTER TABLE public."turma_disciplinas_old" ADD CONSTRAINT "turma_disciplinas_turma_id_disciplina_id_key" UNIQUE ("turma_id", "disciplina_id");
ALTER TABLE public."user_page_permissions" ADD CONSTRAINT "user_page_permissions_user_id_page_slug_key" UNIQUE ("user_id", "page_slug");
ALTER TABLE public."user_project_access" ADD CONSTRAINT "user_project_access_user_id_projeto_id_key" UNIQUE ("user_id", "projeto_id");
ALTER TABLE public."user_projeto_rates" ADD CONSTRAINT "user_projeto_rates_user_id_projeto_id_key" UNIQUE ("user_id", "projeto_id");

-- ============================================================
-- FOREIGN KEYS
-- ============================================================
ALTER TABLE public."alunos" ADD CONSTRAINT "alunos_turma_id_fkey" FOREIGN KEY ("turma_id") REFERENCES public."turmas" ("id") ON DELETE CASCADE;
ALTER TABLE public."audit_logs" ADD CONSTRAINT "audit_logs_user_id_fkey" FOREIGN KEY ("user_id") REFERENCES public."profiles" ("id") ON DELETE SET NULL;
ALTER TABLE public."aula_equipamento" ADD CONSTRAINT "aula_equipamento_aula_id_fkey" FOREIGN KEY ("aula_id") REFERENCES public."aulas" ("id") ON DELETE CASCADE;
ALTER TABLE public."aula_equipamento" ADD CONSTRAINT "aula_equipamento_item_id_fkey" FOREIGN KEY ("item_id") REFERENCES public."kit_itens" ("id") ON DELETE CASCADE;
ALTER TABLE public."aula_evidencias" ADD CONSTRAINT "aula_evidencias_aula_id_fkey" FOREIGN KEY ("aula_id") REFERENCES public."aulas" ("id") ON DELETE CASCADE;
ALTER TABLE public."aula_evidencias" ADD CONSTRAINT "aula_evidencias_criado_por_fkey" FOREIGN KEY ("criado_por") REFERENCES public."profiles" ("id") ON DELETE SET NULL;
ALTER TABLE public."aula_participantes" ADD CONSTRAINT "aula_participantes_aula_id_fkey" FOREIGN KEY ("aula_id") REFERENCES public."aulas" ("id") ON DELETE CASCADE;
ALTER TABLE public."aula_registos" ADD CONSTRAINT "aula_registos_aula_id_fkey" FOREIGN KEY ("aula_id") REFERENCES public."aulas" ("id") ON DELETE CASCADE;
ALTER TABLE public."aulas" ADD CONSTRAINT "aulas_atividade_uuid_fkey" FOREIGN KEY ("atividade_uuid") REFERENCES public."turma_atividades" ("uuid") ON DELETE SET NULL;
ALTER TABLE public."aulas" ADD CONSTRAINT "aulas_mentor_id_fkey" FOREIGN KEY ("mentor_id") REFERENCES public."mentores" ("id");
ALTER TABLE public."aulas" ADD CONSTRAINT "aulas_projeto_id_fkey" FOREIGN KEY ("projeto_id") REFERENCES public."projetos" ("id");
ALTER TABLE public."aulas" ADD CONSTRAINT "aulas_tarefa_id_fkey" FOREIGN KEY ("tarefa_id") REFERENCES public."tarefas" ("id") ON DELETE SET NULL;
ALTER TABLE public."aulas" ADD CONSTRAINT "aulas_turma_id_fkey" FOREIGN KEY ("turma_id") REFERENCES public."turmas" ("id");
ALTER TABLE public."chat_members" ADD CONSTRAINT "chat_members_channel_id_fkey" FOREIGN KEY ("channel_id") REFERENCES public."chat_channels" ("id") ON DELETE CASCADE;
ALTER TABLE public."chat_members" ADD CONSTRAINT "chat_members_user_id_fkey" FOREIGN KEY ("user_id") REFERENCES public."profiles" ("id") ON DELETE CASCADE;
ALTER TABLE public."chat_messages" ADD CONSTRAINT "chat_messages_channel_id_fkey" FOREIGN KEY ("channel_id") REFERENCES public."chat_channels" ("id") ON DELETE CASCADE;
ALTER TABLE public."chat_messages" ADD CONSTRAINT "chat_messages_sender_id_fkey" FOREIGN KEY ("sender_id") REFERENCES public."profiles" ("id") ON DELETE CASCADE;
ALTER TABLE public."chat_read_receipts" ADD CONSTRAINT "chat_read_receipts_channel_id_fkey" FOREIGN KEY ("channel_id") REFERENCES public."chat_channels" ("id") ON DELETE CASCADE;
ALTER TABLE public."chat_read_receipts" ADD CONSTRAINT "chat_read_receipts_user_id_fkey" FOREIGN KEY ("user_id") REFERENCES public."profiles" ("id") ON DELETE CASCADE;
ALTER TABLE public."contactos_estabelecimento" ADD CONSTRAINT "contactos_estabelecimento_estabelecimento_id_fkey" FOREIGN KEY ("estabelecimento_id") REFERENCES public."estabelecimentos" ("id") ON DELETE CASCADE;
ALTER TABLE public."disciplina_atividades" ADD CONSTRAINT "disciplina_atividades_disciplina_id_fkey" FOREIGN KEY ("disciplina_id") REFERENCES public."disciplinas" ("id") ON DELETE CASCADE;
ALTER TABLE public."equipamento_historico" ADD CONSTRAINT "equipamento_historico_aula_id_fkey" FOREIGN KEY ("aula_id") REFERENCES public."aulas" ("id") ON DELETE SET NULL;
ALTER TABLE public."equipamento_historico" ADD CONSTRAINT "equipamento_historico_item_id_fkey" FOREIGN KEY ("item_id") REFERENCES public."kit_itens" ("id") ON DELETE CASCADE;
ALTER TABLE public."equipamento_historico" ADD CONSTRAINT "equipamento_historico_user_id_fkey" FOREIGN KEY ("user_id") REFERENCES public."profiles" ("id") ON DELETE CASCADE;
ALTER TABLE public."estudio_reservas" ADD CONSTRAINT "estudio_reservas_criado_por_id_fkey" FOREIGN KEY ("criado_por_id") REFERENCES public."profiles" ("id");
ALTER TABLE public."estudio_reservas" ADD CONSTRAINT "estudio_reservas_responsavel_id_fkey" FOREIGN KEY ("responsavel_id") REFERENCES public."profiles" ("id");
ALTER TABLE public."kit_itens" ADD CONSTRAINT "kit_itens_categoria_id_fkey" FOREIGN KEY ("categoria_id") REFERENCES public."kit_categorias" ("id") ON DELETE CASCADE;
ALTER TABLE public."kit_itens" ADD CONSTRAINT "kit_itens_localizacao_id_fkey" FOREIGN KEY ("localizacao_id") REFERENCES public."estabelecimentos" ("id") ON DELETE SET NULL;
ALTER TABLE public."kit_itens" ADD CONSTRAINT "kit_itens_ultimo_responsavel_id_fkey" FOREIGN KEY ("ultimo_responsavel_id") REFERENCES public."profiles" ("id") ON DELETE SET NULL;
ALTER TABLE public."musicas" ADD CONSTRAINT "musicas_criador_id_fkey" FOREIGN KEY ("criador_id") REFERENCES public."profiles" ("id") ON DELETE SET NULL;
ALTER TABLE public."musicas" ADD CONSTRAINT "musicas_finalizado_por_id_fkey" FOREIGN KEY ("finalizado_por_id") REFERENCES public."profiles" ("id");
ALTER TABLE public."musicas" ADD CONSTRAINT "musicas_misturado_por_id_fkey" FOREIGN KEY ("misturado_por_id") REFERENCES public."profiles" ("id");
ALTER TABLE public."musicas" ADD CONSTRAINT "musicas_projeto_id_fkey" FOREIGN KEY ("projeto_id") REFERENCES public."projetos" ("id") ON DELETE SET NULL;
ALTER TABLE public."musicas" ADD CONSTRAINT "musicas_responsavel_id_fkey" FOREIGN KEY ("responsavel_id") REFERENCES public."profiles" ("id") ON DELETE SET NULL;
ALTER TABLE public."musicas" ADD CONSTRAINT "musicas_revisto_por_id_fkey" FOREIGN KEY ("revisto_por_id") REFERENCES public."profiles" ("id");
ALTER TABLE public."musicas" ADD CONSTRAINT "musicas_turma_disciplina_id_fkey" FOREIGN KEY ("disciplina_id") REFERENCES public."turma_disciplinas" ("id") ON DELETE SET NULL;
ALTER TABLE public."musicas" ADD CONSTRAINT "musicas_turma_id_fkey" FOREIGN KEY ("turma_id") REFERENCES public."turmas" ("id") ON DELETE SET NULL;
ALTER TABLE public."notificacoes" ADD CONSTRAINT "notificacoes_user_id_fkey" FOREIGN KEY ("user_id") REFERENCES public."profiles" ("id") ON DELETE CASCADE;
ALTER TABLE public."profiles" ADD CONSTRAINT "profiles_permission_level_id_fkey" FOREIGN KEY ("permission_level_id") REFERENCES public."permission_levels" ("id") ON DELETE SET NULL;
ALTER TABLE public."projeto_estabelecimentos" ADD CONSTRAINT "projeto_estabelecimentos_estabelecimento_id_fkey" FOREIGN KEY ("estabelecimento_id") REFERENCES public."estabelecimentos" ("id") ON DELETE CASCADE;
ALTER TABLE public."projeto_estabelecimentos" ADD CONSTRAINT "projeto_estabelecimentos_projeto_id_fkey" FOREIGN KEY ("projeto_id") REFERENCES public."projetos" ("id") ON DELETE CASCADE;
ALTER TABLE public."projeto_estabelecimentos" ADD CONSTRAINT "projeto_estabelecimentos_sub_projeto_id_fkey" FOREIGN KEY ("sub_projeto_id") REFERENCES public."sub_projetos" ("id") ON DELETE SET NULL;
ALTER TABLE public."registos" ADD CONSTRAINT "registos_aula_id_fkey" FOREIGN KEY ("aula_id") REFERENCES public."aulas" ("id") ON DELETE CASCADE;
ALTER TABLE public."role_page_permissions" ADD CONSTRAINT "role_page_permissions_role_id_fkey" FOREIGN KEY ("role_id") REFERENCES public."roles" ("id") ON DELETE CASCADE;
ALTER TABLE public."roles" ADD CONSTRAINT "roles_default_permission_level_id_fkey" FOREIGN KEY ("default_permission_level_id") REFERENCES public."permission_levels" ("id") ON DELETE SET NULL;
ALTER TABLE public."sub_projetos" ADD CONSTRAINT "sub_projetos_projeto_id_fkey" FOREIGN KEY ("projeto_id") REFERENCES public."projetos" ("id") ON DELETE CASCADE;
ALTER TABLE public."system_settings" ADD CONSTRAINT "system_settings_updated_by_fkey" FOREIGN KEY ("updated_by") REFERENCES public."profiles" ("id") ON DELETE SET NULL;
ALTER TABLE public."tarefa_atribuicoes" ADD CONSTRAINT "tarefa_atribuicoes_tarefa_id_fkey" FOREIGN KEY ("tarefa_id") REFERENCES public."tarefas" ("id") ON DELETE CASCADE;
ALTER TABLE public."turma_atividades" ADD CONSTRAINT "turma_atividades_turma_disciplina_id_fkey" FOREIGN KEY ("turma_disciplina_id") REFERENCES public."turma_disciplinas" ("id") ON DELETE CASCADE;
ALTER TABLE public."turma_disciplinas" ADD CONSTRAINT "turma_disciplinas_disciplina_id_fkey1" FOREIGN KEY ("disciplina_id") REFERENCES public."disciplinas" ("id");
ALTER TABLE public."turma_disciplinas" ADD CONSTRAINT "turma_disciplinas_turma_id_fkey1" FOREIGN KEY ("turma_id") REFERENCES public."turmas" ("id") ON DELETE CASCADE;
ALTER TABLE public."turma_disciplinas_old" ADD CONSTRAINT "turma_disciplinas_disciplina_id_fkey" FOREIGN KEY ("disciplina_id") REFERENCES public."disciplinas" ("id") ON DELETE CASCADE;
ALTER TABLE public."turma_disciplinas_old" ADD CONSTRAINT "turma_disciplinas_turma_id_fkey" FOREIGN KEY ("turma_id") REFERENCES public."turmas" ("id") ON DELETE CASCADE;
ALTER TABLE public."turmas" ADD CONSTRAINT "turmas_instituicao_id_fkey" FOREIGN KEY ("estabelecimento_id") REFERENCES public."estabelecimentos" ("id");
ALTER TABLE public."user_page_permissions" ADD CONSTRAINT "user_page_permissions_user_id_fkey" FOREIGN KEY ("user_id") REFERENCES public."profiles" ("id") ON DELETE CASCADE;
ALTER TABLE public."user_project_access" ADD CONSTRAINT "user_project_access_projeto_id_fkey" FOREIGN KEY ("projeto_id") REFERENCES public."projetos" ("id") ON DELETE CASCADE;
ALTER TABLE public."user_project_access" ADD CONSTRAINT "user_project_access_user_id_fkey" FOREIGN KEY ("user_id") REFERENCES public."profiles" ("id") ON DELETE CASCADE;
ALTER TABLE public."user_projeto_rates" ADD CONSTRAINT "user_projeto_rates_projeto_id_fkey" FOREIGN KEY ("projeto_id") REFERENCES public."projetos" ("id") ON DELETE CASCADE;

-- ============================================================
-- INDEXES
-- ============================================================
CREATE INDEX idx_alunos_turma_id ON public.alunos USING btree (turma_id);
CREATE INDEX audit_logs_created_at_idx ON public.audit_logs USING btree (created_at DESC);
CREATE INDEX audit_logs_user_id_idx ON public.audit_logs USING btree (user_id);
CREATE INDEX idx_aula_equipamento_aula ON public.aula_equipamento USING btree (aula_id);
CREATE INDEX idx_aula_equipamento_item ON public.aula_equipamento USING btree (item_id);
CREATE INDEX idx_ae_aula_id ON public.aula_evidencias USING btree (aula_id);
CREATE INDEX idx_aula_participantes_user_id ON public.aula_participantes USING btree (user_id);
CREATE INDEX idx_aula_registos_aula_id ON public.aula_registos USING btree (aula_id);
CREATE INDEX idx_aulas_atividade_uuid ON public.aulas USING btree (atividade_uuid);
CREATE INDEX idx_aulas_data_hora ON public.aulas USING btree (data_hora);
CREATE INDEX idx_aulas_estado ON public.aulas USING btree (estado);
CREATE INDEX idx_aulas_mentor_id ON public.aulas USING btree (mentor_id);
CREATE INDEX idx_aulas_projeto_id ON public.aulas USING btree (projeto_id);
CREATE INDEX idx_aulas_turma_id ON public.aulas USING btree (turma_id);
CREATE INDEX idx_chat_messages_channel_created ON public.chat_messages USING btree (channel_id, created_at DESC);
CREATE INDEX idx_contactos_estab ON public.contactos_estabelecimento USING btree (estabelecimento_id);
CREATE INDEX idx_disc_ativ_disciplina_id ON public.disciplina_atividades USING btree (disciplina_id);
CREATE INDEX idx_equip_hist_data ON public.equipamento_historico USING btree (data_utilizacao);
CREATE INDEX idx_equip_hist_item ON public.equipamento_historico USING btree (item_id);
CREATE INDEX idx_equip_hist_user ON public.equipamento_historico USING btree (user_id);
CREATE UNIQUE INDEX idx_kit_itens_identificador ON public.kit_itens USING btree (identificador);
CREATE UNIQUE INDEX idx_kit_itens_uuid ON public.kit_itens USING btree (uuid);
CREATE INDEX idx_logs_criado_em ON public.logs USING btree (criado_em);
CREATE INDEX idx_logs_entidade ON public.logs USING btree (entidade, entidade_id);
CREATE INDEX idx_logs_tipo_acao ON public.logs USING btree (tipo_acao);
CREATE INDEX idx_mentores_user_id ON public.mentores USING btree (user_id);
CREATE INDEX idx_musicas_disciplina_id ON public.musicas USING btree (disciplina_id);
CREATE INDEX idx_musicas_fase_deadline ON public.musicas USING btree (fase_deadline) WHERE (fase_deadline IS NOT NULL);
CREATE INDEX idx_musicas_projeto_id ON public.musicas USING btree (projeto_id);
CREATE INDEX idx_notificacoes_lida ON public.notificacoes USING btree (lida);
CREATE INDEX idx_notificacoes_user_id ON public.notificacoes USING btree (user_id);
CREATE INDEX idx_pe_sub_projeto ON public.projeto_estabelecimentos USING btree (sub_projeto_id);
CREATE INDEX idx_push_subscriptions_user_id ON public.push_subscriptions USING btree (user_id);
CREATE INDEX idx_rpp_role_id ON public.role_page_permissions USING btree (role_id);
CREATE INDEX idx_sub_projetos_projeto ON public.sub_projetos USING btree (projeto_id);
CREATE INDEX idx_tarefa_atrib_tarefa ON public.tarefa_atribuicoes USING btree (tarefa_id);
CREATE INDEX idx_tarefa_atrib_user ON public.tarefa_atribuicoes USING btree (user_id);
CREATE INDEX idx_turma_atividades_disc ON public.turma_atividades USING btree (turma_disciplina_id);
CREATE INDEX idx_turma_atividades_is_autonomous ON public.turma_atividades USING btree (is_autonomous);
CREATE INDEX idx_turma_disciplinas_turma ON public.turma_disciplinas USING btree (turma_id);
CREATE INDEX idx_turma_disciplinas_old_disc ON public.turma_disciplinas_old USING btree (disciplina_id);
CREATE INDEX idx_turma_disciplinas_old_turma ON public.turma_disciplinas_old USING btree (turma_id);
CREATE INDEX idx_turmas_instituicao_id ON public.turmas USING btree (estabelecimento_id);
CREATE INDEX idx_upp_user_id ON public.user_page_permissions USING btree (user_id);
CREATE INDEX idx_upa_user_id ON public.user_project_access USING btree (user_id);
CREATE INDEX idx_upr_projeto ON public.user_projeto_rates USING btree (projeto_id);
CREATE INDEX idx_upr_user ON public.user_projeto_rates USING btree (user_id);

-- ============================================================
-- FUNCTIONS
-- ============================================================
-- Function: get_my_channel_ids
CREATE OR REPLACE FUNCTION public.get_my_channel_ids()
 RETURNS SETOF uuid
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
  SELECT channel_id FROM chat_members WHERE user_id = auth.uid();
$function$;

-- Function: handle_new_user
CREATE OR REPLACE FUNCTION public.handle_new_user()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
AS $function$
BEGIN
  INSERT INTO public.profiles (id, email, full_name, role, avatar_url)
  VALUES (
    new.id,
    new.email,
    new.raw_user_meta_data->>'full_name',
    new.raw_user_meta_data->>'role',
    new.raw_user_meta_data->>'avatar_url'
  );
  RETURN new;
END;
$function$;

-- Function: handle_new_user_chat_channels
CREATE OR REPLACE FUNCTION public.handle_new_user_chat_channels()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
AS $function$
BEGIN
  -- Inserir o novo utilizador (NEW.id) em todos os canais do tipo 'channel'
  INSERT INTO public.chat_members (channel_id, user_id)
  SELECT id, NEW.id
  FROM public.chat_channels
  WHERE type = 'channel'
  ON CONFLICT (channel_id, user_id) DO NOTHING;
  
  RETURN NEW;
END;
$function$;

-- Function: sync_avatar_from_storage
CREATE OR REPLACE FUNCTION public.sync_avatar_from_storage()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
AS $function$
DECLARE
  user_id UUID;
  public_url TEXT;
BEGIN
  -- Verificar se o ficheiro foi para o bucket 'avatars'
  IF NEW.bucket_id = 'avatars' THEN
    -- Extrair o ID do utilizador (a primeira parte do caminho antes da "/")
    user_id := (string_to_array(NEW.name, '/'))[1]::UUID;
    
    -- Construir o URL público dinâmico
    public_url := 'https://dhzvbbxvvrxwxtcpbfqp.supabase.co/storage/v1/object/public/avatars/' || NEW.name;

    -- Atualizar a tabela profiles se o utilizador existir
    UPDATE public.profiles
    SET avatar_url = public_url,
        updated_at = NOW()
    WHERE id = user_id;
  END IF;
  
  RETURN NEW;
END;
$function$;

-- Function: sync_mentores_and_produtores
CREATE OR REPLACE FUNCTION public.sync_mentores_and_produtores()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
            BEGIN
                -- MENTORES: mentor, mentor_produtor, coordenador
                IF NEW.role IN ('mentor', 'mentor_produtor', 'coordenador') THEN
                    UPDATE public.mentores 
                    SET nome = COALESCE(NEW.full_name, split_part(NEW.email, '@', 1)), 
                        perfil = NEW.role,
                        user_id = NEW.id,
                        atualizado_em = NOW(),
                        ativo = true
                    WHERE email = NEW.email;

                    IF NOT FOUND THEN
                        INSERT INTO public.mentores (nome, email, perfil, user_id, ativo, criado_em, atualizado_em)
                        VALUES (
                            COALESCE(NEW.full_name, split_part(NEW.email, '@', 1)), 
                            NEW.email, 
                            NEW.role, 
                            NEW.id, 
                            true, 
                            NOW(), 
                            NOW()
                        );
                    END IF;
                END IF;

                -- PRODUTORES: produtor, mentor_produtor, coordenador
                IF NEW.role IN ('produtor', 'mentor_produtor', 'coordenador') THEN
                    UPDATE public.produtores 
                    SET nome = COALESCE(NEW.full_name, split_part(NEW.email, '@', 1)), 
                        perfil = NEW.role,
                        user_id = NEW.id,
                        atualizado_em = NOW(),
                        ativo = true
                    WHERE email = NEW.email;

                    IF NOT FOUND THEN
                        INSERT INTO public.produtores (nome, email, perfil, user_id, ativo, criado_em, atualizado_em)
                        VALUES (
                            COALESCE(NEW.full_name, split_part(NEW.email, '@', 1)), 
                            NEW.email, 
                            NEW.role, 
                            NEW.id, 
                            true, 
                            NOW(), 
                            NOW()
                        );
                    END IF;
                END IF;
                
                RETURN NEW;
            END;
            $function$;

-- ============================================================
-- TRIGGERS
-- ============================================================
CREATE TRIGGER on_profile_created_chat_channels AFTER INSERT ON public.profiles FOR EACH ROW EXECUTE FUNCTION handle_new_user_chat_channels();

CREATE TRIGGER trigger_sync_roles AFTER INSERT OR UPDATE ON public.profiles FOR EACH ROW EXECUTE FUNCTION sync_mentores_and_produtores();

-- ============================================================
-- END OF SCHEMA
-- ============================================================