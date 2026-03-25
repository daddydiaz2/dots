#!/bin/bash

# Script para generar la estructura básica del proyecto

PROJECT_DIR="$1"
PROJECT_NAME="$2"

# Crear estructura de directorios
mkdir -p "$PROJECT_DIR"/{frontend,backend}
mkdir -p "$PROJECT_DIR"/backend/app/{core,api,models,schemas,crud,alembic}
mkdir -p "$PROJECT_DIR"/backend/app/api/v1/endpoints
mkdir -p "$PROJECT_DIR"/backend/app/alembic/versions
mkdir -p "$PROJECT_DIR"/frontend/src/{components,pages,hooks,services,types,utils,lib}
mkdir -p "$PROJECT_DIR"/frontend/src/components/{ui,layout,auth,common}
mkdir -p "$PROJECT_DIR"/frontend/public
mkdir -p "$PROJECT_DIR"/tests

# Crear archivos básicos
cat > "$PROJECT_DIR/README.md" << 'EOF'
# Proyecto Full-Stack

Proyecto generado automáticamente con autenticación y permisos granulares.

## Tecnologías

- **Frontend**: React + TypeScript + Vite + ShadCN/UI
- **Backend**: FastAPI + Python + PostgreSQL
- **Autenticación**: JWT
- **Contenedor**: Docker + Docker Compose

## Inicio Rápido

```bash
docker-compose up --build
```

## Acceso

- Frontend: http://localhost:3000
- Backend API: http://localhost:8000
- Documentación API: http://localhost:8000/docs

## Usuario Administrador

- Usuario: admin
- Email: admin@example.com
- Contraseña: [configurada durante la generación]
EOF

cat > "$PROJECT_DIR/.gitignore" << 'EOF'
# Python
__pycache__/
*.py[cod]
*$py.class
*.so
.Python
build/
develop-eggs/
dist/
downloads/
eggs/
.eggs/
lib/
lib64/
parts/
sdist/
var/
wheels/
*.egg-info/
.installed.cfg
*.egg
MANIFEST

# Virtual environments
.env
.venv
env/
venv/
ENV/
env.bak/
venv.bak/

# IDE
.vscode/
.idea/
*.swp
*.swo

# OS
.DS_Store
Thumbs.db

# Logs
*.log
logs/

# Database
*.db
*.sqlite3

# Node.js
node_modules/
npm-debug.log*
yarn-debug.log*
yarn-error.log*
.npm
.yarn-integrity

# Build outputs
dist/
build/
.next/
.nuxt/

# Environment variables
.env.local
.env.development.local
.env.test.local
.env.production.local
EOF

cat > "$PROJECT_DIR/.env.example" << 'EOF'
# Backend
DATABASE_URL=postgresql+asyncpg://postgres:password@db:5432/proyecto_db
REDIS_URL=redis://redis:6379/0
SECRET_KEY=your-secret-key-here
ALGORITHM=HS256
ACCESS_TOKEN_EXPIRE_MINUTES=30
REFRESH_TOKEN_EXPIRE_DAYS=7

# Database
POSTGRES_USER=postgres
POSTGRES_PASSWORD=password
POSTGRES_DB=proyecto_db

# Frontend
VITE_API_URL=http://localhost:8000
VITE_APP_NAME=Mi Proyecto
EOF

# Crear dockerignore
cat > "$PROJECT_DIR/.dockerignore" << 'EOF'
__pycache__
*.pyc
*.pyo
*.pyd
.Python
env
pip-log.txt
pip-delete-this-directory.txt
.tox
.coverage
.coverage.*
.cache
nosetests.xml
coverage.xml
*.cover
*.log
.git
.mypy_cache
.pytest_cache
.hypothesis
node_modules
npm-debug.log*
yarn-debug.log*
yarn-error.log*
.npm
.yarn-integrity
dist/
build/
.next/
.nuxt/
.env
.venv
EOF

echo "Estructura básica creada en $PROJECT_DIR"