# Lista de Tareas (Kanban)

## Leyenda de Estados

| Estado          | Significado                                                        |
|-----------------|--------------------------------------------------------------------|
| `Pendiente`     | Tarea asignada, aún no iniciada.                                   |
| `En Progreso`   | Tarea siendo ejecutada por un subagente.                           |
| `Pausada`       | Tarea bloqueada, esperando intervención del Orquestador o usuario. |
| `Finalizada`    | Tarea completada exitosamente.                                     |

## Prioridades

| Icono | Nivel    |
|-------|----------|
| 🔴    | Crítica  |
| 🟠    | Alta     |
| 🟡    | Media    |
| 🟢    | Baja     |

---

## Tareas

```json
[
  {
    "id": "T-00",
    "titulo": "Pre-flight: Validar entorno VPS y servicios",
    "descripcion": "Ejecutar el script scripts/validate_vps.sh en el VPS para confirmar que Docker, Traefik, PostgreSQL (puerto 5432) y n8n (puerto 5678) están operativos. Si algún servicio está caído, repararlo antes de continuar con cualquier otra tarea.",
    "prioridad": "🔴 Crítica",
    "estado": "Pendiente",
    "agente": "@VPS",
    "dependencias": [],
    "entregables": [
      "Reporte de salud del VPS en .claude/resultados_agentes.md",
      "Log de validación en logs/validation.log"
    ],
    "subtareas": [
      {
        "id": "T-00.1",
        "titulo": "Verificar que Docker y Docker Compose están instalados y funcionando",
        "estado": "Pendiente"
      },
      {
        "id": "T-00.2",
        "titulo": "Verificar que los contenedores críticos (traefik, postgres_db, n8n_app) están corriendo",
        "estado": "Pendiente"
      },
      {
        "id": "T-00.3",
        "titulo": "Intentar reinicio automático de servicios caídos con docker compose up -d",
        "estado": "Pendiente"
      },
      {
        "id": "T-00.4",
        "titulo": "Verificar conectividad a PostgreSQL (psql -h localhost -U admin -d app_database -c 'SELECT 1')",
        "estado": "Pendiente"
      },
      {
        "id": "T-00.5",
        "titulo": "Verificar que n8n responde en https://n8n.automatizacion.dev",
        "estado": "Pendiente"
      }
    ]
  },

  {
    "id": "T-01",
    "titulo": "Insertar datos de prueba (seed) en la base de datos",
    "descripcion": "Ejecutar el archivo db/seed.sql en la base de datos PostgreSQL del VPS para poblar las tablas con datos iniciales: tenant de prueba (Santo Bocado), categorías del menú (Entradas, Platos Fuertes, Bebidas, Postres), productos con precios y descripciones, mesas del restaurante, y al menos 2 usuarios admin de prueba. Validar que los datos se insertaron correctamente con queries de verificación.",
    "prioridad": "🔴 Crítica",
    "estado": "Pendiente",
    "agente": "@DB",
    "dependencias": ["T-00"],
    "entregables": [
      "Archivo db/seed.sql ejecutado exitosamente",
      "Reporte con conteo de registros insertados por tabla en .claude/resultados_agentes.md"
    ],
    "subtareas": [
      {
        "id": "T-01.1",
        "titulo": "Verificar que el esquema (db/schema.sql) ya fue aplicado; si no, aplicarlo primero",
        "estado": "Pendiente"
      },
      {
        "id": "T-01.2",
        "titulo": "Crear o actualizar db/seed.sql con datos realistas de Santo Bocado (mínimo 1 tenant, 4 categorías, 15 productos, 5 mesas, 2 usuarios admin, 3 clientes de prueba)",
        "estado": "Pendiente"
      },
      {
        "id": "T-01.3",
        "titulo": "Ejecutar seed.sql en la DB del VPS (psql -U admin -d app_database -f db/seed.sql)",
        "estado": "Pendiente"
      },
      {
        "id": "T-01.4",
        "titulo": "Validar inserción con queries de conteo: SELECT count(*) FROM producto; SELECT count(*) FROM categoria; etc.",
        "estado": "Pendiente"
      }
    ]
  },

  {
    "id": "T-02",
    "titulo": "Definir contratos de datos JSON para cada endpoint de la API",
    "descripcion": "Documentar la estructura exacta de request y response (JSON) para cada endpoint que el backend expondrá. Estos contratos servirán como referencia para el Agente Coder (backend) y para el Agente N8N (integración). Incluir: autenticación (login), gestión de menú, pedidos, y disponibilidad de productos. Guardar el documento en docs/api_contracts.md.",
    "prioridad": "🔴 Crítica",
    "estado": "Pendiente",
    "agente": "@Explorer",
    "dependencias": ["T-01"],
    "entregables": [
      "Archivo docs/api_contracts.md con todos los contratos JSON documentados",
      "Resumen de endpoints en .claude/resultados_agentes.md para que @Coder y @N8N lo lean"
    ],
    "subtareas": [
      {
        "id": "T-02.1",
        "titulo": "Definir contrato para POST /api/auth/login — Request: { email, password } → Response: { token, usuario }",
        "estado": "Pendiente"
      },
      {
        "id": "T-02.2",
        "titulo": "Definir contrato para GET /api/menu — Response: { categorias: [{ id, nombre, productos: [{ id, nombre, precio, descripcion, disponible }] }] }",
        "estado": "Pendiente"
      },
      {
        "id": "T-02.3",
        "titulo": "Definir contrato para PATCH /api/productos/:id/disponibilidad — Request: { disponible: boolean } → Response: { ok, producto }",
        "estado": "Pendiente"
      },
      {
        "id": "T-02.4",
        "titulo": "Definir contrato para GET /api/pedidos — Query params: ?estado=pendiente&limit=50 → Response: { pedidos: [{ id, cliente, productos, estado, tipo, total, created_at }] }",
        "estado": "Pendiente"
      },
      {
        "id": "T-02.5",
        "titulo": "Definir contrato para POST /api/pedidos — Request: { cliente_id, tipo, productos: [{ producto_id, cantidad }], metodo_pago, direccion_id? } → Response: { ok, pedido }",
        "estado": "Pendiente"
      },
      {
        "id": "T-02.6",
        "titulo": "Definir contrato para PATCH /api/pedidos/:id/estado — Request: { estado: 'confirmado'|'en_preparacion'|'entregado'|'cancelado' } → Response: { ok, pedido }",
        "estado": "Pendiente"
      },
      {
        "id": "T-02.7",
        "titulo": "Definir contrato para GET /api/pedidos/stream — SSE (Server-Sent Events) para notificaciones en tiempo real de nuevos pedidos a la cocina",
        "estado": "Pendiente"
      },
      {
        "id": "T-02.8",
        "titulo": "Definir contrato para endpoint de webhook n8n: POST /api/webhook/whatsapp — estructura del payload de WhatsApp Cloud API",
        "estado": "Pendiente"
      }
    ]
  },

  {
    "id": "T-03",
    "titulo": "Crear backend Node.js + Express (JavaScript nativo)",
    "descripcion": "Desarrollar el servidor backend con Express.js en JavaScript nativo (sin TypeScript, sin NestJS). Debe conectarse a PostgreSQL del VPS, exponer los endpoints definidos en T-02, implementar autenticación JWT, y un canal SSE para notificaciones en tiempo real a la pantalla de cocina. El servidor correrá como contenedor Docker en el VPS (puerto 3001).",
    "prioridad": "🔴 Crítica",
    "estado": "Pendiente",
    "agente": "@Coder",
    "dependencias": ["T-01", "T-02"],
    "entregables": [
      "Carpeta backend/ con package.json, server.js, rutas, controladores y middlewares",
      "Dockerfile para el backend",
      "Documentación de cómo correrlo localmente en .claude/resultados_agentes.md"
    ],
    "subtareas": [
      {
        "id": "T-03.1",
        "titulo": "Inicializar proyecto: npm init, instalar express, pg (node-postgres), jsonwebtoken, bcryptjs, cors, dotenv, helmet",
        "estado": "Pendiente"
      },
      {
        "id": "T-03.2",
        "titulo": "Crear estructura de carpetas: backend/src/{routes, controllers, middleware, db, config}",
        "estado": "Pendiente"
      },
      {
        "id": "T-03.3",
        "titulo": "Configurar pool de conexión a PostgreSQL (backend/src/db/pool.js) usando variables de entorno",
        "estado": "Pendiente"
      },
      {
        "id": "T-03.4",
        "titulo": "Implementar middleware de autenticación JWT (backend/src/middleware/auth.js) — verificar token en header Authorization: Bearer <token>",
        "estado": "Pendiente"
      },
      {
        "id": "T-03.5",
        "titulo": "Implementar ruta POST /api/auth/login — validar email+password contra tabla usuario, devolver JWT con { usuario_id, tenant_id, rol }",
        "estado": "Pendiente"
      },
      {
        "id": "T-03.6",
        "titulo": "Implementar ruta GET /api/menu — query a tablas categoria + producto, agrupar productos por categoría",
        "estado": "Pendiente"
      },
      {
        "id": "T-03.7",
        "titulo": "Implementar ruta PATCH /api/productos/:id/disponibilidad — actualizar campo 'disponible' en tabla producto, validar tenant_id",
        "estado": "Pendiente"
      },
      {
        "id": "T-03.8",
        "titulo": "Implementar ruta GET /api/pedidos — listar pedidos con filtros por estado, incluir detalles del cliente y productos, ordenar por fecha DESC",
        "estado": "Pendiente"
      },
      {
        "id": "T-03.9",
        "titulo": "Implementar ruta POST /api/pedidos — crear pedido con sus líneas de detalle (pedido_detalle), calcular total automáticamente, validar disponibilidad de productos",
        "estado": "Pendiente"
      },
      {
        "id": "T-03.10",
        "titulo": "Implementar ruta PATCH /api/pedidos/:id/estado — cambiar estado del pedido, emitir evento SSE a los clientes conectados",
        "estado": "Pendiente"
      },
      {
        "id": "T-03.11",
        "titulo": "Implementar ruta GET /api/pedidos/stream — canal SSE (Server-Sent Events) que notifica a la cocina cada vez que se crea o actualiza un pedido. Mantener array de conexiones activas en memoria.",
        "estado": "Pendiente"
      },
      {
        "id": "T-03.12",
        "titulo": "Implementar middleware de manejo de errores global (try/catch en controladores, respuesta estandarizada { error: true, message })",
        "estado": "Pendiente"
      },
      {
        "id": "T-03.13",
        "titulo": "Crear Dockerfile para el backend y actualizar docker-compose.yml en el VPS si es necesario",
        "estado": "Pendiente"
      }
    ]
  },

  {
    "id": "T-04",
    "titulo": "Pantalla de Login — HTML/CSS/JS nativo",
    "descripcion": "Crear la página de inicio de sesión del panel administrativo. Diseño moderno y responsive (mobile-first). Al hacer login exitoso, almacenar el JWT en localStorage y redirigir al dashboard. Sin frameworks de CSS ni JS, todo vanilla.",
    "prioridad": "🟠 Alta",
    "estado": "Pendiente",
    "agente": "@Coder",
    "semana": "Semana 1",
    "dependencias": ["T-03.5"],
    "entregables": [
      "frontend/login.html",
      "frontend/css/login.css",
      "frontend/js/login.js",
      "frontend/js/auth.js (módulo reutilizable para manejo de JWT)"
    ],
    "subtareas": [
      {
        "id": "T-04.1",
        "titulo": "Diseñar maqueta de login: formulario centrado con campos email y contraseña, botón de ingreso, logo de Santo Bocado, fondo con gradiente o imagen del restaurante",
        "estado": "Pendiente"
      },
      {
        "id": "T-04.2",
        "titulo": "Crear estructura HTML semántica (login.html): <form>, <input type='email'>, <input type='password'>, <button>, mensajes de error inline",
        "estado": "Pendiente"
      },
      {
        "id": "T-04.3",
        "titulo": "Implementar estilos CSS (login.css): diseño responsive, estados hover/focus en inputs, animación de loading en botón, tema oscuro o claro según la marca",
        "estado": "Pendiente"
      },
      {
        "id": "T-04.4",
        "titulo": "Crear módulo auth.js: funciones para guardar/obtener/eliminar JWT de localStorage, verificar expiración del token, función de logout",
        "estado": "Pendiente"
      },
      {
        "id": "T-04.5",
        "titulo": "Implementar login.js: fetch POST a /api/auth/login, mostrar errores de validación, redirect a /dashboard.html al éxito",
        "estado": "Pendiente"
      },
      {
        "id": "T-04.6",
        "titulo": "Implementar guardia de rutas: si el usuario ya tiene token válido y entra a login.html, redirigir al dashboard automáticamente",
        "estado": "Pendiente"
      }
    ]
  },

  {
    "id": "T-05",
    "titulo": "Pantalla de Gestión de Menú — HTML/CSS/JS nativo",
    "descripcion": "Crear la pantalla del panel admin donde el encargado del restaurante pueda ver todos los productos agrupados por categoría y activar/desactivar la disponibilidad con toggles. Los cambios deben reflejarse inmediatamente en la base de datos vía el endpoint PATCH /api/productos/:id/disponibilidad. Incluir indicador visual claro de productos disponibles vs no disponibles.",
    "prioridad": "🟠 Alta",
    "estado": "Pendiente",
    "agente": "@Coder",
    "semana": "Semana 1",
    "dependencias": ["T-04", "T-03.6", "T-03.7"],
    "entregables": [
      "frontend/menu.html",
      "frontend/css/menu.css",
      "frontend/js/menu.js"
    ],
    "subtareas": [
      {
        "id": "T-05.1",
        "titulo": "Diseñar layout de la pantalla: sidebar o navbar de navegación, grid/lista de productos por categoría, toggle switch para disponibilidad, buscador de productos",
        "estado": "Pendiente"
      },
      {
        "id": "T-05.2",
        "titulo": "Crear HTML (menu.html): sección por categoría con cards de producto (nombre, precio, descripción, toggle), header con nombre del restaurante y botón de logout",
        "estado": "Pendiente"
      },
      {
        "id": "T-05.3",
        "titulo": "Implementar estilos CSS (menu.css): cards de producto con sombra, toggle switch personalizado (verde=disponible, rojo=no disponible), responsive para tablet",
        "estado": "Pendiente"
      },
      {
        "id": "T-05.4",
        "titulo": "Implementar menu.js: fetch GET /api/menu al cargar, renderizar categorías y productos dinámicamente con DOM manipulation",
        "estado": "Pendiente"
      },
      {
        "id": "T-05.5",
        "titulo": "Implementar lógica de toggle: al cambiar un switch, hacer fetch PATCH /api/productos/:id/disponibilidad, feedback visual inmediato (optimistic UI) con rollback si falla",
        "estado": "Pendiente"
      },
      {
        "id": "T-05.6",
        "titulo": "Agregar buscador/filtro de productos por nombre en tiempo real (filter local, sin request al servidor)",
        "estado": "Pendiente"
      }
    ]
  },

  {
    "id": "T-06",
    "titulo": "Pantalla de Pedidos en Tiempo Real (Cocina) — HTML/CSS/JS nativo",
    "descripcion": "Crear la pantalla de cocina que muestra los pedidos activos. Debe conectarse al endpoint SSE (GET /api/pedidos/stream) para recibir notificaciones push de nuevos pedidos sin necesidad de refrescar la página. Los pedidos se muestran como cards organizadas por columnas de estado (Pendiente → Confirmado → En Preparación → Entregado). El personal de cocina puede cambiar el estado de un pedido con un botón. Incluir alerta sonora y visual al recibir un pedido nuevo.",
    "prioridad": "🟠 Alta",
    "estado": "Pendiente",
    "agente": "@Coder",
    "semana": "Semana 1",
    "dependencias": ["T-04", "T-03.8", "T-03.10", "T-03.11"],
    "entregables": [
      "frontend/pedidos.html",
      "frontend/css/pedidos.css",
      "frontend/js/pedidos.js",
      "frontend/assets/notification.mp3 (sonido de alerta para nuevo pedido)"
    ],
    "subtareas": [
      {
        "id": "T-06.1",
        "titulo": "Diseñar layout tipo Kanban con 4 columnas: Pendiente, Confirmado, En Preparación, Entregado. Cada columna con scroll vertical independiente.",
        "estado": "Pendiente"
      },
      {
        "id": "T-06.2",
        "titulo": "Crear HTML (pedidos.html): estructura de columnas, template de card de pedido (cliente, productos, tipo delivery/recoger, hora, total), header con reloj en tiempo real",
        "estado": "Pendiente"
      },
      {
        "id": "T-06.3",
        "titulo": "Implementar estilos CSS (pedidos.css): diseño Kanban responsive, cards con color según estado, animación de entrada para nuevos pedidos (slideIn o fadeIn), badge con contador de pedidos por columna",
        "estado": "Pendiente"
      },
      {
        "id": "T-06.4",
        "titulo": "Implementar carga inicial: fetch GET /api/pedidos al abrir la página, renderizar los pedidos existentes en sus columnas correspondientes",
        "estado": "Pendiente"
      },
      {
        "id": "T-06.5",
        "titulo": "Implementar conexión SSE: new EventSource('/api/pedidos/stream'), listener para eventos 'nuevo_pedido' y 'pedido_actualizado', agregar card nueva al DOM o mover de columna automáticamente",
        "estado": "Pendiente"
      },
      {
        "id": "T-06.6",
        "titulo": "Implementar alerta sonora y visual: al recibir evento de nuevo pedido, reproducir notification.mp3, hacer flash/pulse en el header o la columna 'Pendiente', mostrar toast notification",
        "estado": "Pendiente"
      },
      {
        "id": "T-06.7",
        "titulo": "Implementar botones de cambio de estado en cada card: 'Confirmar' → 'Preparar' → 'Entregar'. Cada clic hace PATCH /api/pedidos/:id/estado y mueve la card a la siguiente columna",
        "estado": "Pendiente"
      },
      {
        "id": "T-06.8",
        "titulo": "Implementar reconexión automática del SSE: si la conexión se pierde, reintentar cada 5 segundos con backoff exponencial, mostrar indicador de 'desconectado' en la UI",
        "estado": "Pendiente"
      }
    ]
  },

  {
    "id": "T-07",
    "titulo": "Flujo n8n: Recibir mensajes de WhatsApp",
    "descripcion": "Crear el workflow principal en n8n que reciba los mensajes entrantes de WhatsApp Cloud API vía webhook POST, extraiga los datos relevantes (número del remitente, texto del mensaje, timestamp) y prepare el contexto para el AI Agent. Incluir nodo de verificación del webhook (GET con challenge token de Meta).",
    "prioridad": "🟡 Media",
    "estado": "Pendiente",
    "agente": "@N8N",
    "semana": "Semana 2",
    "dependencias": ["T-00", "T-03"],
    "entregables": [
      "Archivo n8n/workflows/main_conversation.json exportado y actualizado",
      "Documentación del webhook URL y verify token en .claude/resultados_agentes.md"
    ],
    "subtareas": [
      {
        "id": "T-07.1",
        "titulo": "Crear nodo Webhook (POST) como trigger principal — URL: /webhook/whatsapp, método POST, respuesta inmediata HTTP 200",
        "estado": "Pendiente"
      },
      {
        "id": "T-07.2",
        "titulo": "Crear nodo 'Extraer datos del mensaje': parsear body de WhatsApp (entry[0].changes[0].value.messages[0]) para obtener: from (teléfono), text.body (mensaje), timestamp",
        "estado": "Pendiente"
      },
      {
        "id": "T-07.3",
        "titulo": "Crear nodo 'Filtrar status updates': ignorar mensajes de tipo 'status' (read receipts, delivered) y solo procesar type='text'",
        "estado": "Pendiente"
      },
      {
        "id": "T-07.4",
        "titulo": "Crear nodo 'Buscar cliente por teléfono': query PostgreSQL SELECT * FROM cliente WHERE telefono = $1, si no existe, crear nuevo registro",
        "estado": "Pendiente"
      },
      {
        "id": "T-07.5",
        "titulo": "Crear nodo 'Recuperar historial': query SELECT * FROM mensaje WHERE conversacion_id = $1 ORDER BY created_at DESC LIMIT 10",
        "estado": "Pendiente"
      },
      {
        "id": "T-07.6",
        "titulo": "Crear nodo 'Consultar productos no disponibles': SELECT nombre FROM producto WHERE disponible = false AND tenant_id = $1",
        "estado": "Pendiente"
      },
      {
        "id": "T-07.7",
        "titulo": "Configurar manejo de errores: On Error → Continue en todos los nodos DB, nodo de fallback que responda mensaje genérico al cliente",
        "estado": "Pendiente"
      }
    ]
  },

  {
    "id": "T-08",
    "titulo": "Integración con ChatGPT 4o mini para responder al cliente",
    "descripcion": "Configurar el nodo AI Agent en n8n con ChatGPT 4o mini (OpenAI) para procesar los mensajes del cliente. El AI Agent recibirá el system prompt desde prompts/system_prompt.md junto con las variables dinámicas (nombre del cliente, productos no disponibles, día de la semana, hora actual, historial de conversación) y generará la respuesta apropiada.",
    "prioridad": "🟡 Media",
    "estado": "Pendiente",
    "agente": "@N8N",
    "semana": "Semana 2",
    "dependencias": ["T-07"],
    "entregables": [
      "Nodo AI Agent configurado dentro de main_conversation.json",
      "Variables dinámicas inyectadas documentadas en .claude/resultados_agentes.md"
    ],
    "subtareas": [
      {
        "id": "T-08.1",
        "titulo": "Crear nodo 'Preparar contexto para AI': consolidar variables dinámicas (cliente_nombre, productos_no_disponibles, dia_semana, hora_actual, historial) en un solo objeto",
        "estado": "Pendiente"
      },
      {
        "id": "T-08.2",
        "titulo": "Configurar nodo AI Agent con OpenAI API (modelo gpt-4o-mini): system prompt (inyectar contenido de prompts/system_prompt.md + variables), temperature 0.3",
        "estado": "Pendiente"
      },
      {
        "id": "T-08.3",
        "titulo": "Crear nodo 'Guardar mensaje del cliente': INSERT INTO mensaje (conversacion_id, contenido, origen) VALUES ($1, $2, 'cliente')",
        "estado": "Pendiente"
      },
      {
        "id": "T-08.4",
        "titulo": "Crear nodo 'Guardar respuesta del bot': INSERT INTO mensaje (conversacion_id, contenido, origen) VALUES ($1, $2, 'bot')",
        "estado": "Pendiente"
      },
      {
        "id": "T-08.5",
        "titulo": "Crear nodo 'Enviar respuesta a WhatsApp': HTTP Request POST a graph.facebook.com/v19.0/{PHONE_ID}/messages con messaging_product, to, type, text.body",
        "estado": "Pendiente"
      }
    ]
  },

  {
    "id": "T-09",
    "titulo": "Flujo n8n: Capturar y crear pedido desde el chatbot",
    "descripcion": "Implementar la lógica en n8n para que cuando el AI Agent identifique la intención de crear un pedido, el sistema extraiga los datos estructurados (productos, cantidades, tipo de entrega, método de pago) y los inserte en la base de datos via el endpoint POST /api/pedidos del backend. Al crearse el pedido, el canal SSE notificará automáticamente a la pantalla de cocina.",
    "prioridad": "🟡 Media",
    "estado": "Pendiente",
    "agente": "@N8N",
    "semana": "Semana 2",
    "dependencias": ["T-08", "T-03.9"],
    "entregables": [
      "Flujo de creación de pedido integrado en main_conversation.json o en order_handler.json separado",
      "Documentación del flujo completo en .claude/resultados_agentes.md"
    ],
    "subtareas": [
      {
        "id": "T-09.1",
        "titulo": "Crear nodo Switch 'Clasificar intención': evaluar respuesta del AI Agent para identificar si es consulta, pedido o reserva. El AI debe devolver un JSON con { intencion: 'pedido', datos: {...} } cuando detecte un pedido.",
        "estado": "Pendiente"
      },
      {
        "id": "T-09.2",
        "titulo": "Crear nodo 'Validar datos del pedido': verificar que tipo (delivery/recoger), productos, cantidades y método de pago están completos. Si falta algo, devolver al AI Agent para que pregunte lo faltante.",
        "estado": "Pendiente"
      },
      {
        "id": "T-09.3",
        "titulo": "Crear nodo 'Verificar disponibilidad de productos': antes de crear el pedido, consultar producto.disponible para cada item. Si alguno no está disponible, informar al cliente con alternativa.",
        "estado": "Pendiente"
      },
      {
        "id": "T-09.4",
        "titulo": "Crear nodo 'Crear pedido via API': HTTP Request POST a /api/pedidos del backend con los datos validados. Esto dispara el evento SSE para la cocina automáticamente.",
        "estado": "Pendiente"
      },
      {
        "id": "T-09.5",
        "titulo": "Crear nodo 'Confirmar pedido al cliente': enviar mensaje de WhatsApp con resumen del pedido, número de orden y tiempo estimado",
        "estado": "Pendiente"
      }
    ]
  },

  {
    "id": "T-10",
    "titulo": "Testing y QA integral del sistema completo",
    "descripcion": "Realizar pruebas end-to-end de todos los flujos críticos: login, gestión de menú, pedidos en tiempo real, chatbot WhatsApp. Verificar que el canal SSE funciona correctamente y que la pantalla de cocina se actualiza automáticamente. Documentar casos de prueba y resultados.",
    "prioridad": "🟢 Baja",
    "estado": "Pendiente",
    "agente": "@QA",
    "semana": "Post Semana 2",
    "dependencias": ["T-06", "T-09"],
    "entregables": [
      "Reporte de testing en .claude/resultados_agentes.md",
      "Lista de bugs encontrados (si aplica) como subtareas nuevas"
    ],
    "subtareas": [
      {
        "id": "T-10.1",
        "titulo": "Test de login: credenciales válidas → acceso, credenciales inválidas → error, token expirado → redirect a login",
        "estado": "Pendiente"
      },
      {
        "id": "T-10.2",
        "titulo": "Test de menú: toggle disponibilidad ON/OFF, verificar que el cambio persiste en DB, refrescar página y confirmar estado",
        "estado": "Pendiente"
      },
      {
        "id": "T-10.3",
        "titulo": "Test de pedidos SSE: abrir pantalla de cocina, crear un pedido desde otro tab/postman, verificar que la card aparece en tiempo real sin refresh",
        "estado": "Pendiente"
      },
      {
        "id": "T-10.4",
        "titulo": "Test de flujo completo de chatbot: enviar mensaje de WhatsApp → AI responde → pedir platillo → pedido se crea → aparece en pantalla de cocina",
        "estado": "Pendiente"
      },
      {
        "id": "T-10.5",
        "titulo": "Test de producto no disponible: desactivar producto en menú → pedir ese producto por WhatsApp → bot debe informar que no está disponible",
        "estado": "Pendiente"
      },
      {
        "id": "T-10.6",
        "titulo": "Test de desconexión SSE: simular caída de conexión → la UI debe reconectarse automáticamente y sincronizar pedidos perdidos",
        "estado": "Pendiente"
      }
    ]
  }
]
```

---

## Resumen de Dependencias

```
T-00 (VPS) ─────────────────────────────────────────────────────────┐
  └─► T-01 (Seed DB) ──────────────────────────────────────────────┐│
       └─► T-02 (Contratos API) ───────────────────────────────────┐││
            └─► T-03 (Backend Express) ────────────────────────────┐│││
                 ├─► T-04 (Login) ──► T-05 (Menú) ──┐             ││││
                 │                                    ├─► T-10 (QA)│││
                 ├─► T-06 (Pedidos Cocina / SSE) ────┘             ││││
                 └─► T-07 (n8n WhatsApp) ──► T-08 (Gemini) ──► T-09 (Pedido Bot) ──► T-10
```
