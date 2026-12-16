# Feedback del Cliente — 2026-10-20

Revisión del cliente sobre la versión actual del tema en `web_ftp/`. Estado: **pendiente**.

Todo cambio visual debe implementarse también en su versión mobile (ver regla Mobile-First en `CLAUDE.md`).

## Tema (`web_ftp/`)

### Promociones y precios

- [x] **Descuento del 5% por transferencia bancaria en todos los productos.** Comunicarlo en:
  - el marquee de la topbar (`snipplets/header/header-advertising.tpl`), en ambas copias del track (la visible y la `aria-hidden`);
  - la ficha de producto, junto al precio;
  - el checkout.

### Stock

- [x] Mostrar indicadores de stock **cualitativos** ("Hay stock" / "Sin stock") en lugar de cantidades.

### Contacto y sucursal

- [x] Actualizar la dirección a **Av. Circunvalación Santiago Marzo (Norte) 171** en todos los lugares donde aparece (contacto, footer, sucursal, etc.).
- [x] Corregir el mapa de la sección de contacto para que muestre la nueva dirección.

### Preguntas frecuentes (contacto)

- [x] **"¿Cuentan con repuestos originales de las marcas que comercializan?"**: actualizar la respuesta con las marcas de las que HMC es efectivamente Service Oficial. Según `docs/feedback_cliente.md`: Echo, Toro, Honda, Husqvarna, Sensei, Kohler y Briggs & Stratton (a confirmar con el cliente).
- [x] **"¿Hacen envíos de generadores y maquinaria pesada a todo el país?"**: quitar la oración sobre envío gratis en compras mayores a $300.000. No hay envío gratis.

### Footer — Botón de arrepentimiento

- [x] **A consultar:** hoy el botón lleva a la página de contacto. ¿Es suficiente? La normativa argentina (Res. 424/2020) exige un acceso directo y fácil para que el cliente pueda arrepentirse de la compra, y que la tienda le informe un código de identificación de la solicitud. Evaluar un formulario o página dedicada en lugar del contacto genérico.
- [x] Crear una página que explique a los clientes el derecho de arrepentimiento.

### Header (mobile)

- [x] **Bug:** el ícono de la lupa del header no responde al tocarlo en mobile.

### Marcas

- [x] Corregir los logos de las marcas. El cliente compartió una carpeta de Google Drive con los logos oficiales; usar esos archivos.
- [x] Agregar botones de flecha a ambos lados del marquee de marcas en la home para desplazarlo manualmente. Hoy hay que esperar a que la marca buscada aparezca en pantalla para poder seleccionarla.

### Nosotros

- [x] Reemplazar la foto del equipo (la pareja) por otra imagen.

### Búsqueda

- [x] Al hacer una búsqueda no aparecen las categorías en la columna izquierda. Deben mostrarse igual que en el catálogo.

### Filtros (mobile)

- [x] **Bug:** en el modal de filtros, al marcar el checkbox de una marca se deshabilitan todos los demás y no se pueden seleccionar varias marcas a la vez. Debe permitir selección múltiple.
- [x] **Bug:** el botón de limpiar filtros y aplicar filtros en Mobile no funcionan.
- [ ] **Bug:** 

## Configuración de la tienda (admin / integraciones)

Pendientes que no dependen del código del tema:

- [ ] Configurar las opciones de pago en Mercado Pago.
- [ ] Configurar Andreani como método de envío. Es la app nueva de Andreani, en la categoría Logística. Requisitos:
  - Datos de facturación de la tienda completos.
  - Peso y medidas cargados en todos los productos; sin eso, Andreani no aparece en el checkout.
  - Usuario y contraseña de Andreani de HMC.

  Pedir también a HMC si tienen cuenta corriente con Andreani y qué modalidades quieren ofrecer: Estándar, Sucursal, Llega hoy o Bigger (para maquinaria pesada). Conviene hacerlo después de Finnegans, por si el ERP trae el peso y las medidas.
- [ ] Conectar Finnegans con Tiendanube. **Conectado y sincronizando (2026-11-06); falta verificar.**
  - El error de instalación del 2026-10-28 (mensaje "Debe seleccionar una opción de menú…" y error `templateId` en Plug & Go) quedó destrabado.
  - Se creó el artículo auxiliar `TN_AJUSTE` ("Ajuste de Centavos – Tienda Nube"): no stockeable, IVA 0% y cuenta contable `CENTA_TN_HMC`, validados con la contadora. Lo usa la integración para que el total de cada pedido coincida al centavo.
  - Pestañas de la integración: Clientes, Pedidos de Venta, Stock y Mi cuenta.
  - **Pendiente de verificar:**
    1. Que el stock de 3 o 4 productos coincida entre Finnegans y Tiendanube, y que un movimiento real del ERP llegue a la tienda.
    2. Que los precios de la tienda no se hayan pisado.
    3. Un pedido de prueba (transferencia, precio no redondo) que entre a Finnegans con el total exacto, el renglón `TN_AJUSTE` si hace falta y el cliente creado. Después, cancelarlo en ambos sistemas.
    4. Si el ERP trae el peso y las medidas de los productos, que necesita Andreani.
  - **Diagnóstico del stock (2026-11-26):** Finnegans solo sincronizaba 432 de 4.295 publicaciones. Las demás tenían el stock **ilimitado** en Tiendanube, aunque sí tenían SKU, y Finnegans no actualiza productos con stock ilimitado. La solución es importar en Tiendanube `lista_publicaciones/analisis/importar_stock_0_COMPLETO.csv` (pasa a stock 0 los 3.988 productos con stock ilimitado; HMC confirmó que el stock real está en Finnegans) y después volver a traer las publicaciones en Finnegans. Siguen pendientes: 88 códigos que no están en el depósito del ERP, 9 SKU repetidos, `fia_230000092` sin SKU y 126 productos que no figuran en Finnegans. El detalle está en `lista_publicaciones/analisis/diagnostico_finnegans.csv`.
  - **Importación aplicada (2026-11-27).** Según `REPORT_FINAL`, quedaron 6 publicaciones con stock ilimitado y sin SKU. Cinco son productos duplicados cuyo identificador de URL solo cambia en mayúsculas o minúsculas (`itu_2608668145`, `itu_2608690562`, `itu_2608640886`, `fgp_58361`, `mun_00518771`): la importación actualizó solo uno de cada par. La sexta es `fia_230000092`, que tiene precio $0 y no tiene SKU. El reporte completo, exportado después, muestra **4.421 publicaciones: 4.333 vinculadas (4.328 con SKU), 87 con error de depósito y 1 sin vincular** (`fia_230000092`). Quedan dos cosas por revisar con HMC. Primero, solo 5 artículos tienen stock positivo en el ERP y solo 33 productos de la tienda tienen stock mayor a 0. Segundo, en 27 productos Tiendanube tiene stock y el ERP 0, y Finnegans no los corrige (ejemplo: `MUN_133.170.050`, 10 contra 0). Esos 27 se pasaron a 0 por CSV (`importar_stock_desincronizado_27.csv`).
  - **Precios (2026-11-27).** HMC confirmó que el "Precio ERP" es el precio final al público. Se armó `importar_precios_COMPLETO.csv` con 4.272 productos, que lleva el precio de Tiendanube al del ERP. Se dejaron afuera los 49 productos de **CAT (Catanese)**: el 63% tiene diferencias absurdas, como una palanca que pasaría de $4.833 a $620.589 o una lustradora de $2.684.253 a $5.848, lo que sugiere que los códigos de CAT no corresponden al mismo artículo en el ERP. Esto también podría afectar el stock de CAT. Están en `precios_CAT_a_revisar.csv`. Los 87 productos sin precio en el ERP conservan su precio actual.
  - **Verificado con `REPORT_20261127_1738` (2026-11-27 17:38).** De las 4.413 publicaciones, 4.327 están vinculadas y 86 tienen el error de depósito; ninguna tiene stock ilimitado. El stock coincide en todas, y el precio coincide en 4.278 (los 4.272 importados, más 5 que ya coincidían y `fia_230000092`). Solo difieren los 49 de CAT, y los 86 no tienen precio en el ERP. El inversor `fia_230000092` quedó vinculado con su precio. Después de una importación grande, el reporte de Finnegans tarda unos 70 minutos en reflejar los precios nuevos.
- [x] Conectar Instagram (2026-10-28). Las publicaciones ya se ven en la sección "Comunidad" del home y en la página Nosotros.
  - **Cómo se conectó:** con una app en Meta Developers, usando la API con inicio de sesión con Instagram y la cuenta de HMC como evaluadora. El token está cargado en Tiendanube, en Tienda online → Link de redes sociales → "Token de Instagram".
  - **⚠️ El token vence a los 60 días, cerca del 2026-12-27.** Cuando vence, las publicaciones dejan de verse sin aviso. Para renovarlo, entrar en Meta Developers → la app → Casos de uso → Personalizar → "2. Genera identificadores de acceso" → **Generar identificador**, y pegar el token nuevo en Tiendanube.
- [x] Conectar Google Analytics 4 (GA4) y Meta Pixel. GA4 está cargado por la integración nativa de Tiendanube (Configuración → Códigos externos, con ID de medición y secreto de Measurement Protocol). Meta está conectado por Canales de venta → Instagram y Facebook, que activa también la API de Conversiones. No se usa Google Tag Manager.
- [ ] Conectar Google Ads. **En curso:** Google Shopping (Merchant Center) ya está conectado desde Más canales de venta → Google Shopping. La etiqueta de conversión de compra la crea esa integración; no se cargan códigos externos ni Tag Manager. El inicio de sesión de Google se destrabó desactivando por 10 minutos la verificación de acceso desde la consola de Workspace. Falta completar la facturación de la cuenta de Google Ads con estos datos, que tiene que pasar HMC:
  - CUIT de la razón social que recibe las facturas.
  - Condición frente al IVA.
  - Campo "GRT": a confirmar qué dato pide.
  - Medio de pago: tarjeta de la empresa, que conviene que cargue alguien de HMC.

  El tipo de cuenta debe ser **Empresa**. Los datos fiscales no se pueden cambiar una vez guardados.
- [ ] Activar protecciones contra el robo de datos (copia de contenido, scraping).
- [ ] Actualizar el nombre "hmchub" en Google (perfil de empresa / resultados de búsqueda).
