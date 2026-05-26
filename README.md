# ClosetAI — Tu closet virtual con inteligencia artificial

## Estructura del proyecto

```
closet-ai/
├── backend/          FastAPI + Python (API y logica de IA)
├── app/              React Native + Expo (app movil)
└── supabase/         Schema de base de datos
```

## Configuracion inicial (solo la primera vez)

### 1. Supabase
1. Ve a supabase.com y crea un proyecto nuevo
2. En el SQL Editor, copia y pega el contenido de `supabase/schema.sql` y ejecutalo
3. Ve a Settings > API y copia:
   - Project URL
   - service_role key (para el backend)
   - anon key (para la app)

### 2. Anthropic
1. Ve a console.anthropic.com
2. Crea un API key

### 3. Backend
```bash
cd backend
cp .env.example .env
# Edita .env con tus keys de Supabase y Anthropic

python3 -m venv venv
source venv/bin/activate
pip install -r requirements.txt

uvicorn main:app --reload
# El backend corre en http://localhost:8000
# Documentacion: http://localhost:8000/docs
```

### 4. App movil
```bash
cd app
# Edita src/services/auth.ts con tu SUPABASE_URL y SUPABASE_ANON_KEY

npm install
npx expo start
# Escanea el QR con tu iPhone (app Expo Go)
```

## Tecnologias

| Que | Como |
|-----|------|
| App movil | React Native + Expo |
| Backend | FastAPI (Python) |
| Base de datos | Supabase (PostgreSQL) |
| Autenticacion | Supabase Auth |
| Almacenamiento de fotos | Supabase Storage |
| Inteligencia artificial | Claude API (Anthropic) |

## Funcionalidades

- Subir fotos de prendas y organizarlas por categoria
- Ver tu closet en grid visual
- La IA analiza cada prenda y sugiere con que combinarla
- Generar outfits completos con IA segun la ocasion
- Chat con estilista IA personal (especializado en estilo baggy/urbano)
- Guardar tus outfits favoritos
