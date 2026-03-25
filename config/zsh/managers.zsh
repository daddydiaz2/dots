# Función auxiliar para agregar django_extensions automáticamente
_dj_enable_extensions() {
    # Buscar settings.py en múltiples ubicaciones comunes
    local settings_files=(
        "*/settings.py"
        "*/settings/base.py"
        "config/settings.py"
        "config/settings/base.py"
        "src/*/settings.py"
    )

    local settings_file=""
    for pattern in "${settings_files[@]}"; do
        settings_file=$(find . -path "./venv" -prune -o -path "*/$pattern" -type f -print 2>/dev/null | head -1)
        [[ -n "$settings_file" ]] && break
    done

    # Si no se encontró, buscar más amplio
    if [[ -z "$settings_file" ]]; then
        settings_file=$(find . -path "./venv" -prune -o -name "settings.py" -type f -print 2>/dev/null | grep -v __pycache__ | head -1)
    fi

    if [[ -z "$settings_file" ]]; then
        echo "❌ No se encontró settings.py"
        return 1
    fi

    echo "🔧 Configurando: $settings_file"

    # Verificar si ya está configurado
    if grep -q "django_extensions" "$settings_file" 2>/dev/null; then
        echo "✅ django_extensions ya está en INSTALLED_APPS"
        return 0
    fi

    # Agregar django_extensions a INSTALLED_APPS
    # Usar sed para insertar antes del corchete de cierre de INSTALLED_APPS
    if grep -q "^INSTALLED_APPS\s*=" "$settings_file"; then
        # Encontrar la línea con el último elemento de INSTALLED_APPS y agregar django_extensions después
        sed -i '/^INSTALLED_APPS/,/\]/ { /\s*\]\s*$/i\        '"'"'django_extensions'"'"',
}' "$settings_file"
        echo "✅ Agregado 'django_extensions' a INSTALLED_APPS"
        return 0
    else
        echo "❌ No se pudo encontrar INSTALLED_APPS en $settings_file"
        return 1
    fi
}

# =============================================================================
# DJSTART - Crear proyecto Django con estructura profesional
# =============================================================================
# Uso: djstart [nombre_proyecto]
# Crea un proyecto Django con la mejor estructura posible:
# - config/ para configuración (no el nombre del proyecto)
# - apps/ para todas las aplicaciones Django
# - Settings divididos por entorno (base, local, production)
# - Estructura de requirements organizada
# - Pre-configurado con buenas prácticas
# =============================================================================
djstart() {
    local project_name="${1:-myproject}"
    local project_dir="$PWD/$project_name"

    # Validar nombre del proyecto
    if [[ ! "$project_name" =~ ^[a-zA-Z][a-zA-Z0-9_]*$ ]]; then
        echo "❌ Nombre inválido. Usar solo letras, números y guiones bajos."
        echo "   Ejemplo: djstart myproject"
        return 1
    fi

    if [[ -d "$project_dir" ]]; then
        echo "❌ El directorio '$project_name' ya existe"
        return 1
    fi

    echo "🚀 Creando proyecto Django: $project_name"
    echo ""

    # Crear directorio raíz
    mkdir -p "$project_dir"
    cd "$project_dir"

    # Crear entorno virtual
    echo "📦 Creando entorno virtual..."
    python -m venv venv
    source venv/bin/activate

    # Instalar Django y dependencias esenciales
    echo "📦 Instalando Django y dependencias..."
    pip install --quiet django python-dotenv django-extensions django-debug-toolbar psycopg2-binary django-db-logger

    # Crear estructura de directorios
    echo "📁 Creando estructura de carpetas..."
    mkdir -p config
    mkdir -p apps
    mkdir -p templates/{base,components}
    mkdir -p static/{css,js,images}
    mkdir -p media
    mkdir -p docs
    mkdir -p tests
    mkdir -p scripts

    # Archivos __init__.py
    touch config/__init__.py
    touch apps/__init__.py
    touch tests/__init__.py

    # =====================================================
    # ARCHIVO: manage.py
    # =====================================================
    cat > manage.py << 'EOF'
#!/usr/bin/env python
"""Django's command-line utility for administrative tasks."""
import os
import sys


def main():
    """Run administrative tasks."""
    os.environ.setdefault('DJANGO_SETTINGS_MODULE', 'config.settings')
    try:
        from django.core.management import execute_from_command_line
    except ImportError as exc:
        raise ImportError(
            "Couldn't import Django. Are you sure it's installed and "
            "available on your PYTHONPATH environment variable? Did you "
            "forget to activate a virtual environment?"
        ) from exc
    execute_from_command_line(sys.argv)


if __name__ == '__main__':
    main()
EOF
    chmod +x manage.py


    # =====================================================
    # ARCHIVO: config/settings.py
    # =====================================================
    cat > config/settings.py << 'PYEOF'
"""
Django settings for $project_name project.

Configuración unificada que usa variables de entorno para controlar
el comportamiento en desarrollo vs producción.
"""

import os
from pathlib import Path
from dotenv import load_dotenv

# Build paths inside the project like this: BASE_DIR / 'subdir'.
BASE_DIR = Path(__file__).resolve().parent.parent

# Load environment variables from .env file
load_dotenv(BASE_DIR / '.env')

# =============================================================================
# MODO DEBUG
# =============================================================================
DEBUG = os.getenv('DEBUG', 'True').lower() in ('true', '1', 'yes')

# =============================================================================
# CONFIGURACIÓN GENERAL
# =============================================================================
SECRET_KEY = os.getenv('DJANGO_SECRET_KEY', 'django-insecure-change-me-in-production')

ALLOWED_HOSTS = os.getenv('ALLOWED_HOSTS', '').split(',') if os.getenv('ALLOWED_HOSTS') else ['localhost', '127.0.0.1', '[::1]']

# =============================================================================
# APLICACIONES DJANGO
# =============================================================================
DJANGO_APPS = [
    'django.contrib.admin',
    'django.contrib.auth',
    'django.contrib.contenttypes',
    'django.contrib.sessions',
    'django.contrib.messages',
    'django.contrib.staticfiles',
    'django.contrib.humanize',
]

THIRD_PARTY_APPS = [
    'django_extensions',
    'django_db_logger',
]

# Debug Toolbar solo en desarrollo
if DEBUG:
    THIRD_PARTY_APPS.append('debug_toolbar')

LOCAL_APPS = [
    # Apps del proyecto
    'apps.core',
]

INSTALLED_APPS = DJANGO_APPS + THIRD_PARTY_APPS + LOCAL_APPS

# =============================================================================
# MIDDLEWARE
# =============================================================================
MIDDLEWARE = [
    'django.middleware.security.SecurityMiddleware',
    'django.contrib.sessions.middleware.SessionMiddleware',
    'django.middleware.common.CommonMiddleware',
    'django.middleware.csrf.CsrfViewMiddleware',
    'django.contrib.auth.middleware.AuthenticationMiddleware',
    'django.contrib.messages.middleware.MessageMiddleware',
    'django.middleware.clickjacking.XFrameOptionsMiddleware',
]

if DEBUG:
    MIDDLEWARE.insert(0, 'debug_toolbar.middleware.DebugToolbarMiddleware')

# =============================================================================
# URLs Y WSGI
# =============================================================================
ROOT_URLCONF = 'config.urls'

WSGI_APPLICATION = 'config.wsgi.application'
ASGI_APPLICATION = 'config.asgi.application'

# =============================================================================
# TEMPLATES
# =============================================================================
TEMPLATES = [
    {
        'BACKEND': 'django.template.backends.django.DjangoTemplates',
        'DIRS': [BASE_DIR / 'templates'],
        'APP_DIRS': True,
        'OPTIONS': {
            'context_processors': [
                'django.template.context_processors.debug',
                'django.template.context_processors.request',
                'django.contrib.auth.context_processors.auth',
                'django.contrib.messages.context_processors.messages',
            ],
        },
    },
]

# =============================================================================
# BASE DE DATOS (PostgreSQL)
# =============================================================================
DATABASES = {
    'default': {
        'ENGINE': 'django.db.backends.postgresql',
        'NAME': os.getenv('DB_NAME', '$project_name'),
        'USER': os.getenv('DB_USER', 'postgres'),
        'PASSWORD': os.getenv('DB_PASSWORD', 'postgres'),
        'HOST': os.getenv('DB_HOST', 'localhost'),
        'PORT': os.getenv('DB_PORT', '5432'),
    }
}

# En producción, agregar persistencia de conexiones
if not DEBUG:
    DATABASES['default']['CONN_MAX_AGE'] = 600

# =============================================================================
# VALIDACIÓN DE CONTRASEÑAS
# =============================================================================
AUTH_PASSWORD_VALIDATORS = [
    {'NAME': 'django.contrib.auth.password_validation.UserAttributeSimilarityValidator'},
    {'NAME': 'django.contrib.auth.password_validation.MinimumLengthValidator'},
    {'NAME': 'django.contrib.auth.password_validation.CommonPasswordValidator'},
    {'NAME': 'django.contrib.auth.password_validation.NumericPasswordValidator'},
]

# =============================================================================
# INTERNACIONALIZACIÓN
# =============================================================================
LANGUAGE_CODE = 'es-es'
TIME_ZONE = 'America/Argentina/Buenos_Aires'
USE_I18N = True
USE_TZ = True

# =============================================================================
# ARCHIVOS ESTÁTICOS Y MEDIA
# =============================================================================
STATIC_URL = 'static/'
STATIC_ROOT = BASE_DIR / 'staticfiles'
STATICFILES_DIRS = [BASE_DIR / 'static']

MEDIA_URL = 'media/'
MEDIA_ROOT = BASE_DIR / 'media'

# =============================================================================
# EMAIL
# =============================================================================
if DEBUG:
    EMAIL_BACKEND = 'django.core.mail.backends.console.EmailBackend'
else:
    EMAIL_BACKEND = 'django.core.mail.backends.smtp.EmailBackend'
    EMAIL_HOST = os.getenv('EMAIL_HOST', 'smtp.gmail.com')
    EMAIL_PORT = int(os.getenv('EMAIL_PORT', 587))
    EMAIL_USE_TLS = True
    EMAIL_HOST_USER = os.getenv('EMAIL_HOST_USER', '')
    EMAIL_HOST_PASSWORD = os.getenv('EMAIL_HOST_PASSWORD', '')
    DEFAULT_FROM_EMAIL = os.getenv('DEFAULT_FROM_EMAIL', 'noreply@example.com')

# =============================================================================
# CACHES
# =============================================================================
if DEBUG:
    CACHES = {
        'default': {
            'BACKEND': 'django.core.cache.backends.dummy.DummyCache',
        }
    }
else:
    CACHES = {
        'default': {
            'BACKEND': 'django_redis.cache.RedisCache',
            'LOCATION': os.getenv('REDIS_URL', 'redis://127.0.0.1:6379/1'),
            'OPTIONS': {'CLIENT_CLASS': 'django_redis.client.DefaultClient'}
        }
    }

# =============================================================================
# DEBUG TOOLBAR (solo en desarrollo)
# =============================================================================
if DEBUG:
    INTERNAL_IPS = ['127.0.0.1']

# =============================================================================
# SEGURIDAD
# =============================================================================
if DEBUG:
    # Seguridad relajada para desarrollo
    SECURE_BROWSER_XSS_FILTER = True
    SECURE_CONTENT_TYPE_NOSNIFF = True
    X_FRAME_OPTIONS = 'DENY'
    CSRF_COOKIE_SECURE = False
    SESSION_COOKIE_SECURE = False
    SECURE_SSL_REDIRECT = False
else:
    # Seguridad estricta para producción
    SECURE_BROWSER_XSS_FILTER = True
    SECURE_CONTENT_TYPE_NOSNIFF = True
    X_FRAME_OPTIONS = 'DENY'
    SECURE_SSL_REDIRECT = True
    SECURE_PROXY_SSL_HEADER = ('HTTP_X_FORWARDED_PROTO', 'https')
    SESSION_COOKIE_SECURE = True
    CSRF_COOKIE_SECURE = True
    SECURE_HSTS_SECONDS = 31536000
    SECURE_HSTS_INCLUDE_SUBDOMAINS = True
    SECURE_HSTS_PRELOAD = True

# =============================================================================
# DEFAULT PRIMARY KEY
# =============================================================================
DEFAULT_AUTO_FIELD = 'django.db.models.BigAutoField'

# =============================================================================
# LOGGING (con django-db-logger)
# =============================================================================
LOGGING = {
    'version': 1,
    'disable_existing_loggers': False,
    'formatters': {
        'verbose': {
            'format': '{levelname} {asctime} {module} {process:d} {thread:d} {message}',
            'style': '{',
        },
        'simple': {
            'format': '{levelname} {message}',
            'style': '{',
        },
        'detallado': {
            'format': '{levelname} {asctime} {module} {message}',
            'style': '{',
        },
    },
    'handlers': {
        'console': {
            'class': 'logging.StreamHandler',
            'formatter': 'verbose' if DEBUG else 'simple',
        },
        'file': {
            'class': 'logging.FileHandler',
            'filename': BASE_DIR / 'logs' / 'django.log',
            'formatter': 'verbose',
        },
        'db': {
            'level': 'WARNING',
            'class': 'django_db_logger.db_log_handler.DatabaseLogHandler',
            'formatter': 'detallado',
        },
    },
    'root': {
        'handlers': ['console'],
        'level': 'INFO',
    },
    'loggers': {
        'django': {
            'handlers': ['console', 'db'],
            'level': 'DEBUG' if DEBUG else 'WARNING',
            'propagate': False,
        },
        'django.request': {
            'handlers': ['db'],
            'level': 'ERROR',
            'propagate': False,
        },
        '$project_name': {
            'handlers': ['console', 'db'],
            'level': 'DEBUG' if DEBUG else 'WARNING',
            'propagate': False,
        },
    },
}

# Crear directorio de logs si no existe
if not DEBUG:
    os.makedirs(BASE_DIR / 'logs', exist_ok=True)

# =============================================================================
# ADMINISTRADORES (configurar en producción)
# =============================================================================
ADMINS = []
MANAGERS = ADMINS
PYEOF
    # =====================================================
    # ARCHIVO: config/urls.py
    # =====================================================
    cat > config/urls.py << 'EOF'
"""
URL configuration for project.
"""
from django.contrib import admin
from django.urls import path, include
from django.conf import settings
from django.conf.urls.static import static

urlpatterns = [
    path('admin/', admin.site.urls),
    # path('', include('apps.core.urls', namespace='core')),
]

# Debug Toolbar y archivos media en desarrollo
if settings.DEBUG:
    from django.views.generic import TemplateView
    
    # Página de inicio temporal para desarrollo
    urlpatterns += [
        path('', TemplateView.as_view(template_name='base/home.html'), name='home'),
    ]
    
    # Debug Toolbar
    if 'debug_toolbar' in settings.INSTALLED_APPS:
        import debug_toolbar
        urlpatterns = [
            path('__debug__/', include(debug_toolbar.urls)),
        ] + urlpatterns
    
    # Servir archivos media y static en desarrollo
    urlpatterns += static(settings.MEDIA_URL, document_root=settings.MEDIA_ROOT)
    urlpatterns += static(settings.STATIC_URL, document_root=settings.STATIC_ROOT)
EOF

    # =====================================================
    # ARCHIVO: config/wsgi.py
    # =====================================================
    cat > config/wsgi.py << 'EOF'
"""
WSGI config for project.
It exposes the WSGI callable as a module-level variable named ``application``.
"""

import os

from django.core.wsgi import get_wsgi_application

os.environ.setdefault('DJANGO_SETTINGS_MODULE', 'config.settings')

application = get_wsgi_application()
EOF

    # =====================================================
    # ARCHIVO: config/asgi.py
    # =====================================================
    cat > config/asgi.py << 'EOF'
"""
ASGI config for project.
It exposes the ASGI callable as a module-level variable named ``application``.
"""

import os

from django.core.asgi import get_asgi_application

os.environ.setdefault('DJANGO_SETTINGS_MODULE', 'config.settings')

application = get_asgi_application()
EOF


    # =====================================================
    # ARCHIVO: requirements.txt (único archivo)
    # =====================================================
    cat > requirements.txt << 'EOF'
# =============================================================================
# DEPENDENCIAS DEL PROYECTO
# =============================================================================

# Django
Django>=5.2,<5.3

# Variables de entorno
python-dotenv>=1.0.0

# Django Extensions (comandos adicionales de manage.py)
django-extensions>=3.2.0

# Base de datos PostgreSQL
psycopg2-binary>=2.9.0

# Database Logging
django-db-logger>=0.1.13

# Imágenes
Pillow>=10.0.0

# Fechas y tiempos
python-dateutil>=2.8.0

# Debug Toolbar
django-debug-toolbar>=4.0.0

# Testing
pytest>=7.0.0
pytest-django>=4.5.0
pytest-cov>=4.0.0
coverage>=7.0.0
factory-boy>=3.3.0
faker>=20.0.0

# Linting y formateo
black>=23.0.0
isort>=5.12.0
flake8>=6.0.0

# Mejor shell de Django
ipython>=8.0.0
ipdb>=0.13.0

# Recarga automática en desarrollo
watchdog>=3.0.0

# Static files (Whitenoise)
whitenoise>=6.6.0

# Seguridad
django-csp>=3.7
django-cors-headers>=4.3.0

# Compresión de static files
django-compressor>=4.4
EOF
    # =====================================================
    # ARCHIVO: .env.example
    # =====================================================
    cat > .env.example << EOF
# =============================================================================
# VARIABLES DE ENTORNO - Copiar a .env y configurar
# =============================================================================

# Django
DJANGO_SECRET_KEY=cambiar-en-produccion-generar-una-clave-segura-de-50-caracteres
DJANGO_SETTINGS_MODULE=config.settings
DEBUG=True

# Base de datos PostgreSQL
DB_NAME=$project_name
DB_USER=$project_name
DB_PASSWORD=cambiar-password-seguro
DB_HOST=localhost
DB_PORT=5432

# Email (configurar en producción)
# EMAIL_HOST=smtp.gmail.com
# EMAIL_PORT=587
# EMAIL_HOST_USER=tu-email@gmail.com
# EMAIL_HOST_PASSWORD=tu-password-o-app-key
# DEFAULT_FROM_EMAIL=noreply@example.com

# Redis (para caché en producción)
# REDIS_URL=redis://127.0.0.1:6379/1

# Sentry DSN (para error tracking en producción)
# SENTRY_DSN=https://xxx@yyy.sentry.io/zzz

# Hosts permitidos en producción (separados por coma)
# ALLOWED_HOSTS=.tudominio.com,www.tudominio.com
EOF

    # =====================================================
    # ARCHIVO: .gitignore
    # =====================================================
    cat > .gitignore << 'EOF'
# =============================================================================
# DJANGO
# =============================================================================
*.log
*.pot
*.pyc
__pycache__/
local_settings.py
db.sqlite3
db.sqlite3-journal
media/

# =============================================================================
# ENTORNOS VIRTUALES
# =============================================================================
venv/
ENV/
env/
.venv/

# =============================================================================
# VARIABLES DE ENTORNO
# =============================================================================
.env
.env.local
.env.production

# =============================================================================
# PYCHARM / JETBRAINS
# =============================================================================
.idea/
*.iml
*.iws

# =============================================================================
# VS CODE
# =============================================================================
.vscode/
*.code-workspace

# =============================================================================
# PYTHON
# =============================================================================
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

# =============================================================================
# TESTING
# =============================================================================
.coverage
.pytest_cache/
htmlcov/
.tox/
.nox/
coverage.xml
*.cover
.hypothesis/

# =============================================================================
# STATIC FILES
# =============================================================================
staticfiles/
static_root/

# =============================================================================
# BACKUPS
# =============================================================================
*.bak
*.swp
*~

# =============================================================================
# SISTEMA OPERATIVO
# =============================================================================
.DS_Store
Thumbs.db
desktop.ini

# =============================================================================
# LOGS
# =============================================================================
logs/
*.log
npm-debug.log*

# =============================================================================
# DOCUMENTACIÓN
# =============================================================================
docs/_build/
EOF

    # =====================================================
    # ARCHIVO: pytest.ini
    # =====================================================
    cat > pytest.ini << EOF
[pytest]
DJANGO_SETTINGS_MODULE = config.settings
python_files = test_*.py *_test.py tests.py
python_classes = Test*
python_functions = test_*
addopts = 
    -v
    --tb=short
    --strict-markers
    --reuse-db
markers =
    slow: marks tests as slow (deselect with '-m "not slow"')
    integration: marks tests as integration tests
filterwarnings =
    ignore::DeprecationWarning
    ignore::PendingDeprecationWarning
EOF

    # =====================================================
    # ARCHIVO: setup.cfg
    # =====================================================
    cat > setup.cfg << 'EOF'
[flake8]
max-line-length = 88
exclude = 
    .git,
    __pycache__,
    venv,
    env,
    migrations,
    settings.py
ignore = E203, E266, E501, W503
max-complexity = 10

[isort]
profile = black
multi_line_output = 3
line_length = 88
known_django = django
known_first_party = apps
sections = FUTURE,STDLIB,DJANGO,THIRDPARTY,FIRSTPARTY,LOCALFOLDER
skip = venv,migrations

[tool:pytest]
testpaths = tests
EOF

    # =====================================================
    # ARCHIVO: README.md
    # =====================================================
    cat > README.md << EOF
# $project_name

Proyecto Django con estructura profesional.

## 🚀 Estructura del Proyecto

\`\`\`
$project_name/
├── apps/                  # Todas las aplicaciones Django
├── config/                # Configuración del proyecto
│   └── settings.py        # Configuración unificada
├── docs/                  # Documentación
├── media/                 # Archivos subidos por usuarios
├── requirements.txt       # Dependencias del proyecto
├── scripts/               # Scripts de utilidad
├── static/                # Archivos estáticos globales
├── templates/             # Templates globales
├── tests/                 # Tests globales
├── manage.py
└── venv/                  # Entorno virtual
\`\`\`

## 📦 Instalación

\`\`\`bash
# Activar entorno virtual
source venv/bin/activate

# Instalar dependencias de desarrollo
pip install -r requirements.txt

# Copiar variables de entorno
cp .env.example .env

# Crear base de datos
python manage.py migrate

# Crear superusuario
python manage.py createsuperuser

# Iniciar servidor
python manage.py runserver
\`\`\`

## 🔧 Comandos Útiles

| Comando | Descripción |
|---------|-------------|
| \`python manage.py runserver\` | Iniciar servidor de desarrollo |
| \`python manage.py migrate\` | Aplicar migraciones |
| \`python manage.py makemigrations\` | Crear migraciones |
| \`python manage.py test\` | Ejecutar tests |
| \`pytest\` | Ejecutar tests con pytest |
| \`python manage.py shell_plus\` | Shell mejorado |
| \`dj\` | Menú interactivo de comandos |

## 🏗️ Crear Aplicaciones

\`\`\`bash
# Crear app en carpeta apps/
djapp nombre_app
\`\`\`

## 📝 Configuración

El archivo `config/settings.py` es único y usa variables de entorno:

- `DEBUG=True` - Desarrollo (Debug Toolbar activado, seguridad relajada)
- `DEBUG=False` - Producción (seguridad estricta, HTTPS forzado)

Variables importantes en `.env`:
- `DJANGO_SECRET_KEY` - Clave secreta (cambiar en producción)
- `DB_NAME`, `DB_USER`, `DB_PASSWORD` - PostgreSQL
- `ALLOWED_HOSTS` - Hosts permitidos en producción

## 🛡️ Seguridad

- Nunca commitear \`.env\`
- Cambiar SECRET_KEY en producción
- Usar HTTPS en producción
EOF

    # =====================================================
    # TEMPLATES BASE
    # =====================================================
    mkdir -p templates/base
    
    cat > templates/base/base.html << 'EOF'
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>{% block title %}Mi Proyecto{% endblock %}</title>
    {% load static %}
    <link rel="stylesheet" href="{% static 'css/style.css' %}">
    {% block extra_css %}{% endblock %}
</head>
<body>
    {% include 'components/navbar.html' %}
    
    <main class="container">
        {% if messages %}
            {% for message in messages %}
                <div class="alert alert-{{ message.tags }}">
                    {{ message }}
                </div>
            {% endfor %}
        {% endif %}
        
        {% block content %}{% endblock %}
    </main>
    
    {% include 'components/footer.html' %}
    
    <script src="{% static 'js/main.js' %}"></script>
    {% block extra_js %}{% endblock %}
</body>
</html>
EOF

    cat > templates/base/home.html << 'EOF'
{% extends 'base/base.html' %}

{% block title %}Bienvenido - {{ block.super }}{% endblock %}

{% block content %}
<div class="hero">
    <h1>🚀 ¡Proyecto Django Creado!</h1>
    <p>Estructura profesional lista para usar.</p>
    
    <div class="quick-links">
        <h2>Enlaces Rápidos</h2>
        <ul>
            <li><a href="/admin/">Panel de Administración</a></li>
            <li><a href="/__debug__/">Debug Toolbar</a> (solo desarrollo)</li>
        </ul>
    </div>
    
    <div class="next-steps">
        <h2>Próximos Pasos</h2>
        <ol>
            <li>Crear apps: <code>djapp nombre_app</code></li>
            <li>Configurar base de datos en <code>.env</code></li>
            <li>Crear superusuario: <code>python manage.py createsuperuser</code></li>
            <li>Empezar a desarrollar 🎉</li>
        </ol>
    </div>
</div>
{% endblock %}
EOF

    cat > templates/components/navbar.html << 'EOF'
<nav class="navbar">
    <div class="container">
        <a href="{% url 'home' %}" class="brand">Mi Proyecto</a>
        <ul class="nav-links">
            <li><a href="{% url 'home' %}">Inicio</a></li>
            <li><a href="/admin/">Admin</a></li>
        </ul>
    </div>
</nav>
EOF

    cat > templates/components/footer.html << 'EOF'
<footer class="footer">
    <div class="container">
        <p>&copy; {% now "Y" %} Mi Proyecto. Todos los derechos reservados.</p>
    </div>
</footer>
EOF

    # =====================================================
    # CSS BASE
    # =====================================================
    cat > static/css/style.css << 'EOF'
/* =============================================================================
   ESTILOS BASE DEL PROYECTO
   ============================================================================= */

:root {
    --primary-color: #2563eb;
    --secondary-color: #1e40af;
    --success-color: #10b981;
    --warning-color: #f59e0b;
    --danger-color: #ef4444;
    --dark-color: #1f2937;
    --light-color: #f3f4f6;
    --text-color: #374151;
    --border-radius: 8px;
    --transition: all 0.3s ease;
}

* {
    margin: 0;
    padding: 0;
    box-sizing: border-box;
}

body {
    font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, 
                 'Helvetica Neue', Arial, sans-serif;
    line-height: 1.6;
    color: var(--text-color);
    background-color: #f9fafb;
}

.container {
    max-width: 1200px;
    margin: 0 auto;
    padding: 0 1rem;
}

/* =============================================================================
   NAVBAR
   ============================================================================= */
.navbar {
    background: var(--dark-color);
    color: white;
    padding: 1rem 0;
}

.navbar .container {
    display: flex;
    justify-content: space-between;
    align-items: center;
}

.brand {
    font-size: 1.5rem;
    font-weight: bold;
    color: white;
    text-decoration: none;
}

.nav-links {
    display: flex;
    list-style: none;
    gap: 1.5rem;
}

.nav-links a {
    color: white;
    text-decoration: none;
    transition: var(--transition);
}

.nav-links a:hover {
    color: var(--primary-color);
}

/* =============================================================================
   HERO
   ============================================================================= */
.hero {
    text-align: center;
    padding: 4rem 1rem;
    background: linear-gradient(135deg, var(--primary-color), var(--secondary-color));
    color: white;
    border-radius: var(--border-radius);
    margin: 2rem 0;
}

.hero h1 {
    font-size: 3rem;
    margin-bottom: 1rem;
}

.hero p {
    font-size: 1.25rem;
    margin-bottom: 2rem;
}

/* =============================================================================
   QUICK LINKS Y NEXT STEPS
   ============================================================================= */
.quick-links, .next-steps {
    background: white;
    padding: 2rem;
    border-radius: var(--border-radius);
    margin: 2rem 0;
    box-shadow: 0 1px 3px rgba(0,0,0,0.1);
}

.quick-links h2, .next-steps h2 {
    color: var(--dark-color);
    margin-bottom: 1rem;
}

.quick-links ul, .next-steps ol {
    margin-left: 1.5rem;
}

.quick-links li, .next-steps li {
    margin: 0.5rem 0;
}

.quick-links a {
    color: var(--primary-color);
    text-decoration: none;
}

.quick-links a:hover {
    text-decoration: underline;
}

code {
    background: var(--light-color);
    padding: 0.25rem 0.5rem;
    border-radius: 4px;
    font-family: 'Monaco', 'Menlo', monospace;
    font-size: 0.9em;
}

/* =============================================================================
   ALERTS
   ============================================================================= */
.alert {
    padding: 1rem;
    border-radius: var(--border-radius);
    margin-bottom: 1rem;
}

.alert-success { background: #d1fae5; color: #065f46; }
.alert-error { background: #fee2e2; color: #991b1b; }
.alert-warning { background: #fef3c7; color: #92400e; }
.alert-info { background: #dbeafe; color: #1e40af; }

/* =============================================================================
   FOOTER
   ============================================================================= */
.footer {
    background: var(--dark-color);
    color: white;
    text-align: center;
    padding: 1.5rem 0;
    margin-top: 3rem;
}

/* =============================================================================
   RESPONSIVE
   ============================================================================= */
@media (max-width: 768px) {
    .hero h1 {
        font-size: 2rem;
    }
    
    .navbar .container {
        flex-direction: column;
        gap: 1rem;
    }
}
EOF

    # =====================================================
    # JS BASE
    # =====================================================
    cat > static/js/main.js << 'EOF'
/**
 * JavaScript principal del proyecto
 */

document.addEventListener('DOMContentLoaded', function() {
    console.log('🚀 Django Project Loaded!');
    
    // Auto-hide alerts after 5 seconds
    const alerts = document.querySelectorAll('.alert');
    alerts.forEach(alert => {
        setTimeout(() => {
            alert.style.opacity = '0';
            alert.style.transition = 'opacity 0.5s ease';
            setTimeout(() => alert.remove(), 500);
        }, 5000);
    });
});
EOF

    # =====================================================
    # DIRECTORIOS PARA LOGS
    # =====================================================
    mkdir -p logs
    touch logs/.gitkeep

    # =====================================================
    # APP CORE - Configuración de django-db-logger
    # =====================================================
    mkdir -p apps/core/management/commands
    touch apps/core/__init__.py
    touch apps/core/management/__init__.py
    touch apps/core/management/commands/__init__.py

    # Archivo: apps/core/apps.py
    cat > apps/core/apps.py << 'EOF'
from django.apps import AppConfig


class CoreConfig(AppConfig):
    default_auto_field = 'django.db.models.BigAutoField'
    name = 'apps.core'
    verbose_name = 'Core'
EOF

    # Archivo: apps/core/admin.py - Admin para StatusLog
    cat > apps/core/admin.py << 'EOF'
from django.contrib import admin
from django_db_logger.models import StatusLog


@admin.register(StatusLog)
class StatusLogAdmin(admin.ModelAdmin):
    list_display = ['level', 'msg_short', 'create_datetime']
    list_filter = ['level', 'create_datetime']
    search_fields = ['msg', 'trace']
    readonly_fields = ['level', 'msg', 'trace', 'create_datetime']
    ordering = ['-create_datetime']
    date_hierarchy = 'create_datetime'

    def msg_short(self, obj):
        return obj.msg[:100] + '...' if len(obj.msg) > 100 else obj.msg
    msg_short.short_description = 'Mensaje'

    def has_add_permission(self, request):
        return False

    def has_change_permission(self, request, obj=None):
        return False
EOF

    # Archivo: apps/core/management/commands/limpiar_logs.py
    cat > apps/core/management/commands/limpiar_logs.py << 'EOF'
from django.core.management.base import BaseCommand
from django_db_logger.models import StatusLog
from django.utils import timezone
from datetime import timedelta


class Command(BaseCommand):
    help = 'Elimina logs de la base de datos anteriores a N días'

    def add_arguments(self, parser):
        parser.add_argument(
            '--dias',
            type=int,
            default=90,
            help='Número de días para retener logs (default: 90)',
        )

    def handle(self, *args, **options):
        dias = options['dias']
        fecha_limite = timezone.now() - timedelta(days=dias)
        deleted, _ = StatusLog.objects.filter(
            create_datetime__lt=fecha_limite
        ).delete()
        self.stdout.write(
            self.style.SUCCESS(f'{deleted} logs eliminados (anteriores a {dias} días)')
        )
EOF

    # Archivo: scripts/cron_limpiar_logs.sh
    cat > scripts/cron_limpiar_logs.sh << 'EOF'
#!/bin/bash
# Script para limpiar logs viejos vía cron
# Uso: 0 2 * * 0 /ruta/al/proyecto/scripts/cron_limpiar_logs.sh

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(dirname "$SCRIPT_DIR")"
VENV_PYTHON="$PROJECT_DIR/venv/bin/python"
MANAGE_PY="$PROJECT_DIR/manage.py"

# Limpiar logs de más de 90 días
$VENV_PYTHON $MANAGE_PY limpiar_logs --dias 90
EOF
    chmod +x scripts/cron_limpiar_logs.sh

    echo ""
    echo "✅ Proyecto Django creado exitosamente: $project_name"
    echo ""
    echo "📁 Estructura creada:"
    echo "   $project_name/"
    echo "   ├── apps/              ← Tus apps van aquí (usa: djapp nombre_app)"
    echo "   ├── config/            ← Configuración del proyecto"
    echo "   │   └── settings.py    ← Configuración unificada (DEBUG por env)"
    echo "   ├── templates/         ← Templates globales"
    echo "   ├── static/            ← CSS, JS, imágenes globales"
    echo "   ├── requirements.txt   ← Dependencias del proyecto"
    echo "   ├── docs/              ← Documentación"
    echo "   └── tests/             ← Tests globales"
    echo ""
    echo "🚀 Comandos para empezar:"
    echo "   cd $project_name"
    echo "   source venv/bin/activate"
    echo "   python manage.py migrate"
    echo "   python manage.py createsuperuser"
    echo "   python manage.py runserver"
    echo ""
    echo "📖 Comandos útiles:"
    echo "   djapp nombre_app       ← Crear nueva app en apps/"
    echo "   dj                     ← Menú interactivo de comandos"
    echo ""
    echo "🐘 PostgreSQL configurado:"
    echo "   Edita .env con tus credenciales de PostgreSQL"
    echo "   Por defecto: DB_NAME=$project_name, DB_USER=postgres"
    echo ""
    echo "📝 Logging en base de datos (django-db-logger):"
    echo "   - Logs visibles en Django Admin"
    echo "   - python manage.py limpiar_logs --dias 90"
    echo "   - Configurar cron: scripts/cron_limpiar_logs.sh"
    echo ""
}

# =============================================================================
# DJAPP - Crear aplicación Django en carpeta apps/
# =============================================================================
# Uso: djapp nombre_app [nombre_proyecto]
# Crea una app Django en apps/nombre_app con estructura profesional
# =============================================================================
djapp() {
    local app_name="$1"
    local project_root="${2:-$PWD}"
    
    if [[ -z "$app_name" ]]; then
        echo "❌ Uso: djapp <nombre_app> [ruta_proyecto]"
        echo "   Ejemplo: djapp users"
        echo "   Ejemplo: djapp users /path/to/project"
        return 1
    fi
    
    # Validar nombre
    if [[ ! "$app_name" =~ ^[a-z][a-z0-9_]*$ ]]; then
        echo "❌ Nombre inválido. Usar solo minúsculas, números y guiones bajos."
        echo "   Debe empezar con letra."
        return 1
    fi
    
    # Buscar directorio apps/
    local apps_dir=""
    if [[ -d "$project_root/apps" ]]; then
        apps_dir="$project_root/apps"
    elif [[ -d "$project_root/$app_name/apps" ]]; then
        apps_dir="$project_root/$app_name/apps"
    else
        # Buscar recursivamente
        apps_dir=$(find "$project_root" -maxdepth 3 -type d -name "apps" 2>/dev/null | head -1)
    fi
    
    if [[ -z "$apps_dir" ]]; then
        echo "❌ No se encontró directorio apps/"
        echo "   Asegúrate de estar en un proyecto Django creado con djstart"
        return 1
    fi
    
    local app_path="$apps_dir/$app_name"
    
    if [[ -d "$app_path" ]]; then
        echo "❌ La app '$app_name' ya existe en $app_path"
        return 1
    fi
    
    echo "📦 Creando aplicación Django: $app_name"
    
    # Crear directorio de la app
    mkdir -p "$app_path"
    cd "$apps_dir"
    
    # Crear app usando manage.py
    if [[ -f "$project_root/manage.py" ]]; then
        python "$project_root/manage.py" startapp "$app_name" "$app_path"
    elif [[ -f "$project_root/$app_name/manage.py" ]]; then
        python "$project_root/$app_name/manage.py" startapp "$app_name" "$app_path"
    else
        # Buscar manage.py
        local manage_py=$(find "$project_root" -maxdepth 3 -name "manage.py" -type f 2>/dev/null | head -1)
        if [[ -n "$manage_py" ]]; then
            python "$manage_py" startapp "$app_name" "$app_path"
        else
            echo "❌ No se encontró manage.py"
            return 1
        fi
    fi
    
    # Crear estructura adicional dentro de la app
    # Nota: templates y static van en la raíz del proyecto, no en cada app
    mkdir -p "$app_path/templatetags"
    mkdir -p "$app_path/tests"
    
    # Crear archivos adicionales
    touch "$app_path/templatetags/__init__.py"
    touch "$app_path/tests/__init__.py"
    
    # Crear urls.py de la app
    cat > "$app_path/urls.py" << EOF
"""
URL configuration for $app_name app.
"""
from django.urls import path
from . import views

app_name = '$app_name'

urlpatterns = [
    # path('', views.IndexView.as_view(), name='index'),
]
EOF

    # Crear forms.py
    cat > "$app_path/forms.py" << 'EOF'
"""
Forms for app.
"""
from django import forms

# Create your forms here.
EOF

    # Crear signals.py
    cat > "$app_path/signals.py" << 'EOF'
"""
Signals for app.
"""
from django.db.models.signals import post_save, post_delete
from django.dispatch import receiver

# Create your signals here.
EOF

    # Actualizar apps.py
    cat > "$app_path/apps.py" << EOF
"""
App configuration for $app_name.
"""
from django.apps import AppConfig


class $(echo "$app_name" | sed -r 's/(^|_)([a-z])/\U\2/g')Config(AppConfig):
    default_auto_field = 'django.db.models.BigAutoField'
    name = 'apps.$app_name'
    verbose_name = '$(echo "$app_name" | sed 's/_/ /g' | sed 's/.*/\u&/')'

    def ready(self):
        import apps.$app_name.signals
EOF

    # Crear estructura de tests
    cat > "$app_path/tests/test_models.py" << 'EOF'
"""
Tests for models.
"""
from django.test import TestCase

# Create your model tests here.
EOF

    cat > "$app_path/tests/test_views.py" << 'EOF'
"""
Tests for views.
"""
from django.test import TestCase, Client
from django.urls import reverse

# Create your view tests here.
EOF

    cat > "$app_path/tests/test_forms.py" << 'EOF'
"""
Tests for forms.
"""
from django.test import TestCase

# Create your form tests here.
EOF

    # Eliminar tests.py original (ya tenemos carpeta tests/)
    rm -f "$app_path/tests.py"
    
    echo ""
    echo "✅ Aplicación '$app_name' creada exitosamente"
    echo ""
    echo "📁 Estructura creada:"
    echo "   apps/$app_name/"
    echo "   ├── migrations/"
    echo "   ├── templatetags/      ← Custom template tags"
    echo "   └── tests/             ← Tests organizados"
    echo "       ├── test_models.py"
    echo "       ├── test_views.py"
    echo "       └── test_forms.py"
    echo ""
    echo "💡 Templates y archivos estáticos van en la raíz del proyecto:"
    echo "   - templates/$app_name/     ← Crear manualmente si es necesario"
    echo "   - static/$app_name/        ← Crear manualmente si es necesario"
    echo ""
    echo "📋 Para activar la app, agrega a INSTALLED_APPS:"
    echo "   'apps.$app_name',"
    echo ""
    echo "🔗 Para agregar URLs, en config/urls.py:"
    echo "   path('$app_name/', include('apps.$app_name.urls')),"
    echo ""
    
    # Preguntar si desea abrir el archivo admin.py para editar
    echo "💡 Archivos creados:"
    echo "   - models.py, views.py, forms.py, signals.py"
    echo "   - urls.py (configurado con app_name)"
    echo "   - apps.py (actualizado con signals)"
    echo ""
}

# Django Command Manager
# Uso: dj [comando] o simplemente dj para menú interactivo
unalias dj 2>/dev/null
dj() {
    # Si se pasa argumento, ejecutar directamente
    if [[ $# -gt 0 ]]; then
        python manage.py "$@"
        return 0
    fi

    local COMANDOS=(
        "[PROYECTO] startproject         | 🚀 Crear nuevo proyecto Django (estructura profesional)" \
        "[PROYECTO] startapp             | 📦 Crear app en carpeta apps/" \
        "" \
        "runserver              | Iniciar servidor de desarrollo" \
        "migrate                | Aplicar migraciones a la base de datos" \
        "makemigrations         | Crear nuevas migraciones" \
        "shell                  | Abrir shell interactivo de Django" \
        "shell_plus             | Shell mejorado (django-extensions)" \
        "test                   | Ejecutar tests del proyecto" \
        "check                  | Verificar errores del proyecto" \
        "dbshell                | Abrir shell de la base de datos" \
        "startapp               | Crear nueva aplicación Django (básico)" \
        "createsuperuser        | Crear superusuario administrador" \
        "collectstatic          | Recolectar archivos estáticos" \
        "showmigrations         | Mostrar estado de migraciones" \
        "runserver_plus         | Servidor mejorado (django-extensions)" \
        "dumpdata               | Exportar datos a JSON" \
        "loaddata               | Cargar datos desde JSON" \
        "flush                  | Limpiar base de datos" \
        "changepassword         | Cambiar password de usuario" \
        "graph_models_simple    | Diagrama simple de modelos (PNG)" \
        "graph_models_full      | Diagrama completo con relaciones (PNG)" \
        "graph_models_dot       | Exportar diagrama como DOT (editable)" \
        "show_urls              | Mostrar URLs registradas" \
        "reset_db               | Resetear base de datos"
    )

    local seleccion=$(printf '%s\n' "${COMANDOS[@]}" | fzf --height=60% --border --prompt="Django > ")

    if [[ -n "$seleccion" ]]; then
        local accion=$(echo "$seleccion" | cut -d'|' -f1 | sed 's/[[:space:]]*$//')

        case "$accion" in
            "graph_models_simple")
                echo "📊 Generando diagrama simple de modelos..."
                # Verificar si graph_models está disponible
                if ! python manage.py help 2>&1 | grep -q graph_models; then
                    echo "❌ El comando 'graph_models' no está disponible"
                    echo ""
                    echo "📦 Instalando django-extensions..."
                    pip install django-extensions
                    echo ""
                    _dj_enable_extensions
                    if [[ $? -ne 0 ]]; then
                        echo "⚠️  No se pudo configurar automáticamente."
                        echo "   Agrega manualmente 'django_extensions' a INSTALLED_APPS"
                        return 0
                    fi
                    echo ""
                    echo "🔄 Ejecutando nuevamente..."
                fi
                # Verificar/instalar pygraphviz
                if ! python -c "import pygraphviz" 2>/dev/null; then
                    echo "📦 Instalando pygraphviz..."
                    pip install pygraphviz 2>/dev/null || pip install graphviz
                fi
                mkdir -p diagrams
                local fecha=$(date +%Y%m%d_%H%M%S)
                local output="diagrams/models_simple_${fecha}.png"
                # Intentar con pygraphviz, si falla usar --dot y convertir
                if ! python manage.py graph_models -a -o "$output" --group-models 2>/dev/null; then
                    echo "⚠️  pygraphviz no disponible, generando DOT y convirtiendo..."
                    python manage.py graph_models -a --dot --group-models > "diagrams/models_simple_${fecha}.dot"
                    if command -v dot &> /dev/null; then
                        dot -Tpng "diagrams/models_simple_${fecha}.dot" -o "$output"
                        echo "✅ Diagrama guardado: $output"
                        rm "diagrams/models_simple_${fecha}.dot"
                    else
                        echo "✅ Archivo DOT guardado: diagrams/models_simple_${fecha}.dot"
                        echo "💡 Instala graphviz: sudo pacman -S graphviz"
                        echo "   Luego convierte: dot -Tpng diagrams/models_simple_${fecha}.dot -o $output"
                    fi
                else
                    echo "✅ Diagrama guardado: $output"
                fi
                ;;
            "graph_models_full")
                echo "📊 Generando diagrama completo con herencia..."
                # Verificar si graph_models está disponible
                if ! python manage.py help 2>&1 | grep -q graph_models; then
                    echo "❌ El comando 'graph_models' no está disponible"
                    echo ""
                    echo "📦 Instalando django-extensions..."
                    pip install django-extensions
                    echo ""
                    _dj_enable_extensions
                    if [[ $? -ne 0 ]]; then
                        echo "⚠️  No se pudo configurar automáticamente."
                        echo "   Agrega manualmente 'django_extensions' a INSTALLED_APPS"
                        return 0
                    fi
                    echo ""
                    echo "🔄 Ejecutando nuevamente..."
                fi
                # Verificar/instalar pygraphviz
                if ! python -c "import pygraphviz" 2>/dev/null; then
                    echo "📦 Instalando pygraphviz..."
                    pip install pygraphviz 2>/dev/null || pip install graphviz
                fi
                mkdir -p diagrams
                local fecha=$(date +%Y%m%d_%H%M%S)
                local output="diagrams/models_full_${fecha}.png"
                # Intentar con pygraphviz, si falla usar --dot y convertir
                if ! python manage.py graph_models -a -o "$output" \
                    --group-models --inheritance \
                    --hide-edge-labels --arrow-shape=normal 2>/dev/null; then
                    echo "⚠️  pygraphviz no disponible, generando DOT y convirtiendo..."
                    python manage.py graph_models -a --dot \
                        --group-models --inheritance \
                        --hide-edge-labels --arrow-shape=normal \
                        > "diagrams/models_full_${fecha}.dot"
                    if command -v dot &> /dev/null; then
                        dot -Tpng "diagrams/models_full_${fecha}.dot" -o "$output"
                        echo "✅ Diagrama guardado: $output"
                        rm "diagrams/models_full_${fecha}.dot"
                    else
                        echo "✅ Archivo DOT guardado: diagrams/models_full_${fecha}.dot"
                        echo "💡 Instala graphviz: sudo pacman -S graphviz"
                        echo "   Luego convierte: dot -Tpng diagrams/models_full_${fecha}.dot -o $output"
                    fi
                else
                    echo "✅ Diagrama guardado: $output"
                fi
                ;;
            "graph_models_dot")
                echo "📄 Generando archivo DOT editable..."
                # Verificar si graph_models está disponible
                if ! python manage.py help 2>/dev/null | grep -q graph_models; then
                    echo "❌ El comando 'graph_models' no está disponible"
                    echo ""
                    echo "📦 Instalando django-extensions..."
                    pip install django-extensions
                    echo ""
                    _dj_enable_extensions
                    if [[ $? -ne 0 ]]; then
                        echo "⚠️  No se pudo configurar automáticamente."
                        echo "   Agrega manualmente 'django_extensions' a INSTALLED_APPS"
                        return 0
                    fi
                    echo ""
                    echo "🔄 Ejecutando nuevamente..."
                fi
                mkdir -p diagrams
                local fecha=$(date +%Y%m%d_%H%M%S)
                local output="diagrams/models_source_${fecha}.dot"
                python manage.py graph_models -a --dot --group-models --inheritance > "$output"
                if [[ -f "$output" ]]; then
                    echo "✅ Archivo DOT guardado: $output"
                    if command -v dot &> /dev/null; then
                        dot -Tpng "$output" -o "diagrams/models_${fecha}.png"
                        echo "✅ PNG convertido: diagrams/models_${fecha}.png"
                    else
                        echo "💡 Para convertir a PNG instala graphviz: sudo pacman -S graphviz"
                    fi
                else
                    echo "❌ Error al generar el archivo DOT"
                fi
                ;;
            "[PROYECTO] startproject")
                echo ""
                echo "🚀 Crear nuevo proyecto Django"
                echo ""
                echo -n "Nombre del proyecto: "
                read -r project_name
                if [[ -n "$project_name" ]]; then
                    djstart "$project_name"
                else
                    echo "❌ Debes ingresar un nombre para el proyecto"
                fi
                ;;
            "[PROYECTO] startapp")
                echo ""
                echo "📦 Crear nueva aplicación Django en apps/"
                echo ""
                echo -n "Nombre de la app: "
                read -r app_name
                if [[ -n "$app_name" ]]; then
                    djapp "$app_name"
                else
                    echo "❌ Debes ingresar un nombre para la app"
                fi
                ;;
            *)
                echo "Ejecutando: python manage.py $accion"
                python manage.py $accion
                ;;
        esac
    fi
}

# Virtual Environment Manager
# Uso: vv para menú interactivo
unalias vv 2>/dev/null
vv() {
    local COMANDOS=(
        "venv              | Crear entorno virtual" \
        "activate          | Activar entorno virtual" \
        "deactivate        | Desactivar entorno virtual" \
        "rm                | Eliminar entorno virtual" \
        "install           | Instalar desde requirements.txt" \
        "freeze            | Guardar a requirements.txt" \
        "upgrade           | Actualizar pip" \
        "list              | Listar paquetes instalados" \
        "outdated          | Ver paquetes desactualizados"
    )

    local seleccion=$(printf '%s\n' "${COMANDOS[@]}" | fzf --height=50% --border --prompt="Venv > ")

    if [[ -z "$seleccion" ]]; then
        return 0
    fi

    local accion=$(echo "$seleccion" | cut -d'|' -f1 | sed 's/[[:space:]]*$//')

    case "$accion" in
        "venv")
            if [[ -d "venv" ]]; then
                echo "⚠️  El entorno 'venv' ya existe. ¿Eliminar y recrear? (s/N)"
                read -r resp
                if [[ "$resp" =~ ^[Ss]$ ]]; then
                    rm -rf venv && python -m venv venv
                fi
            else
                python -m venv venv
            fi
            echo "✅ Entorno creado. Activa con: source venv/bin/activate"
            ;;
        "activate")
            if [[ -f "venv/bin/activate" ]]; then
                source venv/bin/activate
                echo "✅ Entorno activado: $(which python)"
            else
                echo "❌ No se encontró venv/bin/activate"
            fi
            ;;
        "deactivate")
            deactivate 2>/dev/null && echo "✅ Entorno desactivado" || echo "❌ No hay entorno activo"
            ;;
        "rm")
            echo "⚠️  ¿Eliminar entorno virtual? (s/N)"
            read -r resp
            if [[ "$resp" =~ ^[Ss]$ ]]; then
                rm -rf venv && echo "✅ Entorno eliminado"
            fi
            ;;
        "install")
            if [[ -f "requirements.txt" ]]; then
                pip install -r requirements.txt
                echo "✅ Dependencias instaladas"
            else
                echo "❌ No se encontró requirements.txt"
            fi
            ;;
        "freeze")
            pip freeze > requirements.txt && echo "✅ Guardado en requirements.txt"
            ;;
        "upgrade")
            pip install --upgrade pip
            ;;
        "list")
            pip list
            ;;
        "outdated")
            pip list --outdated
            ;;
    esac
}
