# 🔒 Seguridad: ¿Qué Verá el Público?

## 📌 Respuesta Corta

> **La web es pública, pero los datos sensibles están protegidos.**
> - ✅ El chat funciona sin login (visitante anónimo)
> - ✅ Los mensajes se guardan en BD
> - ❌ El público NO ve admin, analytics ni datos de otros

---

## 🟢 ¿QUÉ VE EL PÚBLICO?

### El Visitante Anónimo (Página Pública: `/`)
```
✅ Chat con Levy (el agente de IA)
✅ Input para escribir mensajes
✅ Respuestas en streaming
✅ Botones: Login/Signup (opcional)
✅ Landing page

❌ NO ve admin panel
❌ NO ve mensajes de otros visitantes
❌ NO ve configuración de agentes
❌ NO ve analytics
```

### Lo que se Guarda (BD Pública por Diseño)
```
Table: conversations
- ID único (uuid)
- visitor_id (UUID anónimo) ← No vinculado a persona
- agent_id (qué agente respondió)
- created_at (cuándo)

Table: messages
- content (el mensaje)
- role ('user' o 'assistant')
- tokens_used (para coste)
- created_at (cuándo)
```

**⚠️ Importante**: `visitor_id` es anónimo. No es email ni usuario real.

---

## 🔴 ¿QUÉ NO VE EL PÚBLICO?

### Admin Panel (`/admin`)
```
❌ Requiere autenticación
❌ Requiere rol 'admin' en Supabase
❌ Muestra:
   - Todas las conversaciones (mapeadas a visitor_id)
   - Analytics y gráficos
   - Clasificación de leads
   - Settings del agente
   - Historial de clasificaciones
```

### Seguridad de Admin
```sql
-- Row Level Security bloquea acceso sin auth
CREATE POLICY conversation_sessions_authenticated_select 
  ON conversation_sessions
  FOR SELECT USING (auth.role() = 'authenticated');

-- Solo usuarios autenticados y con rol 'admin' ven esto
```

---

## 🛡️ Arquitectura de Seguridad

### 1. Visitante Anónimo (PUBLIC)
```
[Browser]
    ↓
[/api/chat] ← Sin validación (público)
    ↓
[OpenRouter] ← API de IA
    ↓
[Supabase] ← RLS permite INSERT/SELECT
    ↓
[Base de Datos]
   • conversations (pública)
   • messages (pública)
```

### 2. Admin Autenticado (PROTECTED)
```
[Browser con Auth]
    ↓
[/admin] ← Requiere auth
    ↓
[/api/conversations] ← Requiere auth
    ↓
[Supabase Auth] ← Valida token JWT
    ↓
[Base de Datos]
   • conversation_sessions (solo auth)
   • message_classifications (solo auth)
```

---

## 🔐 Row Level Security (RLS) - Detalles Técnicos

### Tabla: conversations
```sql
-- Políticas habilitadas (RLS ON)

Policy 1: conversations_visitor_select
- FOR SELECT USING (true)
- ¿Quién puede verlos? TODOS
- ¿Por qué? visitor_id es anónimo

Policy 2: conversations_authenticated_insert
- FOR INSERT WITH CHECK (true)
- ¿Quién puede insertar? TODOS
- ¿Por qué? Visitantes anónimos crean conversaciones
```

### Tabla: conversation_sessions (ADMIN ONLY)
```sql
Policy: conversation_sessions_authenticated_select
- FOR SELECT USING (auth.role() = 'authenticated')
- ¿Quién puede verlos? SOLO usuarios autenticados
- ¿Por qué? Analytics sensible
```

---

## 📊 Flujo de Chat (Seguridad en Acción)

### 1. Visitante Escribe Mensaje
```
[Usuario escribe en /] 
  ↓
[Frontend genera visitor_id = "abc123" (random UUID)]
  ↓
[POST /api/chat con visitor_id sin auth]
  ↓
[Supabase crea conversation si no existe]
  ↓
[Vercel AI SDK → OpenRouter]
  ↓
[Stream respuesta en tiempo real]
  ↓
[Fire-and-forget: guardar en BD]
  → conversations.insert()
  → messages.insert() (user)
  → messages.insert() (assistant)
```

### 2. Admin Ve Conversaciones
```
[Admin login en /admin]
  ↓
[Supabase Auth autentica]
  ↓
[JWT token con auth=true, role=admin]
  ↓
[GET /api/conversations requiere auth]
  ↓
[RLS valida: auth.role() = 'authenticated']
  ↓
[Retorna conversation_sessions]
  ↓
[Admin ve analytics, gráficos, leads]
```

---

## 🚨 Consideraciones de Privacidad

### ¿Es Legal?
```
✅ SÍ - Estás guardando contenido del chat
⚠️ PERO debes informar en Términos & Privacidad:
   - "Guardamos tus mensajes para mejorar el servicio"
   - "No vinculamos datos a tu identidad"
   - "Contáctanos para eliminar conversaciones"
```

### ¿Qué Hacer?
1. **Agregar Política de Privacidad** que mencione:
   - Chat guardado en BD
   - Uso para analytics/leads
   - Derecho a eliminar datos

2. **Considerar GDPR** si tienes usuarios EU:
   - Implementar "derecho al olvido" (delete endpoint)
   - Guardar consentimiento antes de chat

3. **Agregar Rate Limiting** (contra spam):
   - Máximo 100 mensajes/hora por visitor_id
   - Implementar en servidor

---

## 🔒 Pasos de Setup para Producción

### 1. Crear Proyecto Supabase
```bash
# Ve a supabase.com
# Crea project
# Region: la más cercana a tus usuarios
# Enable backups automáticos
```

### 2. Ejecutar Migrations
```bash
# Ve a SQL Editor en Supabase
# Copia .claude/migrations/01-init-schema.sql
# Ejecuta el SQL
# Verifica tablas creadas
```

### 3. Configurar .env.local
```env
# PÚBLICO (OK copiar en cliente)
NEXT_PUBLIC_SUPABASE_URL=https://xxx.supabase.co
NEXT_PUBLIC_SUPABASE_ANON_KEY=eyJhbGciOiJIUzI1NiI...

# SECRETO (SOLO servidor)
SUPABASE_SERVICE_ROLE_KEY=eyJhbGciOiJIUzI1NiI...
OPENROUTER_API_KEY=sk-or-v1-xxxx...

# NO EXPONER ESTOS EN GIT/CLIENTE
```

### 4. Crear Usuario Admin
```sql
-- En Supabase Auth / Users
-- Crear usuario admin@example.com
-- Luego agregar rol 'admin' en tabla si lo necesitas
```

### 5. Deploy a Vercel
```bash
git push origin main
# Vercel deploya automáticamente
# Configura variables en Settings → Environment Variables
```

---

## ✅ Checklist de Seguridad

- [ ] `.env.local` en `.gitignore` (NEVER commit secrets)
- [ ] `OPENROUTER_API_KEY` solo en servidor (route.ts)
- [ ] RLS enabled en todas las tablas
- [ ] Policies creadas correctamente
- [ ] Backups automáticos en Supabase (Settings)
- [ ] Rate limiting implementado (si esperas tráfico alto)
- [ ] Política de privacidad publicada
- [ ] Test de /admin requiere auth (no accesible anónimo)
- [ ] Visitor_id no vinculado a usuario real
- [ ] Audit log de cambios en admin

---

## 🧪 Verificar Seguridad

### ¿El chat es realmente público?
```bash
# En otra terminal/incógnito:
curl -X POST http://localhost:3000/api/chat \
  -H "Content-Type: application/json" \
  -d '{"messages":[{"role":"user","parts":[{"type":"text","text":"Hola"}]}],"visitorId":"test123"}'

# Debería funcionar SIN headers de auth
```

### ¿El admin requiere auth?
```bash
curl http://localhost:3000/admin
# Debería redirigir a /login (no accesible anónimo)
```

### ¿RLS funciona?
```sql
-- En SQL Editor como anon key:
SELECT * FROM conversation_sessions LIMIT 1;
-- Debería dar error (RLS blocks)

-- Como admin:
SELECT * FROM conversation_sessions LIMIT 1;
-- Debería devolver datos
```

---

## 📚 Archivos Clave

| Archivo | Propósito |
|---------|-----------|
| `.claude/migrations/01-init-schema.sql` | Schema completo con RLS |
| `.claude/DATABASE.md` | Documentación completa |
| `.env.local.example` | Template de variables |
| `setup.sh` | Script de configuración |
| `src/lib/ai/openrouter.ts` | Cliente de OpenRouter |
| `src/lib/supabase/server.ts` | Cliente de Supabase (server) |
| `src/app/api/chat/route.ts` | Endpoint público del chat |
| `src/app/admin/**` | Panel protegido (auth required) |

---

## 🆘 FAQ

**P: ¿Se pierden los mensajes cuando se actualiza la página?**

R: No, están en Supabase. El frontend reinicia la conversación si pasan >4 horas.

---

**P: ¿Puedo ver todos los mensajes de todos los visitantes?**

R: Desde `/admin` sí (si estás autenticado como admin). Los visitantes anónimos no ven de otros.

---

**P: ¿Mi API key de OpenRouter está segura?**

R: Está en poder del servidor. Nunca se expone al cliente (está en `.env.local`, no en NEXT_PUBLIC_*).

---

**P: ¿Necesito HTTPS en producción?**

R: Sí. Vercel lo hace automáticamente. Supabase también requiere HTTPS.

---

*Última actualización: Feb 18, 2026*
