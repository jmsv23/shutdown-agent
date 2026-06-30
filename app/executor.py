import subprocess
from dataclasses import dataclass

from app.config import settings
from app.logger import logger


@dataclass
class CommandResult:
    stdout: str
    stderr: str
    return_code: int


def run_system_command(command: str) -> CommandResult:
    logger.info("Executing system command: %s", command)
    try:
        result = subprocess.run(
            command,
            shell=True,
            capture_output=True,
            text=True,
            timeout=15,
        )
        logger.info(
            "Command finished - return_code=%d, stdout=%s, stderr=%s",
            result.returncode,
            result.stdout.strip(),
            result.stderr.strip(),
        )
        return CommandResult(
            stdout=result.stdout.strip(),
            stderr=result.stderr.strip(),
            return_code=result.returncode,
        )
    except subprocess.TimeoutExpired:
        logger.error("Command timed out: %s", command)
        raise
    except Exception as e:
        logger.error("Command execution failed: %s - %s", command, str(e))
        raise


def run_custom_command(command: str, timeout: int | None = None) -> CommandResult:
    effective_timeout = timeout or settings.COMMAND_TIMEOUT
    logger.info("Executing custom command: %s (timeout=%ds)", command, effective_timeout)
    try:
        result = subprocess.run(
            command,
            shell=True,
            capture_output=True,
            text=True,
            timeout=effective_timeout,
        )
        logger.info(
            "Custom command finished - return_code=%d, stdout=%s, stderr=%s",
            result.returncode,
            result.stdout.strip(),
            result.stderr.strip(),
        )
        return CommandResult(
            stdout=result.stdout.strip(),
            stderr=result.stderr.strip(),
            return_code=result.returncode,
        )
    except subprocess.TimeoutExpired:
        logger.error("Custom command timed out after %ds: %s", effective_timeout, command)
        raise
    except Exception as e:
        logger.error("Custom command failed: %s - %s", command, str(e))
        raise
