#!/bin/bash
# init_django.sh
# uv 기반 Django 프로젝트 초기 세팅 스크립트
# 실행: bash init_django.sh

PROJECT_NAME="django_mini_project"
APP_NAME="accounts"

echo "=== 1️⃣ 프로젝트 디렉터리 생성 ==="
mkdir -p $PROJECT_NAME/{config/settings,apps/$APP_NAME/tests,scripts,tests}
touch $PROJECT_NAME/config/__init__.py
touch $PROJECT_NAME/config/settings/__init__.py
touch $PROJECT_NAME/apps/$APP_NAME/__init__.py
touch $PROJECT_NAME/apps/$APP_NAME/tests/__init__.py

echo "=== 2️⃣ uv 가상환경 및 Django 설치 ==="
uv add django --dev
uv add djangorestframework --dev
uv add drf-spectacular --dev
uv add ruff --dev

echo "=== 3️⃣ settings 파일 생성 ==="
cat > $PROJECT_NAME/config/settings/base.py << EOL
from pathlib import Path
import os
from decouple import config

BASE_DIR = Path(__file__).resolve().parent.parent.parent

INSTALLED_APPS = [
    'django.contrib.admin',
    'django.contrib.auth',
    'django.contrib.contenttypes',
    'django.contrib.sessions',
    'django.contrib.messages',
    'django.contrib.staticfiles',
    'rest_framework',
    '$APP_NAME',
]

MIDDLEWARE = [
    'django.middleware.security.SecurityMiddleware',
    'django.contrib.sessions.middleware.SessionMiddleware',
    'django.middleware.common.CommonMiddleware',
    'django.middleware.csrf.CsrfViewMiddleware',
    'django.contrib.auth.middleware.AuthenticationMiddleware',
    'django.contrib.messages.middleware.MessageMiddleware',
    'django.middleware.clickjacking.XFrameOptionsMiddleware',
]

ROOT_URLCONF = 'config.urls'
WSGI_APPLICATION = 'config.wsgi.application'

DATABASES = {
    'default': {
        'ENGINE': 'django.db.backends.sqlite3',
        'NAME': BASE_DIR / 'db.sqlite3',
    }
}

LANGUAGE_CODE = 'en-us'
TIME_ZONE = 'Asia/Seoul'
USE_I18N = True
USE_TZ = True

STATIC_URL = '/static/'
EOL

cat > $PROJECT_NAME/config/settings/dev.py << EOL
from .base import *

DEBUG = True
ALLOWED_HOSTS = []
EOL

cat > $PROJECT_NAME/config/settings/prod.py << EOL
from .base import *

DEBUG = False
ALLOWED_HOSTS = ['yourdomain.com']
EOL

echo "=== 4️⃣ config/urls.py 생성 (DRF Spectacular 포함) ==="
cat > $PROJECT_NAME/config/urls.py << EOL
from django.contrib import admin
from django.urls import path, include
from drf_spectacular.views import SpectacularAPIView, SpectacularSwaggerView

urlpatterns = [
    path('admin/', admin.site.urls),
    path('api/', include('$APP_NAME.urls')),
    path('api/schema/', SpectacularAPIView.as_view(), name='schema'),
    path('api/docs/', SpectacularSwaggerView.as_view(url_name='schema'), name='swagger-ui'),
]
EOL

echo "=== 5️⃣ apps/$APP_NAME 기본 파일 생성 ==="
for file in models.py views.py serializers.py services.py repositories.py urls.py; do
    touch $PROJECT_NAME/apps/$APP_NAME/$file
done

echo "=== 6️⃣ .env 파일 생성 ==="
touch $PROJECT_NAME/.env
touch $PROJECT_NAME/.env.dev

echo "=== 7️⃣ scripts/run.sh 생성 ==="
cat > $PROJECT_NAME/scripts/run.sh << EOL
#!/bin/bash
export DJANGO_SETTINGS_MODULE=config.settings.dev
python manage.py runserver
EOL
chmod +x $PROJECT_NAME/scripts/run.sh

echo "=== 8️⃣ ruff 기본 설정 pyproject.toml 추가 ==="
cat >> $PROJECT_NAME/pyproject.toml << EOL

[tool.ruff]
line-length = 88
select = ["E", "F", "W"]
EOL

echo "✅ 초기 세팅 완료!"
echo "cd $PROJECT_NAME && bash scripts/run.sh 로 개발 서버 실행 가능"
