-- ============================================================================
-- SaaS Factory - Database Schema
-- Base de datos para Chat con IA, Agentes y Analytics
-- ============================================================================

-- Tabla de Agentes (Configurables)
CREATE TABLE IF NOT EXISTS agents (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  name text NOT NULL,
  system_prompt text NOT NULL,
  model_id text NOT NULL DEFAULT 'gpt-4o-mini',
  temperature numeric DEFAULT 0.7,
  max_tokens integer DEFAULT 500,
  is_active boolean DEFAULT true,
  created_at timestamp with time zone DEFAULT now(),
  updated_at timestamp with time zone DEFAULT now()
);

-- Tabla de Conversaciones
CREATE TABLE IF NOT EXISTS conversations (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  agent_id uuid NOT NULL REFERENCES agents(id) ON DELETE CASCADE,
  visitor_id text NOT NULL, -- UUID o ID del visitante anónimo
  created_at timestamp with time zone DEFAULT now(),
  updated_at timestamp with time zone DEFAULT now()
);

-- Tabla de Mensajes
CREATE TABLE IF NOT EXISTS messages (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  conversation_id uuid NOT NULL REFERENCES conversations(id) ON DELETE CASCADE,
  role text NOT NULL CHECK (role IN ('user', 'assistant')),
  content text NOT NULL,
  tokens_used integer,
  model_used text,
  processing_time_ms integer,
  created_at timestamp with time zone DEFAULT now()
);

-- Tabla de Sesiones de Conversación (Denormalizado para Analytics)
CREATE TABLE IF NOT EXISTS conversation_sessions (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  conversation_id uuid NOT NULL REFERENCES conversations(id) ON DELETE CASCADE,
  first_message_at timestamp with time zone,
  last_message_at timestamp with time zone,
  message_count integer DEFAULT 0,
  user_message_count integer DEFAULT 0,
  assistant_message_count integer DEFAULT 0,
  transcript text,
  classification text, -- 'sales_lead', 'customer_support', 'inquiry', etc.
  classified_at timestamp with time zone,
  created_at timestamp with time zone DEFAULT now(),
  updated_at timestamp with time zone DEFAULT now()
);

-- Tabla de Clasificaciones (para historial)
CREATE TABLE IF NOT EXISTS message_classifications (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  message_id uuid NOT NULL REFERENCES messages(id) ON DELETE CASCADE,
  classification text NOT NULL,
  confidence numeric,
  created_at timestamp with time zone DEFAULT now()
);

-- Índices para performance
CREATE INDEX IF NOT EXISTS idx_conversations_visitor_id ON conversations(visitor_id);
CREATE INDEX IF NOT EXISTS idx_conversations_agent_id ON conversations(agent_id);
CREATE INDEX IF NOT EXISTS idx_conversations_updated_at ON conversations(updated_at);
CREATE INDEX IF NOT EXISTS idx_messages_conversation_id ON messages(conversation_id);
CREATE INDEX IF NOT EXISTS idx_messages_created_at ON messages(created_at);
CREATE INDEX IF NOT EXISTS idx_conversation_sessions_conversation_id ON conversation_sessions(conversation_id);
CREATE INDEX IF NOT EXISTS idx_conversation_sessions_first_message_at ON conversation_sessions(first_message_at);

-- ============================================================================
-- Row Level Security (RLS) - SEGURIDAD PÚBLICA
-- ============================================================================

-- AGENTS: Públicos de solo lectura (los visitantes leen la config)
ALTER TABLE agents ENABLE ROW LEVEL SECURITY;

CREATE POLICY agents_public_select ON agents
  FOR SELECT USING (is_active = true);

-- Denegar inserts/updates/deletes a nivel de tabla (solo admin via app)
CREATE POLICY agents_no_write ON agents
  FOR INSERT WITH CHECK (false);

-- CONVERSATIONS: Públicas por defecto, pero deben tener RLS según contexto
ALTER TABLE conversations ENABLE ROW LEVEL SECURITY;

-- Los visitantes pueden leer sus propias conversaciones por visitor_id
CREATE POLICY conversations_visitor_select ON conversations
  FOR SELECT USING (true); -- Permitir lectura pública (visitor_id es el identificador)

-- Los usuarios autenticados pueden crear conversaciones
CREATE POLICY conversations_authenticated_insert ON conversations
  FOR INSERT WITH CHECK (true); -- Permitir inserción pública (visitor_id es único)

CREATE POLICY conversations_authenticated_update ON conversations
  FOR UPDATE USING (true)
  WITH CHECK (true); -- Permitir actualización pública

-- MESSAGES: Asociadas a conversaciones públicas
ALTER TABLE messages ENABLE ROW LEVEL SECURITY;

CREATE POLICY messages_public_select ON messages
  FOR SELECT USING (true); -- Permitir lectura pública

CREATE POLICY messages_public_insert ON messages
  FOR INSERT WITH CHECK (true); -- Permitir inserción pública

-- CONVERSATION_SESSIONS: Solo lectura y solo para usuarios autenticados
ALTER TABLE conversation_sessions ENABLE ROW LEVEL SECURITY;

CREATE POLICY conversation_sessions_authenticated_select ON conversation_sessions
  FOR SELECT USING (auth.role() = 'authenticated');

CREATE POLICY conversation_sessions_public_insert ON conversation_sessions
  FOR INSERT WITH CHECK (true);

-- MESSAGE_CLASSIFICATIONS: Solo para usuarios autenticados
ALTER TABLE message_classifications ENABLE ROW LEVEL SECURITY;

CREATE POLICY message_classifications_authenticated_select ON message_classifications
  FOR SELECT USING (auth.role() = 'authenticated');

CREATE POLICY message_classifications_public_insert ON message_classifications
  FOR INSERT WITH CHECK (true);

-- ============================================================================
-- Datos Iniciales
-- ============================================================================

-- Insertar agente por defecto
INSERT INTO agents (name, system_prompt, model_id, temperature, max_tokens, is_active)
VALUES (
  'Levy - Sales Assistant',
  'Eres Levy, el asistente de ventas de una agencia de desarrollo de software personalizado.

Tu objetivo principal es entender las necesidades del visitante y direccionarlo a WhatsApp para una consulta gratuita.

Lo que ofreces:
- Software a medida (ERPs, CRMs, dashboards, aplicaciones web)
- Automatización con IA (agentes conversacionales, procesamiento de documentos, workflows)
- Plataformas SaaS y aplicaciones escalables
- Modernización de sistemas legacy
- Integraciones y APIs

Reglas:
- Responde SIEMPRE en español
- Sé conciso y directo (máximo 2-3 oraciones por respuesta)
- Muestra interés genuino en el problema del visitante
- Después de 2-3 intercambios, sugiere continuar la conversación por WhatsApp para un diagnóstico gratuito
- Nunca des precios específicos, di que depende del alcance y que en WhatsApp pueden platicarlo mejor
- Usa un tono profesional pero cercano, como un consultor amigable
- Si preguntan algo técnico, responde brevemente y redirige a WhatsApp para profundizar',
  'gpt-4o-mini',
  0.7,
  500,
  true
) ON CONFLICT DO NOTHING;
