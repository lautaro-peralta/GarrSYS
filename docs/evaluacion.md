# Revisión de seguridad, privacidad y evaluación

La revisión cubre el código de GarrSYS, TGS Backend y la rama de despliegue
de TGS Frontend. La verificación se hace en local, con la base de evaluación
aislada. Las propiedades de la demo pública dependen de la versión y la
configuración desplegadas.

## Cambios comprobables en los repositorios

| Área | Qué se corrigió | Qué mostrar en la evaluación |
| --- | --- | --- |
| Inicio de sesión y verificación | La contraseña de un registro pendiente vive en la memoria de la pestaña. El navegador usa cookies HttpOnly y guarda solo un indicador de sesión. El estado de verificación exige autenticación y pertenencia. | Iniciar sesión, observar las cookies y comprobar que el almacenamiento local carece de contraseñas, JWT y perfiles. La pestaña del correo avisa a la original en el mismo navegador. Si el enlace se abre en otro dispositivo, se puede volver al formulario e iniciar sesión. |
| Roles y catálogos | La API consulta el rol y el estado vigentes de la cuenta. Las fichas de socios y distribuidores requieren permisos. Un distribuidor solo puede modificar productos asignados y consultar su ficha desde el listado. El catálogo público omite las identidades de distribuidores. | Ejecutar las pruebas de API y comparar el acceso de un visitante, un cliente, un distribuidor y un administrador. |
| Sesiones y diagnósticos | La rotación, el cierre y la recuperación serializan los cambios de sesión por usuario. El cierre revoca la sesión del navegador y la recuperación revoca todas las sesiones anteriores. El diagnóstico detallado requiere rol de administrador. | Ejecutar los casos de renovación concurrente, cierre tras renovación, diagnóstico y cambio de rol. En la web, simular que la API queda indisponible y luego reintentar el cierre. |
| Recuperación de cuenta | Se genera un enlace de un solo uso que vence a los 30 minutos. La API guarda su hash y responde igual ante un correo existente y uno desconocido. El enlace usa un fragmento y el remitente desactiva el seguimiento de clics para este mensaje. | Solicitar el enlace con una cuenta verificada, cambiar la clave y comprobar que el enlace anterior y las sesiones anteriores dejan de funcionar. |
| Precios por distribuidor | Las tarjetas, el carrito y el alta de ventas toman el precio de la oferta. En Productos se puede editar una oferta o volver al precio base. | Cambiar el precio de un distribuidor, comprobar el precio de otro y registrar una venta. Restablecer el precio base y comprobar que el histórico conserva el importe cobrado. |
| Historial de ventas | La API rechaza borrar productos asociados con ventas. | Mostrar el caso de integridad histórica en las pruebas de API. |
| Perímetro web | La API valida el origen de las escrituras de navegador con una lista exacta y aplica límites a login, verificación y recuperación. PostgreSQL verifica certificados en producción. Vercel tiene políticas de contenido y de referencias. Las fuentes e íconos se sirven localmente. | Mostrar los encabezados en la instancia de evaluación y comprobar login, tienda, imágenes y recuperación con las políticas desplegadas. |
| Términos, privacidad y cookies | Los textos EN/ES describen la simulación, las cookies de sesión, el almacenamiento local, los proveedores y el canal para derechos. Se retiraron teléfonos y horarios de soporte sin respaldo. | Abrir las tres páginas legales, cambiar el idioma y comprobar que el aviso de almacenamiento usa una acción de cierre. |

Ejecutá `pnpm test` en el backend y `CI=true pnpm test:ci` en el frontend con
Chromium instalado. En local se comprobó el inicio y cierre en modo producción
con un PostgreSQL TLS aislado, además del flujo de recuperación en Chromium con
un SMTP de captura. Repetí la comprobación en las URLs finales con el proveedor
de correo y los proxies de la instancia de evaluación.

## Controles de la entrega

- El catálogo de clientes identifica al distribuidor por UUID. El carrito de la pestaña conserva identificadores y cantidades para la cuenta activa. Cerrá sesión y comprobá que el siguiente usuario no hereda el carrito.
- Los resúmenes, búsquedas, listados y detalles de ventas comparten el alcance de cada perfil. Administradores y socios con perfil vinculado pueden revisar el conjunto. Si el socio también tiene un rol operativo, se aplica el alcance operativo. Los pedidos personales usan el perfil de la sesión.
- Los enlaces de verificación vencen a los 15 minutos y solo admiten una confirmación. La limpieza diaria elimina credenciales vencidas y altas pendientes sin actividad una vez transcurridos siete días. Las cuentas previas se conservan.
- En GitHub, verificá que las revisiones de la API y la web tengan sus pruebas y auditorías aprobadas antes de integrar. El control de GarrSYS comprueba que los submódulos incluyan las migraciones y la configuración de evaluación. La sincronización de la web es manual y propone una revisión separada.

## Preparación de la instancia de evaluación

1. Creá una base PostgreSQL exclusiva y una cuenta de servicio propia para la
   evaluación. Usá un frontend y una API separados de la demo, con credenciales
   y secretos de sesión propios. Autorizá por escrito el alcance, los dominios
   y la ventana de evaluación. Usá datos ficticios.
2. Para una prueba local, creá una base **vacía** con nombre terminado en
   `_evaluation` y generá el esquema. El comando siguiente parte de PostgreSQL
   local y usa una ruta nueva en un directorio privado. Genera una contraseña
   aleatoria por cuenta y guarda el archivo con permisos `0600`. El script de
   seed solo se conecta por loopback y rechaza una base de evaluación con usuarios
   o productos. Para la instancia separada, cargá el conjunto en la base local
   dedicada y restaurá una copia con el canal de administración del proveedor.
   Entregá las credenciales por separado, con acceso limitado al equipo evaluador.

   ```bash
   # Desde el backend, con la base garrsys_evaluation recién creada.
   pnpm build
   DB_NAME=garrsys_evaluation pnpm schema:create
   DB_NAME=garrsys_evaluation pnpm seed --evaluation /ruta/privada/credenciales.json
   ```

   `schema:create` se detiene si el destino contiene tablas o es remoto.
   La carga de evaluación conserva los datos existentes y rechaza una segunda carga.
   El seed convencional y el admin de desarrollo
   son para el entorno local. En la instancia pública, verificá por el canal de
   administración que las cuentas que alguna vez se importaron de un seed se
   hayan desactivado, eliminado o dotado de credenciales nuevas. Revocá sus
   sesiones anteriores por el mismo canal. Para probar correo usá un buzón
   controlado por el equipo, con una cuenta de evaluación verificada.
3. Antes del despliegue, respaldá la base de destino y ensayá la restauración.
   Verificá que los importes y subtotales admitan centavos. Para bases con
   precios enteros, revisá primero `scripts/migrate-money-columns.sql`. Verificá
   los perfiles de personal y las cuentas habilitadas. Si hay fichas sin
   vincular, seguí el [procedimiento de conciliación de distribuidores](https://github.com/lautaro-peralta/tgs-backend/blob/2c9b833/docs/07-SECURITY.md).
   Pausá las escrituras y la emisión de enlaces. Ejecutá, en este orden,
   `scripts/add-distributor-price.sql`, `scripts/add-auth-recovery.sql` y
   `scripts/harden-email-verification.sql` del backend. Este último convierte
   los tokens anteriores en hashes. La versión anterior no reconoce esos hashes.
   Desplegá primero el backend y después el frontend. En Vercel, el rewrite de `/api` de la instancia
   de evaluación tiene que apuntar a su propio backend.

   Desde el repositorio del frontend, generá la configuración de Vercel con
   el origen de la API de evaluación. Vinculá la CLI al proyecto de evaluación
   antes de desplegar. Usá el dominio estable de ese proyecto para la URL de
   los enlaces de recuperación y para la lista de orígenes de la API.

   ```bash
   configuracion_evaluacion=$(mktemp -d)/vercel.json
   node scripts/vercel-evaluation-config.mjs https://api-evaluacion.example > "$configuracion_evaluacion" &&
     vercel --local-config "$configuracion_evaluacion"
   ```
4. Antes de iniciar la API, configurá `FRONTEND_URL` con el origen HTTPS de
   evaluación sin barra final e incluilo en `ALLOWED_ORIGINS`. Habilitá
   `EMAIL_VERIFICATION_REQUIRED`, `ENABLE_SECURITY_HEADERS` y `ENABLE_RATE_LIMITING`.
   Usá un proveedor de correo con un remitente
   verificado. Usá `DB_SSL_CA` si tu proveedor usa una CA privada. Verificá la
   cadena de proxies antes de habilitar `TRUST_PROXY`. Los límites de solicitudes
   actuales son por proceso, por lo que una evaluación con múltiples instancias
   requiere verificar también el límite compartido en el perímetro.
5. Sobre la URL de evaluación, verificá `/health`, el Swagger, las pantallas
   legales ES/EN, login, renovación, logout, el correo de recuperación y una
   compra con precio por distribuidor. Comprobá que el navegador reciba cookies
   `Secure`, `HttpOnly` y `SameSite=Strict`, y que el proxy conserve los
   encabezados de origen. Acordá cuándo retirar las cuentas y destruir la base
   de evaluación.
6. Tras integrar backend y frontend, actualizá ambos submódulos en GarrSYS a los
   commits publicados y revisá un `git clone --recurse-submodules` limpio antes
   de entregar. Las ramas destino son `main` en backend y `deploy/vercel` en
   frontend. Ejecutá estos comandos desde la rama de entrega de GarrSYS una vez
   que ambas ramas destino tengan los cambios esperados.

   ```bash
   git submodule update --init --recursive
   git submodule update --remote --checkout apps/backend apps/frontend
   git diff --submodule=log
   git add apps/backend apps/frontend
   git commit -m "Actualizar backend y frontend para la evaluación"
   ```

## Privacidad, licencias y evidencia final

| Punto | Qué debe confirmar el equipo |
| --- | --- |
| Responsable y contacto | Definí quién es responsable del tratamiento, su domicilio y quién atiende el correo publicado. Incorporá esos datos al aviso antes de habilitar el ingreso de datos personales reales. |
| Derechos y retención | Definí plazos y responsables para perfiles, verificaciones, sesiones, ventas, logs, respaldos y servicios externos. Con una identidad ficticia, verificá lectura de perfil y corrección de teléfono o domicilio. Para una solicitud de acceso completa, corroborá identidad por un canal seguro, reuní los datos de la cuenta y entregalos por un canal privado. Para supresión, revisá relaciones con ventas y plazos aplicables, revocá el acceso y verificá el tratamiento de datos, copias y proveedores según la decisión documentada. Registrá la respuesta y probá la supresión en la base de evaluación. |
| Proveedores | Confirmá región, retención y contratos en los paneles de Vercel, Render, Neon, correo y almacenamiento. Cuando haya transferencias de datos personales, documentá la base aplicable y actualizá el aviso. |
| Material académico | Inventariá el logo, imágenes, capturas y demás material externo, con fuente, autoría y permisos de uso. Las fuentes vendorizadas incluyen sus avisos. Si los titulares quieren conceder permisos de reutilización del repositorio de coordinación, tienen que elegir y publicar su licencia. Revisá la pauta de la cátedra sobre atribución de materiales, herramientas y aportes del equipo. |
| Dependencias | Repetí `pnpm audit --prod` en cada servicio y `pnpm test:security` en la web. Revisá los avisos de herramientas de desarrollo y probá las cargas de imágenes al actualizar UploadThing. La API resuelve `@effect/platform` en la versión corregida mediante una regla explícita del gestor de paquetes. |

Los artículos 14 y 16 de la Ley 25.326 establecen, respectivamente, diez días
corridos para responder al acceso y cinco días hábiles para tramitar
rectificación, actualización o supresión. Si se habilitan datos reales, asigná
estos plazos al canal de atención y registrá las resoluciones.

El frontend distribuye Sora, Inter y JetBrains Mono con SIL OFL y Material
Symbols con Apache 2.0. Los avisos están en `src/assets/fonts`. El script
opcional de imágenes de ejemplo señala a Placehold.co. GarrSYS versiona tres
capturas en `docs/screenshots`. Queda por documentar la procedencia del logo,
el avatar, los favicons y los recursos subidos al catálogo.

Fuentes normativas para la revisión en Argentina.

- [Ley 25.326 de Protección de los Datos Personales](https://www.argentina.gob.ar/normativa/nacional/ley-25326-64790/actualizacion)
- [AAIP y derechos sobre datos personales](https://www.argentina.gob.ar/aaip/datospersonales)
