# Guía de instalación y uso

Cómo levantar The Garrison System en una computadora, con datos de prueba.
Para una visión general del proyecto, ver el [README](../README.md).

## Requisitos Previos

### Software Obligatorio
- **Node.js** >= 22 LTS
- **Corepack** para usar la versión de pnpm de cada servicio
- **Docker** >= 24 y **Docker Compose** >= 2
- **Git** (con soporte para submódulos)

### Verificar instalación
```bash
node --version       # v22+
corepack enable
docker --version     # 24+
docker compose version
git --version
```

### Recursos mínimos
- 2 GB RAM disponible
- 500 MB espacio en disco
- Puertos libres: 3000 (backend), 4200 (frontend), 5432 (PostgreSQL), 6379 (Redis)

---

## Configuración Inicial

### 1. Clonar el repositorio con Submódulos

```bash
git clone --recurse-submodules https://github.com/lautaro-peralta/GarrSYS.git
cd GarrSYS
```

**Si ya clonaste sin `--recurse-submodules`:**
```bash
git submodule update --init --recursive
```

### 2. Levantar Infraestructura (PostgreSQL + Redis)

```bash
cd infra
docker compose up -d
```

Verificar que los servicios estén corriendo:
```bash
docker compose ps
# Deberías ver:
# NAME       STATUS
# postgres   Up (healthy)
# redis      Up
```

### 3. Configurar Backend

```bash
cd ../apps/backend
pnpm install
cp .env.example .env.development
```

`.env.example` ya trae los valores que coinciden con el Docker de este
repositorio. Sólo hay que cambiar `JWT_SECRET` por uno propio, de 32 caracteres o
más:

```bash
node -e "console.log(require('crypto').randomBytes(32).toString('hex'))"
```

El envío de correos es opcional: con `EMAIL_VERIFICATION_REQUIRED=false` se puede
ingresar sin verificar el email. Todas las variables están explicadas en la
[documentación del backend](../apps/backend/docs/03-ENVIRONMENT-CONFIG.md).

### 4. Configurar Frontend

```bash
cd ../frontend
pnpm install
```

El frontend ya está preconfigurado con proxy al backend en `http://localhost:3000` mediante `proxy.conf.json`. **No requiere cambios adicionales.**

---

## Ejecución Local

### Orden recomendada

#### Paso 1: Verificar infraestructura Docker
```bash
cd infra
docker compose ps
```
Espera a que `postgres` esté "healthy" (puede tardar 10-15 segundos).

#### Paso 2: Iniciar Backend
```bash
cd apps/backend
pnpm start:dev
```

**Salida esperada:**
```
[11:25:33.123] INFO (server): Starting application initialization...
[11:25:33.456] INFO (server): Initializing critical services (email, scheduler)...
[11:25:34.789] INFO (server): Application initialization completed successfully
[11:25:34.890] INFO (server): Server running on http://localhost:3000/ [development]
```

**Endpoints de verificación:**
- Health: `curl http://localhost:3000/health`
- API Docs: http://localhost:3000/api-docs

#### Paso 3: Iniciar Frontend (nueva terminal)
```bash
cd apps/frontend
pnpm start
```

**Salida esperada:**
```
✔ Compiled successfully.
✔ Built successfully.

** Angular Live Development Server is listening on localhost:4200 **
```

**Acceder:** http://localhost:4200

---

## Usuarios de Prueba

Estas credenciales corresponden al seed local. Para preparar una instancia
separada, seguí la [guía de evaluación](evaluacion.md).

| Rol | Usuario | Password | Funciones |
|-----|-------|----------|-----------|
| **Admin** | `thomas.shelby` | `password123` | Acceso total, gestión de usuarios |
| **Partner 1** | `arthur.shelby` | `password123` | Consejo, decisiones |
| **Partner 2** | `polly.gray` | `password123` | Consejo, decisiones |
| **Distributor 1** | `john.shelby` | `password123` | Ventas, inventario |
| **Distributor 2** | `michael.gray` | `password123` | Ventas, inventario |
| **Distributor 3** | `isaiah.jesus` | `password123` | Ventas, inventario |
| **Client 1** | `alfie.solomons` | `password123` | Compras |
| **Client 2** | `johnny.dogs` | `password123` | Compras |
| **Client 3** | `aberama.gold` | `password123` | Compras |
| **Authority 1** | `insp.campbell` | `password123` | Inspecciones |
| **Authority 2** | `moss.officer` | `password123` | Inspecciones |

**Datos de prueba incluidos:** 15 zonas, 26 productos, 27 usuarios, 12 ventas,
10 sobornos, 8 decisiones del consejo y 4 revisiones mensuales.

---

## Cargar Datos de Prueba

Para la primera carga en una base local vacía, antes de iniciar la API

```bash
cd apps/backend
pnpm build
pnpm schema:create
pnpm seed
```

La carga inicial se detiene si la base ya tiene datos. El comando `make load-data` ejecuta la misma carga. Para reemplazar datos de una demo local descartable en `tpdesarrollo` existe `pnpm seed --reset-demo`. Ese comando borra los datos de la demo.

### Verificar que los datos se cargaron

```bash
# Acceder a Swagger
curl http://localhost:3000/api-docs

# O probar login
curl -X POST http://localhost:3000/api/auth/login \
  -H "Content-Type: application/json" \
  -d '{
    "email": "thomas.shelby",
    "password": "password123"
  }'
```

---

## Troubleshooting

### Error: "Cannot connect to PostgreSQL"

**Síntomas:** Backend falla con `Error: connect ECONNREFUSED 127.0.0.1:5432`

**Soluciones:**
1. Verifica que Docker está corriendo y PostgreSQL está iniciado:
   ```bash
   docker compose ps
   docker compose logs postgres
   ```
2. Verifica que el puerto 5432 está libre:
   ```bash
   # Windows
   netstat -ano | findstr :5432
   
   # Linux/Mac
   lsof -i :5432
   ```
3. Verifica credenciales en `.env.development`:
   ```env
   DB_HOST=localhost
   DB_PORT=5432
   DB_USER=postgres
   DB_PASSWORD=postgres
   DB_NAME=tpdesarrollo
   ```
4. Si todo falla, recrea la infraestructura:
   ```bash
   cd infra
   docker compose down -v
   docker compose up -d
   ```

---

### Error: "Redis connection failed"

**Síntomas:** Backend logs muestran `Error: connect ECONNREFUSED 127.0.0.1:6379`

**Soluciones:**
1. **Opción A (Recomendado):** Desactiva Redis (es opcional):
   ```env
   REDIS_ENABLED=false
   ```
2. **Opción B:** Verifica que Redis está corriendo:
   ```bash
   docker compose ps redis
   docker compose logs redis
   ```

---

### Error: "Port 3000/4200 already in use"

**Síntomas:** `Error: listen EADDRINUSE: address already in use :::3000`

**Soluciones:**
1. Encuentra qué proceso usa el puerto:
   ```bash
   # Windows
   netstat -ano | findstr :3000
   
   # Linux/Mac
   lsof -i :3000
   ```
2. Cierra el proceso o cambia el puerto en `.env.development`:
   ```env
   PORT=3001
   ```
3. Para el frontend, puedes usar:
   ```bash
   ng serve --port 4201
   ```

---

### Error: "Submódulos vacíos" / "apps/backend no existe"

**Síntomas:** Las carpetas `apps/backend` y `apps/frontend` están vacías

**Soluciones:**
```bash
# Descargar submódulos
git submodule update --init --recursive

# O fuerza sincronización
git submodule sync --recursive
git submodule update --init --recursive
```

---

### Error: "CORS policy" en el frontend

**Síntomas:** Console muestra `Access to XMLHttpRequest blocked by CORS policy`

**Soluciones:**
1. Verifica que el backend está corriendo en `http://localhost:3000`
2. Verifica `proxy.conf.json` en el frontend:
   ```json
   {
     "/api": {
       "target": "http://localhost:3000",
       "changeOrigin": true
     }
   }
   ```
3. Verifica variable en backend `.env.development`:
   ```env
   ALLOWED_ORIGINS=http://localhost:4200
   ```

---

### Error: "La base de datos está vacía"

**Síntomas:** Login falla aunque backend esté corriendo

**Solución:** Carga los datos de prueba:
```bash
make load-data
# O manualmente:
cd apps/backend && pnpm seed
```

---

### Error: "Versión de Node.js incorrecta"

**Síntomas:** `Node.js v16 not supported` o similar

**Solución:**
```bash
# Verificar versión actual
node --version

# Si no tienes Node.js 22+, instálalo:
# Opción A: Desde nodejs.org
# Opción B: Con nvm (recomendado)
nvm install 22
nvm use 22
```

---

### Error: "pnpm not found"

**Síntomas:** `command not found: pnpm`

**Solución:**
```bash
corepack enable
pnpm --version  # Verificar
```

---

### Limpiar todo y empezar de nuevo

Si tienes problemas persistentes:

```bash
# 1. Detener todo
cd infra
docker compose down -v

# 2. Limpiar backend
cd ../apps/backend
rm -rf node_modules dist
pnpm install

# 3. Limpiar frontend
cd ../frontend
rm -rf node_modules .angular dist
pnpm install

# 4. Levantar infraestructura de nuevo
cd ../../infra
docker compose up -d

# 5. Iniciar backend y frontend (en diferentes terminales)
cd ../apps/backend && pnpm start:dev
cd ../apps/frontend && pnpm start
```

---

### Comandos Útiles Rápidos

```bash
# Verificar estado de todo
make status

# Ver logs de Docker
docker compose logs -f

# Build de producción
cd apps/frontend && pnpm build

# Pruebas
cd apps/backend && pnpm test
cd apps/frontend && pnpm test:ci
```
