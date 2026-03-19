#!/bin/bash

# Script de setup para VPS - Vive Coding Environment
# Uso: bash setup-vps.sh

set -e

echo "🚀 Iniciando setup del VPS para Vive Coding..."
echo ""

# Colores para output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Funciones auxiliares
print_status() {
    echo -e "${GREEN}✓${NC} $1"
}

print_error() {
    echo -e "${RED}✗${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}⚠${NC} $1"
}

# 1. Actualizar sistema
echo "📦 Actualizando sistema..."
sudo apt update
sudo apt upgrade -y
print_status "Sistema actualizado"
echo ""

# 2. Instalar Docker
if ! command -v docker &> /dev/null; then
    echo "🐳 Instalando Docker..."
    curl -fsSL https://get.docker.com -o get-docker.sh
    sudo sh get-docker.sh
    rm get-docker.sh
    print_status "Docker instalado"
else
    print_warning "Docker ya está instalado"
fi
echo ""

# 3. Instalar Docker Compose
if ! command -v docker-compose &> /dev/null; then
    echo "📋 Instalando Docker Compose..."
    sudo curl -L "https://github.com/docker/compose/releases/latest/download/docker-compose-$(uname -s)-$(uname -m)" -o /usr/local/bin/docker-compose
    sudo chmod +x /usr/local/bin/docker-compose
    print_status "Docker Compose instalado"
else
    print_warning "Docker Compose ya está instalado"
fi
echo ""

# 4. Instalar Git
if ! command -v git &> /dev/null; then
    echo "📚 Instalando Git..."
    sudo apt install -y git
    print_status "Git instalado"
else
    print_warning "Git ya está instalado"
fi
echo ""

# 5. Configurar usuario docker
echo "👤 Configurando permisos de Docker..."
sudo usermod -aG docker $USER
print_status "Usuario añadido al grupo docker (requiere logout/login)"
echo ""

# 6. Crear estructura de carpetas
echo "📁 Creando estructura de carpetas..."
mkdir -p /root/vive-coding-test/{frontend,backend,nginx}
cd /root/vive-coding-test
print_status "Carpetas creadas en /root/vive-coding-test"
echo ""

# 7. Clone del repo (si pasas la URL como argumento)
if [ -z "$1" ]; then
    print_warning "No se pasó URL de repo. Usa: bash setup-vps.sh <github-url>"
    echo "Ejemplo: bash setup-vps.sh https://github.com/usuario/mi-proyecto.git"
else
    echo "📥 Clonando repositorio..."
    git clone "$1" /root/vive-coding-test
    print_status "Repositorio clonado"
    echo ""
fi

# 8. Crear archivos de configuración si no existen
echo "⚙️  Configurando archivos..."

if [ ! -f "/root/vive-coding-test/docker-compose.yml" ]; then
    print_warning "docker-compose.yml no encontrado. Cópialo manualmente."
else
    print_status "docker-compose.yml encontrado"
fi

if [ ! -f "/root/vive-coding-test/nginx/nginx.conf" ]; then
    mkdir -p /root/vive-coding-test/nginx
    print_warning "nginx/nginx.conf no encontrado. Cópialo manualmente."
else
    print_status "nginx/nginx.conf encontrado"
fi

echo ""

# 9. Verificar Docker
echo "🧪 Verificando Docker..."
docker --version
docker-compose --version
print_status "Docker funcional"
echo ""

# 10. Resumen
echo "════════════════════════════════════════════════════════"
echo -e "${GREEN}✓ Setup completado${NC}"
echo "════════════════════════════════════════════════════════"
echo ""
echo "Próximos pasos:"
echo "1. Copiar docker-compose.yml a: /root/vive-coding-test/"
echo "2. Copiar nginx.conf a: /root/vive-coding-test/nginx/"
echo "3. Copiar Dockerfiles a: /root/vive-coding-test/"
echo "4. Ejecutar: cd /root/vive-coding-test && docker-compose up -d"
echo ""
echo "Verificar estado:"
echo "  docker-compose ps"
echo "  docker-compose logs -f"
echo ""
echo "Acceder a:"
echo "  Frontend: http://94.72.111.245:3000"
echo "  Backend:  http://94.72.111.245:8000"
echo "  API:      http://94.72.111.245/api"
echo ""
