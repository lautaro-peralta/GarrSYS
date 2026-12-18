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
| Renovación y diagnósticos | La rotación del token de renovación bloquea su fila en PostgreSQL. El diagnóstico detallado requiere rol de administrador. Los logs generales de API evitan registrar cuerpos y URLs concretas. | Ejecutar los casos de renovación concurrente, de diagnóstico y de cambio de rol con una sesión abierta. |
| Precios por distribuidor | Las tarjetas, el carrito y el alta de ventas toman el precio de la oferta. En Productos se puede editar una oferta o volver al precio base. | Cambiar el precio de un distribuidor, comprobar el precio de otro y registrar una venta. Restablecer el precio base y comprobar que el histórico conserva el importe cobrado. |
| Historial de ventas | La API rechaza borrar productos asociados con ventas. | Mostrar el caso de integridad histórica en las pruebas de API. |
| Perímetro web | La API valida el origen de las escrituras de navegador con una lista exacta. Los límites de login y de correo están montados en las rutas correspondientes. Vercel tiene una política de contenido y de referencias. Las fuentes e íconos se sirven localmente. | Mostrar los encabezados en la instancia de evaluación y comprobar el flujo de login, tienda e imágenes con la política activa. |
| Términos, privacidad y cookies | Los textos EN/ES describen la simulación, las cookies de sesión, el almacenamiento local, los proveedores y el canal para derechos. Se retiraron teléfonos y horarios de soporte sin respaldo. | Abrir las tres páginas legales, cambiar el idioma y comprobar que el aviso de almacenamiento usa una acción de cierre. |

## Pendientes para la evaluación y el despliegue

| Prioridad | Punto | Evidencia que falta |
| --- | --- | --- |
| Alta | Separación de la demo y del entorno de evaluación | Confirmar que la instancia acordada usa una base exclusiva y desechable, sin datos personales reales. Las credenciales de seed son públicas. Entregar credenciales de evaluación por separado y verificar que la base pública carezca de cuentas privilegiadas con esas claves. |
| Alta | Procesos de privacidad | Identificar con el equipo al responsable y su domicilio, definir plazo de conservación por tipo de dato y probar una solicitud de acceso, corrección y supresión. Documentar la región, los contratos con proveedores y las condiciones de transferencia de datos fuera de Argentina si se procesan datos personales. |
| Media | Dependencias del backend | La auditoría de producción dejó nueve avisos moderados en dependencias transitivas de migraciones, cron, logging, Swagger y UploadThing. Revisar cada aviso y reevaluar las actualizaciones de versión mayor. |
| Media | Brechas en la cobertura de autenticación | El frontend tiene pantallas de recuperación de contraseña, pero esta API no implementa los endpoints correspondientes. Documentar esa limitación y evitar presentarla como una funcionalidad operativa. |
| Media | Sesiones y operación | Probar el cierre con una API temporalmente indisponible, la recuperación de una cuenta y las políticas efectivas detrás de Render y Vercel. Los límites en memoria se aplican por instancia. Validar la topología de proxies antes de configurar la confianza en sus cabeceras. |
| Media | Licencias y material académico | Registrar la autoría o licencia del logo, capturas, imágenes y demás material externo. El repositorio público de coordinación carece de una licencia general. Los titulares del proyecto tienen que elegirla si quieren conceder permisos de reutilización. Los avisos de las fuentes se distribuyen junto con sus archivos. |

Fuentes normativas para la revisión en Argentina.

- [Ley 25.326 de Protección de los Datos Personales](https://www.argentina.gob.ar/normativa/nacional/ley-25326-64790/actualizacion)
- [AAIP y derechos sobre datos personales](https://www.argentina.gob.ar/aaip/datospersonales)
