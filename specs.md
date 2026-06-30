Quiero que construyas un proyecto llamado ShutdownAgent.

Objetivo:
Crear un pequeño servicio local en Python que corra en Windows como servicio usando NSSM y exponga un API HTTP para ejecutar acciones controladas sobre la máquina.

Stack:
- Python 3.10.11
- FastAPI
- Uvicorn
- Pydantic
- Logging estándar de Python
- Configuración por archivo .env

Requerimientos:

1. API HTTP
Crear estos endpoints:

GET /health
- Retorna estado del servicio
- Ejemplo:
{
  "status": "ok",
  "service": "ShutdownAgent"
}

POST /shutdown
- Recibe JSON:
{
  "token": "..."
}
- Valida token configurado en .env
- Si es válido:
  - Programa apagado de Windows usando:
    shutdown /s /t 10
  - Responde:
{
  "status": "shutdown_scheduled",
  "delay_seconds": 10
}

POST /restart
- Igual que shutdown pero ejecuta:
  shutdown /r /t 10


POST /cancel
- Cancela un apagado pendiente:
  shutdown /a


POST /command
Crear un endpoint opcional para ejecutar comandos locales controlados.

Recibe:
{
  "token": "...",
  "command": "..."
}

Debe:
- Validar token
- Ejecutar comando con subprocess
- Capturar stdout/stderr
- Registrar logs
- Tener timeout configurable

2. Seguridad

Implementar:
- Token obligatorio desde .env
- Escuchar únicamente en localhost:
  127.0.0.1
- Nunca exponer a la red
- Manejar errores correctamente
- No ejecutar comandos sin autenticación


3. Estructura del proyecto

Crear:

ShutdownAgent/
│
├── app/
│   ├── main.py
│   ├── config.py
│   ├── security.py
│   ├── executor.py
│   └── logger.py
│
├── scripts/
│   ├── install_service.ps1
│   ├── uninstall_service.ps1
│   └── run_dev.ps1
│
├── logs/
│
├── requirements.txt
├── .env.example
├── README.md
└── install.bat


4. Instalación NSSM

Crear scripts para:

- Descargar NSSM si no existe
- Instalar el servicio:

Nombre:
ShutdownAgent

Configuración:
Application:
python.exe

Arguments:
-m uvicorn app.main:app --host 127.0.0.1 --port 8765

Startup:
Automatic

Configurar:
- reinicio automático si falla
- logs
- directorio de trabajo


5. Logging

Guardar logs:

logs/shutdown-agent.log

Registrar:
- inicio del servicio
- requests recibidas
- comandos ejecutados
- errores


6. README

Documentar:

Instalación:

1.
pip install -r requirements.txt

2.
copiar .env.example a .env

3.
configurar:

TOKEN=xxxxx

4.
ejecutar:

install.bat


Pruebas:

curl http://localhost:8765/health

curl POST /shutdown


7. Calidad

Agregar:
- type hints
- manejo de excepciones
- código limpio
- comentarios donde sea necesario

El resultado debe ser un proyecto listo para copiar a Windows, instalar con NSSM y dejar corriendo como servicio.
