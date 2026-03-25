#!/bin/bash

# Script para generar Docker y configuración de BD

PROJECT_DIR="$1"
PROJECT_NAME="$2"
BACKEND_PORT="$3"
FRONTEND_PORT="$4"

# docker-compose.yml
cat > "$PROJECT_DIR/docker-compose.yml" << EOF
version: '3.8'

services:
  db:
    image: postgres:15
    restart: always
    environment:
      POSTGRES_USER: postgres
      POSTGRES_PASSWORD: password
      POSTGRES_DB: proyecto_db
    ports:
      - "5432:5432"
    volumes:
      - postgres_data:/var/lib/postgresql/data

  redis:
    image: redis:7-alpine
    restart: always
    ports:
      - "6379:6379"
  redis:
    image: redis:7-alpine
    restart: always
    ports:
      - "6379:6379"

  minio:
    image: minio/minio:latest
    restart: always
    ports:
      - "9000:9000"
      - "9001:9001"
    environment:
      MINIO_ROOT_USER: minioadmin
      MINIO_ROOT_PASSWORD: minioadmin
    volumes:
      - minio_data:/data
    command: server /data --console-address ":9001"

  backend:
    build: ./backend
    restart: always
    environment:
      DATABASE_URL: postgresql+asyncpg://postgres:password@db:5432/proyecto_db
      REDIS_URL: redis://redis:6379/0
      SECRET_KEY: your-secret-key-here
    ports:
      - "$BACKEND_PORT:8000"
volumes:
  postgres_data:
  minio_data:
    depends_on:
      - db
      - redis
    volumes:
      - ./backend:/app
    command: uvicorn app.main:app --host 0.0.0.0 --port 8000 --reload

  frontend:
    build: ./frontend
    restart: always
    ports:
      - "$FRONTEND_PORT:3000"
    volumes:
      - ./frontend:/app
      - /app/node_modules
    command: npm run dev -- --host 0.0.0.0

volumes:
  postgres_data:
EOF

# Dockerfile para frontend
cat > "$PROJECT_DIR/frontend/Dockerfile" << 'EOF'
FROM node:18-alpine

WORKDIR /app

COPY package*.json ./
RUN npm install
MINIO_ENDPOINT=minio:9000
MINIO_ACCESS_KEY=minioadmin
MINIO_SECRET_KEY=minioadmin
MINIO_SECURE=False
MINIO_BUCKET_NAME=files
EOF

COPY . .

EXPOSE 3000

CMD ["npm", "run", "dev"]
EOF

# .env para backend
cat > "$PROJECT_DIR/backend/.env" << EOF
DATABASE_URL=postgresql+asyncpg://postgres:password@db:5432/proyecto_db
REDIS_URL=redis://redis:6379/0
SECRET_KEY=your-secret-key-here
ALGORITHM=HS256
ACCESS_TOKEN_EXPIRE_MINUTES=30
REFRESH_TOKEN_EXPIRE_DAYS=7
SERVER_NAME=localhost
SERVER_HOST=http://localhost
BACKEND_CORS_ORIGINS=http://localhost:$FRONTEND_PORT
PROJECT_NAME=$PROJECT_NAME
API_V1_STR=/api/v1
EOF

# .env para frontend
cat > "$PROJECT_DIR/frontend/.env" << EOF
VITE_API_URL=http://localhost:$BACKEND_PORT
VITE_APP_NAME=$PROJECT_NAME
EOF

echo "Docker y configuración generados."