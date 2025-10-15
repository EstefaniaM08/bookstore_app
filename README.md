
# Bookstore (Docker)

## Requisitos
- **Docker Desktop** (Windows) con WSL2 Integration habilitada para tu distro.
- Archivo `.env` en la raíz (puedes copiar `.env.example`).

## Pasos
```powershell
# dentro de la carpeta del proyecto
Copy-Item .env.example .env   # edita si hace falta
docker compose up --build
```

Abre: http://localhost:5000/

## Problemas comunes
- **Cannot connect to Docker daemon**: abre Docker Desktop y activa WSL Integration.
- **No muestra imágenes**: verifica S3_REGION correcta (us-east-2) y acceso público o usa URLs prefirmadas.
- **DB conexión**: abre puerto 3306 en el Security Group de RDS para tu IP o usa VPN.
