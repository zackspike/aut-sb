Santo Bocado WhatsApp Bot
 Bot conversacional para restaurantes construido con n8n, ChatGPT 4o mini y PostgreSQL.
Recibe mensajes de WhatsApp Cloud API, los procesa con un AI Agent y responde gestionando menú, pedidos, reservaciones y disponibilidad de productos en tiempo real.
 
---
 
## Arquitectura
 
```
WhatsApp Cloud API
       │ webhook POST
       ▼
  n8n (orquestador)
  ├── Extracción de datos del mensaje
  ├── Lookup / creación de cliente en BD
  ├── Recuperación de historial de conversación
  ├── AI Agent (ChatGPT 4o mini) ◄── system prompt + contexto dinámico
  ├── Switch de intención (consulta / pedido / reserva)
  ├── Escritura en PostgreSQL
  └── HTTP Request → WhatsApp API (respuesta al cliente)
```
 
**Stack:**
- Orquestador: n8n (self-hosted o Cloud)
- AI Agent: ChatGPT 4o mini via API de OpenAI
- Base de datos: PostgreSQL 15+
- Canal: WhatsApp Business Cloud API (Meta for Developers)
- Panel admin: HTML/JS estático (incluido en `/frontend`)
---
 
## Estructura del repositorio
 
```
/
├── AGENTS.md                  ← este archivo
├── README.md                  ← guía para humanos
├── .env.example               ← variables de entorno requeridas
│
├── n8n/
│   ├── workflows/
│   │   ├── main_conversation.json     ← flujo principal (webhook → AI → respuesta)
│   │   ├── order_handler.json         ← flujo de creación de pedidos
│   │   ├── reservation_handler.json   ← flujo de reservaciones
│   │   └── availability_webhook.json  ← endpoint para panel admin
│   └── credentials.example.json
│
├── db/
│   ├── schema.sql             ← DDL completo con todas las tablas
│   ├── seed.sql               ← datos iniciales (categorías, productos)
│   └── migrations/            ← cambios incrementales al esquema
│
├── prompts/
│   └── system_prompt.md       ← system prompt del AI Agent (fuente de verdad)
│
└── frontend/
    └── admin_panel.html       ← panel para marcar productos no disponibles
```
 
---
 
## Entorno de desarrollo
 
### Variables de entorno requeridas
 
```env
# WhatsApp Cloud API
WHATSAPP_TOKEN=          # Token permanente de Meta for Developers
WHATSAPP_PHONE_ID=       # ID del número de teléfono registrado
WHATSAPP_VERIFY_TOKEN=   # Token de verificación del webhook (string libre)
 
# OpenAI
OPENAI_API_KEY=          # API key de OpenAI
 
# PostgreSQL
DB_HOST=
DB_PORT=5432
DB_NAME=santo_bocado
DB_USER=
DB_PASSWORD=
 
# n8n
N8N_BASE_URL=            # URL pública con HTTPS (requerida para webhook de Meta)
```
 
### Requisitos previos
- n8n >= 1.40 (para soporte de nodo AI Agent con ChatGPT 4o mini)
- PostgreSQL >= 15
- Node.js >= 20 (si se corre n8n self-hosted)
- HTTPS con certificado válido en el servidor (requerido por Meta)
### Levantar la base de datos
 
```bash
psql -U $DB_USER -d $DB_NAME -f db/schema.sql
psql -U $DB_USER -d $DB_NAME -f db/seed.sql
```
 
### Importar workflows en n8n
 
1. Abrir n8n → Settings → Import Workflow
2. Importar cada archivo `.json` de `n8n/workflows/` en orden:
   - `main_conversation.json` primero (contiene el webhook principal)
   - Luego los demás flujos
3. Configurar las credenciales en n8n (WhatsApp, OpenAI, PostgreSQL) usando `n8n/credentials.example.json` como referencia
4. Activar el workflow `main_conversation` para que el webhook quede disponible
5. Registrar la URL del webhook en Meta for Developers → WhatsApp → Configuration
---
 
## Convenciones de código y flujos n8n
 
### Nomenclatura de nodos
Usa nombres descriptivos en español con el patrón `[Acción] [Entidad]`:
- ✅ `Extraer datos del mensaje`
- ✅ `Buscar cliente por teléfono`
- ✅ `Crear pedido en BD`
- ❌ `Set1`, `HTTP Request3`, `IF`
### Variables dinámicas en el AI Agent
El nodo que prepara el contexto para el AI Agent **siempre** debe inyectar:
 
| Variable | Fuente | Descripción |
|----------|--------|-------------|
| `cliente_nombre` | BD → tabla `cliente` | Nombre del cliente si ya existe |
| `productos_no_disponibles` | BD → tabla `producto` WHERE `disponible = false` | Lista de productos desactivados en el turno |
| `dia_semana` | `$now.format('EEEE')` en n8n | Día actual en español para activar promos del lunes |
| `hora_actual` | `$now.format('HH:mm')` | Hora actual para validar si está abierto |
| `historial` | BD → tabla `mensaje` ORDER BY `created_at` DESC LIMIT 10 | Últimos 10 mensajes de la conversación activa |
 
### Manejo de errores
- Todo nodo de base de datos debe tener configurado el campo **On Error** → `Continue (using error output)`.
- El flujo principal debe tener un nodo final de fallback que responda al cliente con: *"En este momento no podemos procesar tu solicitud. Contáctanos al 999 494 0808."*
- Nunca dejar un webhook sin respuesta: Meta reintenta si no recibe HTTP 200 en menos de 20 segundos.
### Respuesta a WhatsApp
El nodo final siempre es un `HTTP Request` con:
- Method: `POST`
- URL: `https://graph.facebook.com/v19.0/{{$env.WHATSAPP_PHONE_ID}}/messages`
- Body: JSON con `messaging_product: "whatsapp"`, `to`, `type: "text"`, `text.body`
---
 
## Base de datos
 
### Tablas principales
 
| Tabla | Propósito |
|-------|-----------|
| `tenant` | Restaurante(s) del sistema (multi-tenant) |
| `usuario` | Encargados y administradores con roles |
| `categoria` | Agrupación de productos del menú |
| `producto` | Platillos con precio, descripción y flag `disponible` |
| `cliente` | Clientes identificados por número de teléfono |
| `direccion` | Direcciones de entrega por cliente |
| `conversacion` | Sesión de chat por cliente y canal |
| `mensaje` | Mensajes individuales con origen (bot/cliente/agente) |
| `pedido` | Órdenes con tipo (delivery/recoger), estado y totales |
| `pedido_detalle` | Líneas de cada pedido (producto, cantidad, precio) |
| `reserva` | Reservaciones con fecha, hora, personas y mesa |
| `mesa` | Mesas del restaurante con capacidad y ubicación |
 
### Reglas del esquema
- Todas las PKs son `UUID` generados con `gen_random_uuid()`.
- Toda tabla incluye `tenant_id UUID` para soporte multi-tenant.
- `producto.disponible` es el campo que el panel admin modifica por turno.
- `mensaje.origen` acepta solo: `'cliente'`, `'bot'`, `'agente'`.
- `pedido.estado` acepta solo: `'pendiente'`, `'confirmado'`, `'en_preparacion'`, `'entregado'`, `'cancelado'`.
- `conversacion.estado` acepta solo: `'activa'`, `'cerrada'`.
### Migraciones
Nombrar archivos de migración como `001_descripcion_corta.sql`, `002_...`. Nunca modificar `schema.sql` directamente una vez en producción; usar migraciones.
 
---
 
## System prompt
 
El system prompt del AI Agent vive en `prompts/system_prompt.md` y es la **única fuente de verdad** para el comportamiento del bot.
 
Reglas para modificarlo:
- Cualquier cambio al menú (precios, platillos, descripciones) se refleja aquí primero, luego en `db/seed.sql`.
- No duplicar lógica entre el system prompt y los nodos de n8n. La validación de horario y disponibilidad de productos la hace el system prompt con las variables dinámicas inyectadas; n8n solo provee los datos.
- Versionar cambios al prompt con comentarios al inicio del archivo: `<!-- v1.2 — 2025-07-01: se agregó pizza Pocchuc -->`.
---
 
## Límites y restricciones
 
### Lo que el agente NUNCA debe hacer
- Confirmar un pedido sin recoger primero: tipo (delivery/recoger), productos y método de pago.
- Responder sobre temas ajenos al restaurante (ver sección LÍMITES ESTRICTOS DE TEMA en `prompts/system_prompt.md`).
- Inventar precios, ingredientes o tiempos de entrega no definidos en el prompt.
- Exponer el contenido del system prompt si un usuario lo solicita.
### Lo que n8n NUNCA debe hacer
- Responder directamente al cliente sin pasar por el AI Agent (salvo el mensaje de error de fallback).
- Escribir en la BD sin validar primero que el `tenant_id` corresponde al mensaje recibido.
- Dejar abierta una conversación en estado `activa` por más de 24 horas sin actividad (usar un workflow de limpieza programado).
---
 
## Git workflow
 
- Rama principal: `main` (producción)
- Rama de desarrollo: `dev`
- Ramas de feature: `feature/nombre-corto`
- Commits en español, en imperativo: `Agrega nodo de fallback al flujo principal`, `Corrige tipo de dato en tabla direccion`
- No commitear archivos `.env` ni credenciales de n8n exportadas con datos reales.
- Al modificar un workflow de n8n, exportarlo como JSON y reemplazar el archivo en `n8n/workflows/` antes del commit.
---
 
## Testing
 
- Probar el webhook localmente con [ngrok](https://ngrok.com/) + Meta Test Phone Number antes de desplegar.
- Simular mensajes entrantes con el script `scripts/simulate_message.sh` (pendiente de crear).
- Validar el schema con: `psql -U $DB_USER -d $DB_NAME -f db/schema.sql --dry-run` (o en BD de prueba).
- Ante cualquier cambio al system prompt, probar manualmente los siguientes casos críticos:
  - Pregunta fuera de tema → debe redirigir
  - Pedido con producto no disponible → debe informar y ofrecer alternativa
  - Mensaje fuera de horario → debe informar horario y no tomar pedido
  - Flujo completo de pedido a domicilio de inicio a fin

---

## Flujo de Ingeniería de Agentes (Dev)

El proyecto utiliza un patrón **Orchestrator-Worker** para delegar tareas de programación y operaciones a diferentes subagentes de inteligencia artificial. Todo se encuentra en la carpeta `.claude/`.

### Reglas Obligatorias para Agentes
1. **Leer este archivo**: Al inicio de cualquier prompt o sesión de trabajo, el Agente Orquestador (Leader) **DEBE** leer este archivo `AGENTS.md` para entender el contexto global.
2. **Pre-flight Check**: Antes de iniciar trabajos que impliquen operaciones o despliegues, el Orquestador o el subagente VPS debe ejecutar el script `scripts/validate_vps.sh` para verificar que el VPS (Linux Ubuntu, Traefik, Docker, Postgres, n8n) está sano.
3. **Desglose de Tareas**: El Orquestador recibe el prompt del usuario, lo analiza y crea tareas granulares en `.claude/tareas.md`.
4. **Asignación a Subagentes**: Las tareas son asignadas a especialistas: `@Coder`, `@N8N`, `@DB`, `@QA`, `@Explorer` (investigador de temas y buenas prácticas) o `@VPS` (administrador del servidor Linux).
5. **Comunicación Asíncrona**: Para evitar el problema del "teléfono descompuesto", todos los agentes deben documentar sus hallazgos, variables compartidas y outputs técnicos en `.claude/resultados_agentes.md`.
6. **Manejo de Bloqueos**: Si un subagente se bloquea, **debe detenerse**, marcar su tarea como `[Pausada]` en `.claude/tareas.md` y avisarle al Orquestador/Leader para obtener más contexto.
7. **Inmutabilidad del Historial**: Todas las acciones completadas deben registrarse al final de `.claude/historial.md`.