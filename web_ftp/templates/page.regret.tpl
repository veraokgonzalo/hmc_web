{# /*============================================================================
  #Institutional Page: Derecho de Arrepentimiento (HMC HUB)
  Simple, unadorned legal information & cancellation request page (Argentina)
==============================================================================*/ #}

<div class="breadcrumbs-section">
	<div class="container">
		<div class="breadcrumb-list">
			<div class="breadcrumb-item"><a href="/">{{ "Inicio" | translate }}</a></div>
			<div class="breadcrumb-sep"><i class="fa-solid fa-chevron-right"></i></div>
			<div class="breadcrumb-item active">{{ "Derecho de Arrepentimiento" | translate }}</div>
		</div>
	</div>
</div>

<main class="regret-page visible-when-content-ready" id="regretPageLayout" style="padding: 32px 0 56px; background: #ffffff; color: #1f2937;">
	<div class="container" style="max-width: 760px; margin: 0 auto;">

		<h1 style="font-size: 1.85rem; font-weight: 700; color: #111827; margin-bottom: 12px; line-height: 1.25;">
			{{ "Derecho de Arrepentimiento" | translate }}
		</h1>
		<p style="font-size: 0.95rem; color: #4b5563; line-height: 1.6; margin-bottom: 28px; padding-bottom: 20px; border-bottom: 1px solid #e5e7eb;">
			{{ "Información sobre la revocación de aceptación en compras realizadas a distancia conforme a la legislación de la República Argentina." | translate }}
		</p>

		<section style="font-size: 0.95rem; line-height: 1.7; color: #374151; margin-bottom: 32px;">
			<h2 style="font-size: 1.15rem; font-weight: 700; color: #111827; margin: 0 0 8px;">
				{{ "1. Marco legal" | translate }}
			</h2>
			<p style="margin: 0 0 20px;">
				{{ "El derecho de arrepentimiento en las compras realizadas por medios electrónicos o a distancia se encuentra regulado en la República Argentina por el <strong>artículo 34 de la Ley N.º 24.240 de Defensa del Consumidor</strong>, los <strong>artículos 1110 a 1116 del Código Civil y Comercial de la Nación</strong> y la <strong>Resolución N.º 424/2020 de la Secretaría de Comercio Interior</strong>." | translate }}
			</p>

			<h2 style="font-size: 1.15rem; font-weight: 700; color: #111827; margin: 0 0 8px;">
				{{ "2. Plazo para ejercer el derecho (10 días corridos)" | translate }}
			</h2>
			<p style="margin: 0 0 20px;">
				{{ "El consumidor tiene derecho a revocar la aceptación de la compra dentro del plazo de <strong>diez (10) días corridos</strong> contados a partir de la fecha en que se entregue el bien o se celebre el contrato, lo último que ocurra, sin responsabilidad alguna y sin necesidad de indicar el motivo. Este derecho es irrenunciable. Si el vencimiento del plazo recayera en un día inhábil, se prorrogará hasta el primer día hábil siguiente." | translate }}
			</p>

			<h2 style="font-size: 1.15rem; font-weight: 700; color: #111827; margin: 0 0 8px;">
				{{ "3. Costos de devolución y reintegro del pago" | translate }}
			</h2>
			<p style="margin: 0 0 20px;">
				{{ "El ejercicio del derecho de arrepentimiento no implica gasto alguno para el consumidor. Conforme al artículo 34 de la Ley N.º 24.240 y al artículo 1115 del Código Civil y Comercial, los gastos de devolución o retiro del producto son a cargo del vendedor. Una vez recibido el producto y verificado su estado, se reintegrará el importe abonado utilizando el mismo medio de pago empleado en la operación." | translate }}
			</p>

			<h2 style="font-size: 1.15rem; font-weight: 700; color: #111827; margin: 0 0 8px;">
				{{ "4. Condiciones del producto a devolver" | translate }}
			</h2>
			<p style="margin: 0 0 20px;">
				{{ "Para hacer efectiva la devolución, el consumidor debe poner el bien a disposición del vendedor <strong>sin uso y en el mismo estado en que fue recibido</strong>, junto con su embalaje original, manuales, accesorios completos y factura o comprobante de compra." | translate }}
			</p>

			<h2 style="font-size: 1.15rem; font-weight: 700; color: #111827; margin: 0 0 8px;">
				{{ "5. Excepciones legales" | translate }}
			</h2>
			<p style="margin: 0 0 20px;">
				{{ "De acuerdo con el artículo 1116 del Código Civil y Comercial de la Nación, están exceptuados del derecho de revocación los bienes confeccionados conforme a las especificaciones suministradas por el consumidor o claramente personalizados, así como aquellos que por su naturaleza no puedan ser devueltos o puedan deteriorarse con rapidez." | translate }}
			</p>

			<h2 style="font-size: 1.15rem; font-weight: 700; color: #111827; margin: 0 0 8px;">
				{{ "6. Cómo solicitar el arrepentimiento y código de trámite" | translate }}
			</h2>
			<p style="margin: 0;">
				{{ "Podés iniciar la solicitud completando el formulario que se encuentra a continuación indicando tu número de orden. En cumplimiento de la Resolución N.º 424/2020, dentro de las 24 horas de recibida tu solicitud te informaremos por la misma vía el <strong>código de identificación de tu trámite</strong> y coordinaremos el retiro o envío del producto." | translate }}
			</p>
		</section>

		<section style="border-top: 1px solid #e5e7eb; padding-top: 28px;">
			<h2 style="font-size: 1.25rem; font-weight: 700; color: #111827; margin: 0 0 8px;" data-store="page-title">
				{{ "Formulario de solicitud de arrepentimiento" | translate }}
			</h2>
			<p style="font-size: 0.9rem; color: #4b5563; margin: 0 0 20px;" data-component="order-cancellation-disclaimer">
				{{ "Completá tus datos y el número de orden de la compra que deseás cancelar." | translate }}
				{% if is_order_cancellation and status_page_url_regret %}
					<br><a class="btn-link" href="{{ status_page_url_regret }}"><strong>{{ 'Ver detalle de la compra >' | translate }}</strong></a>
				{% endif %}
			</p>

			{% if contact %}
				{% if contact.success %}
					<div class="alert alert-success" data-component="order-cancellation-success-message" style="margin-bottom: 20px; padding: 14px 16px; border-radius: 6px; background: #f0fdf4; color: #166534; border: 1px solid #bbf7d0; font-size: 0.92rem;">
						<strong>{{ "¡Tu solicitud de arrepentimiento fue enviada!" | translate }}</strong>
						<p style="margin: 6px 0 0;">{{ "Nos pondremos en contacto con vos a la brevedad para informarte el seguimiento y coordinar la devolución." | translate }}</p>
						{% if last_order_id %}
							<p style="margin: 8px 0 0;"><strong>{{ "Tu código de trámite es" | translate }} #{{ last_order_id }}</strong></p>
						{% endif %}
					</div>
				{% else %}
					<div class="alert alert-danger" style="margin-bottom: 20px; padding: 14px 16px; border-radius: 6px; background: #fef2f2; color: #991b1b; border: 1px solid #fecaca; font-size: 0.92rem;">
						{{ "Por favor verificá tu nombre y correo electrónico para enviar la solicitud." | translate }}
					</div>
				{% endif %}
			{% endif %}

			<form action="/winnie-pooh" method="post" id="regretInquiryForm" class="contact-form js-winnie-pooh-form" data-store="contact-form">
				<div class="winnie-pooh hidden" style="display: none !important;">
					<label for="winnie-pooh">{{ "No completar este campo" | translate }}:</label>
					<input type="text" id="winnie-pooh" name="winnie-pooh">
				</div>
				<input type="hidden" name="type" value="order_cancellation" />

				<div style="margin-bottom: 16px;">
					<label for="regretName" style="display: block; font-size: 0.88rem; font-weight: 600; color: #111827; margin-bottom: 6px;">{{ "Nombre y apellido o Razón Social *" | translate }}</label>
					<input type="text" id="regretName" name="name" value="{{ contact.name }}" required style="width: 100%; min-height: 44px; padding: 10px 12px; border: 1px solid #d1d5db; border-radius: 6px; font-size: 0.95rem; color: #111827; background: #fff;">
				</div>

				<div style="display: grid; grid-template-columns: repeat(auto-fit, minmax(220px, 1fr)); gap: 16px; margin-bottom: 16px;">
					<div>
						<label for="regretEmail" style="display: block; font-size: 0.88rem; font-weight: 600; color: #111827; margin-bottom: 6px;">{{ "Correo electrónico *" | translate }}</label>
						<input type="email" id="regretEmail" name="email" value="{{ contact.email }}" required style="width: 100%; min-height: 44px; padding: 10px 12px; border: 1px solid #d1d5db; border-radius: 6px; font-size: 0.95rem; color: #111827; background: #fff;">
					</div>
					<div>
						<label for="regretPhone" style="display: block; font-size: 0.88rem; font-weight: 600; color: #111827; margin-bottom: 6px;">{{ "Teléfono de contacto *" | translate }}</label>
						<input type="tel" id="regretPhone" name="phone" value="{{ contact.phone }}" required style="width: 100%; min-height: 44px; padding: 10px 12px; border: 1px solid #d1d5db; border-radius: 6px; font-size: 0.95rem; color: #111827; background: #fff;">
					</div>
				</div>

				<div style="margin-bottom: 20px;">
					<label for="regretMessage" style="display: block; font-size: 0.88rem; font-weight: 600; color: #111827; margin-bottom: 6px;">{{ "Número de orden y productos incluidos en la compra *" | translate }}</label>
					<textarea id="regretMessage" name="message" rows="4" placeholder="{{ 'Ej.: Orden #1045 - Solicito ejercer el derecho de arrepentimiento.' | translate }}" required style="width: 100%; padding: 10px 12px; border: 1px solid #d1d5db; border-radius: 6px; font-size: 0.95rem; color: #111827; background: #fff;">{{ contact.message }}</textarea>
				</div>

				<button type="submit" name="contact" class="btn btn-primary" style="min-height: 46px; padding: 10px 24px; font-size: 0.95rem; font-weight: 600; border-radius: 6px;">
					{{ "Solicitar arrepentimiento de compra" | translate }}
				</button>
			</form>

			<div style="margin-top: 28px; padding-top: 16px; border-top: 1px solid #f3f4f6; font-size: 0.85rem; color: #6b7280; line-height: 1.6;">
				<p style="margin: 0;">
					<strong>{{ "Atención al consumidor HMC HUB:" | translate }}</strong>
					{{ store.address ? store.address : "Av. Circunvalación Santiago Marzo (Norte) 171, Santa Rosa, La Pampa, Argentina." }}
					{% if store.email %} · <a href="mailto:{{ store.email }}" style="color: #374151; text-decoration: underline;">{{ store.email }}</a>{% endif %}
				</p>
			</div>
		</section>

	</div>
</main>
