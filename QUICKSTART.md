# 🚀 Quick Start - Setup en 5 Minutos

## 1️⃣ Crear Cuenta Supabase (2 min)
```bash
# https://supabase.com → Crear proyecto
# Region: la más cercana
# Nombre: "saas-web" (o el que prefieras)
```

Copia desde **Settings → API**:
```
NEXT_PUBLIC_SUPABASE_URL    = https://xxxxx.supabase.co
NEXT_PUBLIC_SUPABASE_ANON_KEY = eyJ...
SUPABASE_SERVICE_ROLE_KEY    = eyJ... (debajo de ANON_KEY)
```

---

## 2️⃣ Crear API Key OpenRouter (1 min)
```bash
# https://openrouter.ai/settings/keys → Crear Key
# Copia: OPENROUTER_API_KEY = sk-or-v1-...
```

---

## 3️⃣ Configurar Variables (30 sec)
```bash
# Crear .env.local
cp .env.local.example .env.local

# Editar .env.local y pegar las 4 variables:
# - NEXT_PUBLIC_SUPABASE_URL
# - NEXT_PUBLIC_SUPABASE_ANON_KEY
# - SUPABASE_SERVICE_ROLE_KEY
# - OPENROUTER_API_KEY
```

---

## 4️⃣ Ejecutar Migrations (1 min)
```bash
# En Supabase → SQL Editor
# Copiar contenido de: .claude/migrations/01-init-schema.sql
# Pegar y ejecutar (▶️ botón)

# Listo! Tablas creadas con RLS
```

---

## 5️⃣ Iniciar Servidor (30 sec)
```bash
npm run dev

# Abre: http://localhost:3000
# ¡Deberías ver el chat funcionando!
```

---

## ✅ Verificación Rápida

```bash
# En otra terminal:
bash setup.sh
# Debería mostrar ✅ todas las variables OK
```

---

## 📚 Documentación Completa

- **Seguridad**: [.claude/SECURITY.md](.claude/SECURITY.md)
- **Base de Datos**: [.claude/DATABASE.md](.claude/DATABASE.md)
- **Migrations**: [.claude/migrations/01-init-schema.sql](.claude/migrations/01-init-schema.sql)

---

## 🎯 ¿Qué Pasó?

```
[Visitante anonimo]
    ↓
[Escribe en chat]
    ↓
[/api/chat sin login]
    ↓
[OpenRouter responde con IA]
    ↓
[Se guarda en Supabase]
    ↓
[Admin puede ver en /admin]
```

**Seguridad**: Chat públic, pero admin panel protegido con RLS.

---

## 🆘 Problemas?

### "Supabase URL inválida"
```
❌ NEXT_PUBLIC_SUPABASE_URL está vacía o mal copiada
✅ Revisa que empiece con https://
```

### "No active agent"
```
❌ La migration no se ejecutó
✅ Ve a Supabase → SQL Editor → ejecuta 01-init-schema.sql
```

### "OpenRouter error"
```
❌ API Key inválida o límite alcanzado
✅ Verifica en openrouter.ai/settings/keys
✅ Revisa que tenga tokens disponibles
```

---

## 🚀 Deploy a Producción

```bash
# 1. Push a GitHub
git push origin main

# 2. Conecta a Vercel (auto deploy)
# 3. Configura variables en Vercel Settings
# 4. Listo! Tu app en producción
```

---

**¿Preguntas?** Revisa [.claude/DATABASE.md](.claude/DATABASE.md) para más detalles.
