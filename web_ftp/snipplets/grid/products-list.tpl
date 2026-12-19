{% set noFilterResult = "No tenemos resultados para tu búsqueda. Por favor, intentá con otros filtros." %}
{% set list_data_store = template == 'category' ? (category ? 'category-grid-' ~ category.id : 'category-grid') : 'search-grid' %}

{% if products or template == 'category' %}
    <div class="col" data-store="{{ list_data_store}}">
{% endif %}
    {% if products %}
        {# Catalog Toolbar with results count, sort trigger, and grid/list view switcher #}
        <div class="catalog-toolbar mb-4">
            <div class="catalog-results-count">
                <span class="js-catalog-count-default">{{ 'Mostrando' | translate }} <strong>{{ products_count }}</strong> {{ 'productos' | translate }}</span>
                <span class="js-catalog-count-offers" style="display: none;">
                    <i class="fa-solid fa-spinner fa-spin mr-2 text-primary"></i> {{ 'Buscando productos con descuento...' | translate }}
                </span>
            </div>
            
            <div class="catalog-toolbar-actions">
                <a href="#" class="catalog-sort-btn js-modal-open d-none d-md-inline-flex align-items-center" data-toggle="#sort-by">
                    {% include "snipplets/svg/sort.tpl" with { svg_custom_class: "icon-inline mr-2"} %}
                    <span>{{ 'Ordenar por' | translate }}</span>
                </a>

                <div class="catalog-view-modes d-none d-sm-flex">
                    <button type="button" class="view-mode-btn js-view-mode active" data-view="grid" title="{{ 'Vista en Grilla' | translate }}"><i class="fa-solid fa-border-all"></i></button>
                    <button type="button" class="view-mode-btn js-view-mode" data-view="list" title="{{ 'Vista en Lista' | translate }}"><i class="fa-solid fa-list"></i></button>
                </div>
            </div>
        </div>

        {% set is_real_cat = category and category.id and category.handle not in ['productos', 'todos-los-productos'] and category.name | lower not in ['productos', 'todos los productos', 'todo el catalogo', 'catalogo'] %}
        {% if has_applied_filters or is_real_cat or template == 'search' %}
            <div class="mb-3 d-flex justify-content-start align-items-center visible-when-content-ready js-active-filters-container {% if template == 'search' and not has_applied_filters %}d-none{% endif %}">
                {% include "snipplets/grid/filters.tpl" with {applied_filters: true} %}
            </div>
        {% endif %}

        <div id="offersScanStatus" class="offers-scan-status mb-4" style="display: none;" role="status" aria-live="polite">
            <div class="offers-scan-status-header">
                <span class="offers-scan-status-text">
                    <i class="fa-solid fa-spinner fa-spin mr-2 text-primary"></i>
                    <span class="js-offers-scan-label">{{ 'Buscando productos con descuento en el catálogo...' | translate }}</span>
                </span>
                <span class="offers-scan-status-progress js-offers-scan-progress"></span>
            </div>
            <div class="offers-scan-bar">
                <div class="offers-scan-bar-fill js-offers-scan-bar-fill" style="width: 10%;"></div>
            </div>
        </div>

        <div class="js-product-table row row-grid" data-total-pages="{{ pages.amount | default(1) }}" data-current-page="{{ pages.current | default(1) }}" data-next-page-url="{{ pages.next | default('') }}" data-is-last-page="{% if pages.is_last %}true{% else %}false{% endif %}">
            {% include 'snipplets/product_grid.tpl' %}
        </div>

        <div id="offersEmptyState" class="offers-empty-state my-4" style="display: none;">
            <div class="offers-empty-icon">
                <i class="fa-solid fa-tags"></i>
            </div>
            <h3 class="offers-empty-title">{{ 'No hay productos con descuento en este momento' | translate }}</h3>
            <p class="offers-empty-desc">
                {{ 'Actualmente no tenemos artículos con precio promocional activo. Explorá todo nuestro catálogo o consultá con nuestros asesores por cotizaciones especiales.' | translate }}
            </p>
            {% set whatsapp_offers_url = store.whatsapp ? store.whatsapp : 'https://wa.me/5492954696231' %}
            <div class="offers-empty-actions">
                <a href="{{ store.products_url | default('/productos') }}" class="btn btn-primary offers-empty-btn">
                    <i class="fa-solid fa-boxes-stacked mr-2"></i> {{ 'Ver todo el catálogo' | translate }}
                </a>
                <a href="{{ whatsapp_offers_url }}" target="_blank" rel="noopener" class="btn btn-outline-secondary offers-empty-btn">
                    <i class="fa-brands fa-whatsapp mr-2"></i> {{ 'Consultar por WhatsApp' | translate }}
                </a>
            </div>
        </div>

        {% if settings.pagination == 'infinite' %}
            {% set pagination_type_val = true %}
        {% else %}
            {% set pagination_type_val = false %}
        {% endif %}
        <div class="js-catalog-pagination-wrapper">
            {% include "snipplets/grid/pagination.tpl" with {infinite_scroll: pagination_type_val} %}
        </div>

        {# Technical Advice Assistance Banner #}
        {% set whatsapp_url = store.whatsapp ? store.whatsapp : 'https://wa.me/5492954696231' %}
        <div class="technical-assistance-banner mt-5">
            <div class="technical-assistance-content">
                <h3 class="technical-assistance-title mb-1">{{ '¿Necesitás asesoramiento sobre qué equipo elegir?' | translate }}</h3>
                <p class="technical-assistance-desc mb-0">{{ 'Nuestros técnicos te orientan según los requerimientos de tu obra o campo.' | translate }}</p>
            </div>
            <a href="{{ whatsapp_url }}" target="_blank" class="btn btn-primary technical-assistance-btn" rel="noopener">
                <i class="fa-brands fa-whatsapp mr-2"></i> {{ 'Hablar con un Asesor Técnico' | translate }}
            </a>
        </div>
    {% else %}
        {% if template == 'category' %}
            <div class="h6 text-center" data-component="filter.message">
                {{(has_filters_enabled ? noFilterResult : "Próximamente") | translate}}
            </div>
        {% elseif template == 'search' %}
            <h5 class="my-4 {% if has_applied_filters %}text-center{% endif %} {% if not has_applied_filters %}text-uppercase font-weight-normal{% endif %}">
                {{ ((has_applied_filters and query) or has_applied_filters ?  noFilterResult : "Escribilo de otra forma y volvé a intentar.") | translate }}
            </h5>
        {% endif %}
    {% endif %}
{% if products or template == 'category'%}
    </div>
{% endif %}

