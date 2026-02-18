#!/bin/bash

# ============================================================================
# SaaS Factory - Setup Script
# Configura variables de entorno y ejecuta checklist
# ============================================================================

set -e

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

echo -e "${BLUE}🚀 SaaS Factory - Setup${NC}\n"

# ============================================================================
# 1. Verificar .env.local
# ============================================================================

if [ ! -f .env.local ]; then
    echo -e "${YELLOW}⚠️  .env.local no existe${NC}"
    cp .env.local.example .env.local
    echo -e "${GREEN}✓ Creado .env.local (desde ejemplo)${NC}\n"
else
    echo -e "${GREEN}✓ .env.local ya existe${NC}\n"
fi

# ============================================================================
# 2. Verificar variables críticas
# ============================================================================

echo -e "${BLUE}📋 Verificando variables de entorno...${NC}\n"

MISSING=0

check_env() {
    local var=$1
    local pretty=$2
    
    if grep -q "^${var}=" .env.local 2>/dev/null; then
        value=$(grep "^${var}=" .env.local | cut -d= -f2-)
        if [ -z "$value" ] || [[ "$value" == *"your_"* ]]; then
            echo -e "${RED}✗ ${pretty} - FALTA CONFIGURAR${NC}"
            MISSING=$((MISSING + 1))
        else
            echo -e "${GREEN}✓ ${pretty}${NC}"
        fi
    else
        echo -e "${RED}✗ ${pretty} - NO ENCONTRADA${NC}"
        MISSING=$((MISSING + 1))
    fi
}

check_env "NEXT_PUBLIC_SUPABASE_URL" "Supabase URL"
check_env "NEXT_PUBLIC_SUPABASE_ANON_KEY" "Supabase ANON_KEY"
check_env "SUPABASE_SERVICE_ROLE_KEY" "Supabase SERVICE_ROLE_KEY"
check_env "OPENROUTER_API_KEY" "OpenRouter API Key"

echo ""

# ============================================================================
# 3. Mostrar guía de setup
# ============================================================================

if [ $MISSING -gt 0 ]; then
    echo -e "${YELLOW}⚠️  Faltan $MISSING variables de entorno${NC}\n"
    
    echo -e "${BLUE}📝 Guía de configuración:${NC}\n"
    
    echo -e "${YELLOW}1. SUPABASE${NC}"
    echo "   - Ve a: https://supabase.com"
    echo "   - Crea un nuevo proyecto"
    echo "   - Ve a: Settings → API"
    echo "   - Copia NEXT_PUBLIC_SUPABASE_URL"
    echo "   - Copia NEXT_PUBLIC_SUPABASE_ANON_KEY"
    echo "   - Copia SUPABASE_SERVICE_ROLE_KEY"
    echo ""
    
    echo -e "${YELLOW}2. OPENROUTER${NC}"
    echo "   - Ve a: https://openrouter.ai/settings/keys"
    echo "   - Crea una nueva API Key"
    echo "   - Copia OPENROUTER_API_KEY en .env.local"
    echo ""
    
    echo -e "${YELLOW}3. EJECUTA LAS MIGRATIONS${NC}"
    echo "   - Ve a tu proyecto Supabase"
    echo "   - SQL Editor → Copia contenido de:"
    echo "     .claude/migrations/01-init-schema.sql"
    echo "   - Ejecuta el SQL"
    echo ""
    
    echo -e "${BLUE}Una vez configurado, ejecuta:${NC}"
    echo "   npm run dev"
    echo ""
else
    echo -e "${GREEN}✅ Todas las variables están configuradas${NC}\n"
fi

# ============================================================================
# 4. Comandos útiles
# ============================================================================

echo -e "${BLUE}📚 Comandos útiles:${NC}\n"
echo "   npm run dev      → Iniciar servidor de desarrollo"
echo "   npm run build    → Build para producción"
echo "   npm run lint     → Verificar código"
echo "   npm run start    → Iniciar servidor en producción"
echo ""

# ============================================================================
# 5. Links útiles
# ============================================================================

echo -e "${BLUE}🔗 Links útiles:${NC}\n"
echo "   📘 Documentación: .claude/DATABASE.md"
echo "   🗄️  Migrations: .claude/migrations/"
echo "   ⚙️  Configuración: .env.local"
echo ""
