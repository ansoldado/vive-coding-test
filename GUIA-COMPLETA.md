# 🚀 Guía: Live Coding con Claude Code en VPS

Basado en la arquitectura discutida: **Docker + Volúmenes + Nginx + VS Code Remote Tunnels + Tailscale**

---

## 📋 Resumen de la arquitectura

```
Claude Code (móvil) 
    ↓ (edita código via GitHub)
    ↓
GitHub Repo (rama live-coding)
    ↓ (git pull manual o automático)
    ↓
VPS (/root/vive-coding-test/)
    ├─ Volúmenes Docker
    │   ├─ ./frontend → /app (Next.js hot reload)
    │   ├─ ./backend → /app (Django hot reload)
    │   └─ ./nginx → config
    ├─ Containers
    │   ├─ Next.js:3000
    │   ├─ Django:8000
    │   ├─ Nginx:80/443
    │   ├─ PostgreSQL
    │   └─ Redis
    └─ Nginx como Reverse Proxy
        ↓
Navegador (móvil/desktop)
    ├─ http://94.72.111.245 → Next.js
    ├─ http://94.72.111.245/api → Django
    └─ Hot reload automático
```

---

## 🔧 Instalación paso a paso

### Paso 1: Descarga los archivos

Descarga estos archivos de la carpeta `/outputs`:
- `docker-compose.yml`
- `nginx.conf`
- `Dockerfile.next`
- `Dockerfile.django`
- `setup-vps.sh`

### Paso 2: Copia archivos al VPS

```bash
# En tu Mac, en la carpeta donde descargaste los archivos:
scp docker-compose.yml root@94.72.111.245:/root/vive-coding-test/
scp nginx.conf root@94.72.111.245:/root/vive-coding-test/nginx/
scp Dockerfile.next root@94.72.111.245:/root/vive-coding-test/frontend/Dockerfile
scp Dockerfile.django root@94.72.111.245:/root/vive-coding-test/backend/Dockerfile
scp setup-vps.sh root@94.72.111.245:/root/
```

### Paso 3: Ejecuta setup en el VPS

```bash
ssh root@94.72.111.245
bash /root/setup-vps.sh
```

### Paso 4: Inicia Docker Compose

```bash
cd /root/vive-coding-test
docker-compose up -d
docker-compose logs -f  # Ver logs en vivo
```

Verifica que todo está corriendo:
```bash
docker-compose ps
# Debería mostrar: next, django, nginx, db, redis (todos "running")
```

### Paso 5: Verifica acceso desde navegador

Abre en tu navegador:
- **Frontend**: http://94.72.111.245:3000
- **API**: http://94.72.111.245/api
- **Nginx status**: http://94.72.111.245/health

---

## 🛠️ Configurar VS Code Remote Tunnels (opcional pero recomendado)

Esta opción te permite abrir VS Code en el navegador del móvil sin SSH directo.

### En el VPS:

```bash
# Instalar VS Code CLI
curl -FsSL https://aka.ms/install-vscode-server/setup.sh | sh

# Crear túnel
code tunnel

# Te dará un código que pegas en https://vscode.dev
```

Luego:
1. Abre https://vscode.dev en el móvil
2. Entra con tu GitHub
3. Ingresa el código del túnel
4. **Tienes VS Code completo en el navegador del móvil** con acceso al VPS

---

## 🌐 Configurar Tailscale (VPN mesh - más seguro)

Para una red privada entre móvil, Mac y VPS:

### En el VPS:

```bash
curl -fsSL https://tailscale.com/install.sh | sh
sudo tailscale up
# Te dará una URL para autenticar
```

### En tu Mac:

```bash
# Instala Tailscale desde https://tailscale.com/download/macos
tailscale up
```

### En tu móvil:

Descarga app de Tailscale, inicia sesión y conecta.

**Resultado**: Tu móvil, Mac y VPS están en una red privada. Accedes al VPS como:
- `http://100.x.x.x:3000` (IP privada Tailscale)

---

## 💻 Flujo de trabajo con Claude Code

### Opción A: GitHub + Claude Code

1. **En móvil**, abre Claude Code en navegador → conecta a tu GitHub repo
2. Claude abre rama `live-coding`
3. **Editas** desde el chat: "Edita frontend/page.tsx y añade..."
4. Claude hace cambios, commit y push automáticamente
5. **Manual**: En VPS, haz `git pull origin live-coding`
6. Hot reload automático en navegador

### Opción B: VS Code Remote Tunnels

1. Abre https://vscode.dev en móvil
2. Conecta al túnel del VPS
3. Edita archivos como si fuera local
4. Hot reload instantáneo

### Opción C: SSH directo (terminal móvil)

1. Descarga **Prompt 3** (iOS) o **Termius** (Android)
2. Conecta SSH a `94.72.111.245` con tu key
3. Edita con `nano` o `vim`
4. Hot reload automático

---

## 🔄 Hot Reload: Cómo funciona

La clave está en los **volúmenes** del `docker-compose.yml`:

```yaml
volumes:
  - ./frontend:/app      # Tu carpeta local → contenedor
  - /app/node_modules    # node_modules persisten
  - /app/.next          # cache .next persiste
```

Cuando editas un archivo en `/root/vive-coding-test/frontend/page.tsx`:
1. El contenedor lo ve **instantáneamente** en `/app/page.tsx`
2. Next.js detecta cambio → hot reload
3. Navegador recibe actualización WebSocket
4. Ves cambios **en ~1-2 segundos**

Lo mismo para Django con livereload.

---

## 🚨 Troubleshooting

### "Connection refused" en http://94.72.111.245

```bash
# Verifica que Nginx está corriendo
docker-compose logs nginx

# Reinicia Nginx
docker-compose restart nginx
```

### "Port 3000 already in use"

```bash
# Mapea a otro puerto en docker-compose.yml
ports:
  - "3001:3000"  # Usa 3001 en lugar de 3000
```

### Hot reload no funciona

```bash
# Verifica que los volúmenes están montados
docker inspect next_app | grep -A 5 Mounts

# Si no están, reinicia con:
docker-compose down
docker-compose up -d
```

### "Permission denied" al editar archivos

```bash
# Cambia permisos en VPS
sudo chown -R $USER:$USER /root/vive-coding-test
chmod -R 755 /root/vive-coding-test
```

---

## 📊 Monitoreo

Ver logs en tiempo real:

```bash
# Todos los servicios
docker-compose logs -f

# Solo Next.js
docker-compose logs -f next

# Solo Django
docker-compose logs -f django

# Solo Nginx
docker-compose logs -f nginx
```

Ver uso de recursos:

```bash
docker stats
```

---

## 🔐 Seguridad (checklist)

- [ ] Cambiar contraseña de PostgreSQL en `docker-compose.yml`
- [ ] Configurar firewall: `sudo ufw allow 22,80,443/tcp`
- [ ] SSL/TLS: Descomentar config HTTPS en `nginx.conf` y agregar certificados
- [ ] SSH: Usar keys, deshabilitar password auth
- [ ] Tailscale: Usa VPN en lugar de exponer puertos públicos
- [ ] GitHub: Agrega SSH key del VPS a tu repo para auto-pull

---

## ✅ Checklist final

```
Setup VPS:
  ☐ Docker y Docker Compose instalados
  ☐ Repo clonado en /root/vive-coding-test
  ☐ docker-compose.yml en la carpeta raíz
  ☐ Dockerfiles en frontend/ y backend/
  ☐ nginx.conf en nginx/
  ☐ docker-compose up -d ejecutado

Verificación:
  ☐ docker-compose ps muestra todos "running"
  ☐ http://94.72.111.245:3000 abre (o muestra error de app, pero no de conexión)
  ☐ http://94.72.111.245/api abre endpoint Django
  ☐ http://94.72.111.245/health muestra "healthy"

Conectividad:
  ☐ Claude Code conectado a GitHub
  ☐ VS Code Remote Tunnels configurado (opcional)
  ☐ Tailscale conectado entre dispositivos (opcional)

Live Coding:
  ☐ Prueba editar un archivo desde Claude Code
  ☐ Verifica que hot reload funciona en navegador
  ☐ Incrementa complejidad (edita templates, modelos, etc)
```

---

## 🎯 Próximos pasos

1. **Desarrollo**: Usa Claude Code diariamente desde el móvil
2. **Monitoreo**: Configura alertas si algo falla
3. **Backup**: Configura snapshots automáticos del VPS
4. **Producción**: Cuando esté listo, usa GitHub Actions para desplegar a producción

---

**¿Necesitas ayuda con algún paso?** Pregunta en cualquier momento.
