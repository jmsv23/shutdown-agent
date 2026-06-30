from fastapi import FastAPI, HTTPException
from pydantic import BaseModel

from app.config import settings
from app.executor import run_custom_command, run_system_command
from app.logger import logger
from app.security import validate_token_from_body

app = FastAPI(title="ShutdownAgent", version="1.0.0")


class TokenRequest(BaseModel):
    token: str


class CommandRequest(BaseModel):
    token: str
    command: str


@app.on_event("startup")
async def startup_event() -> None:
    logger.info("ShutdownAgent starting on %s:%d", settings.HOST, settings.PORT)
    if not settings.TOKEN:
        logger.warning("TOKEN is not configured in .env - endpoints will reject all requests")


@app.get("/health")
async def health() -> dict[str, str]:
    logger.debug("Health check requested")
    return {"status": "ok", "service": "ShutdownAgent"}


@app.post("/shutdown")
async def shutdown(request: TokenRequest) -> dict[str, object]:
    validate_token_from_body(request.token)
    logger.info("Shutdown requested")
    try:
        run_system_command(f"shutdown /s /t {settings.SHUTDOWN_DELAY}")
        return {"status": "shutdown_scheduled", "delay_seconds": settings.SHUTDOWN_DELAY}
    except Exception as e:
        logger.error("Failed to schedule shutdown: %s", str(e))
        raise HTTPException(status_code=500, detail="Failed to schedule shutdown")


@app.post("/restart")
async def restart(request: TokenRequest) -> dict[str, object]:
    validate_token_from_body(request.token)
    logger.info("Restart requested")
    try:
        run_system_command(f"shutdown /r /t {settings.SHUTDOWN_DELAY}")
        return {"status": "restart_scheduled", "delay_seconds": settings.SHUTDOWN_DELAY}
    except Exception as e:
        logger.error("Failed to schedule restart: %s", str(e))
        raise HTTPException(status_code=500, detail="Failed to schedule restart")


@app.post("/cancel")
async def cancel(request: TokenRequest) -> dict[str, str]:
    validate_token_from_body(request.token)
    logger.info("Cancel shutdown requested")
    try:
        run_system_command("shutdown /a")
        return {"status": "shutdown_cancelled"}
    except Exception as e:
        logger.error("Failed to cancel shutdown: %s", str(e))
        raise HTTPException(status_code=500, detail="Failed to cancel shutdown")


@app.post("/command")
async def command(request: CommandRequest) -> dict[str, object]:
    validate_token_from_body(request.token)
    logger.info("Custom command requested: %s", request.command)
    try:
        result = run_custom_command(request.command)
        return {
            "status": "completed",
            "return_code": result.return_code,
            "stdout": result.stdout,
            "stderr": result.stderr,
        }
    except Exception as e:
        logger.error("Custom command failed: %s", str(e))
        raise HTTPException(status_code=500, detail=f"Command failed: {str(e)}")
