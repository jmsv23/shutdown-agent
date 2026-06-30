# ShutdownAgent

Servicio local en Python que expone un API HTTP para ejecutar acciones controladas sobre la máquina Windows (apagar, reiniciar, cancelar, ejecutar comandos).

## Características

- API REST con FastAPI
- Autenticación por token
- Escucha solo en localhost (seguro por defecto)
- Instalación como tarea programada de Windows
- Logging con rotación de archivos
- Ejecución de comandos personalizados con timeout

## Requisitos

- Windows 10/11
- Python 3.10+

## Instalación

### 1. Clona o descarga este repositorio

```bash
git clone https://github.com/TU_USUARIO/shutdown-agent.git
cd shutdown-agent
```

### 2. Instala dependencias

```bash
pip install -r requirements.txt
```

### 3. Configura el entorno

```bash
copy .env.example .env
```

Edita `.env` y configura tu token:

```env
TOKEN=tu-token-secreto-aqui
```

### 4. Elige el modo de ejecución

#### Opción A: Task Scheduler (recomendado para producción)

Se ejecuta automáticamente al iniciar Windows:

```powershell
powershell -ExecutionPolicy Bypass -File scripts\install_task.ps1
```

Iniciar manualmente:

```powershell
Start-ScheduledTask -TaskName "ShutdownAgent"
```

Verificar estado:

```powershell
Get-ScheduledTask -TaskName "ShutdownAgent"
```

#### Opción B: Modo manual (para desarrollo/pruebas)

```powershell
powershell -ExecutionPolicy Bypass -File scripts\run_dev.ps1
```

O directamente:

```bash
python -m uvicorn app.main:app --host 127.0.0.1 --port 8765
```

## Configuración

Edita el archivo `.env`:

| Variable | Descripción | Default |
|----------|-------------|---------|
| `TOKEN` | Token de autenticación (obligatorio) | - |
| `HOST` | IP de escucha | `127.0.0.1` |
| `PORT` | Puerto HTTP | `8765` |
| `SHUTDOWN_DELAY` | Segundos antes de apagar/reiniciar | `10` |
| `COMMAND_TIMEOUT` | Timeout para comandos personalizados | `30` |

## Uso

### Verificar estado

```bash
curl http://localhost:8765/health
```

Respuesta:
```json
{"status": "ok", "service": "ShutdownAgent"}
```

### Programar apagado

```bash
curl -X POST http://localhost:8765/shutdown ^
  -H "Content-Type: application/json" ^
  -d "{\"token\": \"tu-token-secreto-aqui\"}"
```

Respuesta:
```json
{"status": "shutdown_scheduled", "delay_seconds": 10}
```

### Programar reinicio

```bash
curl -X POST http://localhost:8765/restart ^
  -H "Content-Type: application/json" ^
  -d "{\"token\": \"tu-token-secreto-aqui\"}"
```

### Cancelar apagado/reinicio

Tienes `SHUTDOWN_DELAY` segundos para cancelar:

```bash
curl -X POST http://localhost:8765/cancel ^
  -H "Content-Type: application/json" ^
  -d "{\"token\": \"tu-token-secreto-aqui\"}"
```

### Ejecutar comando personalizado

```bash
curl -X POST http://localhost:8765/command ^
  -H "Content-Type: application/json" ^
  -d "{\"token\": \"tu-token-secreto-aqui\", \"command\": \"whoami\"}"
```

Respuesta:
```json
{
  "status": "completed",
  "return_code": 0,
  "stdout": "desktop-pc\\user",
  "stderr": ""
}
```

### Usando PowerShell

```powershell
# Health check
Invoke-RestMethod -Uri http://localhost:8765/health

# Shutdown
Invoke-RestMethod -Uri http://localhost:8765/shutdown -Method POST -ContentType "application/json" -Body '{"token": "tu-token"}'

# Cancel
Invoke-RestMethod -Uri http://localhost:8765/cancel -Method POST -ContentType "application/json" -Body '{"token": "tu-token"}'
```

## Endpoints

| Método | Ruta | Descripción | Autenticación |
|--------|------|-------------|---------------|
| GET | `/health` | Verificar estado | No |
| POST | `/shutdown` | Programar apagado | Token |
| POST | `/restart` | Programar reinicio | Token |
| POST | `/cancel` | Cancelar operación pendiente | Token |
| POST | `/command` | Ejecutar comando | Token |

## Desinstalación

### Si usaste Task Scheduler:

```powershell
powershell -ExecutionPolicy Bypass -File scripts\uninstall_task.ps1
```

O manualmente:

```powershell
Unregister-ScheduledTask -TaskName "ShutdownAgent" -Confirm:$false
```

## Logs

Los logs se guardan en `logs/shutdown-agent.log` con rotación automática (5MB por archivo, 3 archivos máximo).

Incluye:
- Inicio del servicio
- Requests recibidas
- Comandos ejecutados
- Errores y excepciones

## Seguridad

- **Solo localhost**: El servicio escucha en `127.0.0.1`, no accesible desde la red
- **Token obligatorio**: Todos los endpoints sensibles requieren autenticación
- **No exponer**: Nunca cambies `HOST` a `0.0.0.0` en producción
- **Logs**: Revisa los logs periódicamente para detectar accesos no autorizados

## Troubleshooting

**El servicio no inicia (Task Scheduler):**
```powershell
Get-ScheduledTask -TaskName "ShutdownAgent"
Get-ScheduledTaskInfo -TaskName "ShutdownAgent"
```

**Error de token:**
- Verifica que `.env` existe y tiene `TOKEN` configurado
- Reinicia el servicio después de cambiar el token

**Puerto en uso:**
- Cambia `PORT` en `.env`
- Reinicia el servicio

**Ver logs en tiempo real:**
```powershell
Get-Content logs\shutdown-agent.log -Wait
```

## Estructura del proyecto

```
shutdown-agent/
├── app/
│   ├── main.py          # FastAPI app y endpoints
│   ├── config.py        # Configuración desde .env
│   ├── security.py      # Validación de token
│   ├── executor.py      # Ejecución de comandos
│   └── logger.py        # Configuración de logging
├── scripts/
│   ├── install_task.ps1     # Instalación Task Scheduler
│   ├── uninstall_task.ps1   # Desinstalación
│   └── run_dev.ps1          # Modo desarrollo
├── logs/                    # Directorio de logs
├── requirements.txt
├── .env.example
├── .gitignore
├── LICENSE
└── README.md
```

## Licencia

MIT License - ver archivo [LICENSE](LICENSE) para más detalles.
