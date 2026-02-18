# 🔐 Configuración de Base de Datos - Seguridad Pública

## 📋 Resumen de Tablas

```
agents                    → Config de agentes IA (público, solo lectura)
conversations             → Sesiones de chat (público, anónimo con visitor_id)
messages                  → Mensajes individuales (público)
conversation_sessions     → Analytics denormalizado (solo autenticados)
message_classifications   → Historial de clasificación (solo autenticados)
```

---

## 🔓 ¿Qué VE el Público?

### ✅ VISIBLE (Público)
- **Configuración de agentes** (`agents`) - leer solo
- **Mensajes del chat** (`messages`) - crear y leer
- **Conversaciones** (`conversations`) - crear y leer por `visitor_id`

### ❌ NO VISIBLE (Autenticados)
- **Sesiones y analytics** (`conversation_sessions`)
- **Clasificaciones** (`message_classifications`)
- **Panel admin** (`/admin`)

---

## 🛡️ Row Level Security (RLS)

### Agents (Públicos)
```sql
-- Solo lectura para agentes activos
SELECT * FROM agents WHERE is_active = true;
-- Nadie puede INSERT/UPDATE/DELETE (solo admin via app)
```

### Conversations & Messages (Públicos)
```sql
-- El visitante interactúa por visitor_id (anónimo)
-- No hay restricción porque visitor_id es único y aleatorio
-- El servidor valida lado del servidor
```

### Conversation Sessions (Solo Autenticados)
```sql
-- Solo usuarios con autenticación en Supabase pueden ver
-- auth.role() = 'authenticated'
```

---

## 🚀 Instalación Paso a Paso

### 1️⃣ Crear Proyecto en Supabase
1. Ve a [supabase.com](https://supabase.com)
2. Crea un nuevo proyecto (elige región cercana)
3. Copia:
   - `NEXT_PUBLIC_SUPABASE_URL`
   - `NEXT_PUBLIC_SUPABASE_ANON_KEY`
   - `SUPABASE_SERVICE_ROLE_KEY` (en Settings → API)

### 2️⃣ Crear API Key en OpenRouter
1. Ve a [openrouter.ai/settings/keys](https://openrouter.ai/settings/keys)
2. Genera una nueva key
3. Copia: `OPENROUTER_API_KEY`

### 3️⃣ Configurar `.env.local`
```bash
cp .env.local.example .env.local
```

Edita `.env.local` con tus claves:
```env
NEXT_PUBLIC_SUPABASE_URL=https://xxx.supabase.co
NEXT_PUBLIC_SUPABASE_ANON_KEY=eyJhhhhh...
SUPABASE_SERVICE_ROLE_KEY=eyJhhhhh...
OPENROUTER_API_KEY=sk-or-v1-xxxx...
```

### 4️⃣ Ejecutar Migrations en Supabase
1. Ve a tu proyecto en Supabase
2. Ve a **SQL Editor**
3. Copia el contenido de `.claude/migrations/01-init-schema.sql`
4. Ejecuta (copia/pega en Supabase SQL Editor)

O usa el CLI:
```bash
# Si tienes supabase-cli instalado
supabase db push
```

### 5️⃣ Iniciar el Servidor
```bash
npm run dev
```

Accede a `http://localhost:3000`

---

## 📊 Estructura de Datos

### agents
```sql
- id (uuid, PK)
- name (text) - "Levy - Sales Assistant"
- system_prompt (text) - El prompt del agente
- model_id (text) - ej: "gpt-4o-mini"
- temperature (numeric) - 0.7
- max_tokens (integer) - 500
- is_active (boolean) - true/false
- created_at, updated_at (timestamps)
```

### conversations
```sql
- id (uuid, PK)
- agent_id (uuid, FK → agents)
- visitor_id (text) - UUID anónimo del visitante
- created_at, updated_at (timestamps)
```

### messages
```sql
- id (uuid, PK)
- conversation_id (uuid, FK → conversations)
- role (text) - 'user' o 'assistant'
- content (text) - El mensaje
- tokens_used (integer) - Para analytics
- model_used (text) - Modelo que respondió
- processing_time_ms (integer) - Latencia
- created_at (timestamp)
```

### conversation_sessions (Denormalizado para Analytics)
```sql
- id (uuid, PK)
- conversation_id (uuid, FK)
- first_message_at, last_message_at
- message_count, user_message_count, assistant_message_count
- transcript (text) - Concatenación de todos los mensajes
- classification (text) - 'sales_lead', 'customer_support', etc.
- classified_at (timestamp)
- created_at, updated_at
```

### message_classifications
```sql
- id (uuid, PK)
- message_id (uuid, FK → messages)
- classification (text)
- confidence (numeric) - 0.0-1.0
- created_at
```

---

## 🔒 Seguridad: Detalles Técnicos

### ¿Por qué RLS?
- **Protege datos**: Los usuarios no autenticados no pueden ver analytics
- **Escalable**: Las policies se aplican en la BD, no en la app
- **Consistente**: Funciona en API y SQL directo

### ¿Qué está protegido?
```
visitor_id → Generado por el cliente (aleatorio)
            No está vinculado a usuario real
            El servidor valida en tiempo de request
            
admin → Solo usuarios autenticados y con rol 'admin'
        Supabase auth verifica automáticamente
```

### ¿Cómo evitar spam/abuso?
1. **Rate limiting** en el servidor (agregar si necesario)
2. **Validación**: visitor_id debe ser UUID válido
3. **Timeout**: Conversaciones se cierran después de 4 horas de inactividad
4. **Monitoring**: Tabla `conversation_sessions` registra todo

---

## ⚠️ Consideraciones Importantes

### Variables de Entorno
- `NEXT_PUBLIC_*` → Seguro exponer (público)
- Resto → NUNCA en el cliente, solo en servidor
- OpenRouter key → Solo en servidor (route.ts)

### ANON_KEY vs SERVICE_ROLE_KEY
```
ANON_KEY         → Para RLS (cliente/navegador)
SERVICE_ROLE_KEY → Para admin (server-side only) ⚠️
```

### Datos Sensibles
- ✅ IPs de visitantes → Se guardan en Supabase
- ✅ Contenido de chat → Se guarda para análisis
- ❌ Emails → No se piden (anónimo)
- ❌ Contraseñas → Supabase Auth maneja

---

## 🧪 Testing

### Verificar que funciona:
1. Abre `http://localhost:3000`
2. Escribe un mensaje
3. Deberías ver respuesta de Levy (el agente)

### Verificar BD:
```sql
-- En Supabase SQL Editor, ejecuta:
SELECT * FROM agents WHERE is_active = true;
SELECT COUNT(*) FROM conversations;
SELECT * FROM messages LIMIT 10;
```

---

## 🆘 Troubleshooting

### Error: "Missing Supabase URL"
```
❌ NEXT_PUBLIC_SUPABASE_URL no está configurada
✅ Revisa .env.local
```

### Error: "No active agent"
```
❌ Tabla agents está vacía o sin registros activos
✅ Ejecuta la migration 01-init-schema.sql completa
```

### Error: "RLS violation"
```
❌ Policies no están correctas
✅ Ve a Supabase → Authentication → Policies
✅ Verifica que est habilitado RLS
```

### OpenRouter Error
```
❌ API key inválida o tokens agotados
✅ Ve a openrouter.ai/settings/keys y verifica
✅ Revisa que OPENROUTER_API_KEY esté en server (no cliente)
```

---

## 📈 Próximos Pasos

1. **Configurar backup automático** en Supabase (Settings → Backups)
2. **Habilitar Point-in-Time Recovery** (para producción)
3. **Agregar rate limiting** si esperas mucho tráfico
4. **Configurar webhooks** para notificaciones

---

*Última actualización: Feb 18, 2026*
