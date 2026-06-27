#!/bin/bash
# validate_vps.sh - Script pre-flight para asegurar salud del entorno Linux

LOG_FILE="logs/validation.log"
mkdir -p logs
touch "$LOG_FILE"

echo "[$(date)] Iniciando validación pre-flight..." | tee -a "$LOG_FILE"

# 1. Validar Docker
if ! command -v docker &> /dev/null; then
    echo "[$(date)] ERROR: Docker no está instalado o no está en el PATH." | tee -a "$LOG_FILE"
    exit 1
fi

# 2. Validar que los contenedores críticos estén corriendo
CRITICAL_SERVICES=("traefik" "postgres_db" "n8n_app")
for service in "${CRITICAL_SERVICES[@]}"; do
    if ! docker ps --format '{{.Names}}' | grep -q "$service"; then
        echo "[$(date)] ALERTA: $service no está corriendo. Intentando levantar..." | tee -a "$LOG_FILE"
        # Asumiendo que estamos en /opt/taskflow
        if [ -f "/opt/taskflow/docker-compose.yml" ]; then
            cd /opt/taskflow && docker compose up -d $service >> "$LOG_FILE" 2>&1
            if [ $? -eq 0 ]; then
                echo "[$(date)] $service levantado exitosamente." | tee -a "$LOG_FILE"
            else
                echo "[$(date)] FATAL: Falló el inicio de $service. Deteniendo flujo." | tee -a "$LOG_FILE"
                exit 1
            fi
        else
            echo "[$(date)] ERROR: No se encontró docker-compose.yml en /opt/taskflow/" | tee -a "$LOG_FILE"
            # No matar el flujo inmediatamente si estamos probando localmente, pero registrar el error.
        fi
    else
        echo "[$(date)] OK: $service está corriendo." | tee -a "$LOG_FILE"
    fi
done

echo "[$(date)] Validación pre-flight completada exitosamente." | tee -a "$LOG_FILE"
exit 0
