{#/*============================================================================
    #Specific store JS functions: product variants, cart, shipping, etc
==============================================================================*/#}

{#/*============================================================================

	Table of Contents

	#Lazy load
	#Notifications and tooltips
	#Modals
	#Cards
	#Accordions
	#Transitions
	#Header and nav
		// Header
		// Nav
	#Sliders
		// Home slider
		// Products slider
		// Main categories
		// Brands slider
		// Product related
		// Banner services slider
	#Social
		// Youtube video
	#Product grid
		// Fixed category controls
		// Filters
		// Product item slider
		// Infinite scroll
		// Quickshop
	#Product detail functions
		// Installments
		// Change Variant
		// Submit to contact form
		// Product labels on variant change
		// Color and size variants change
		// Custom mobile variants change
		// Submit to contact
		// Product slider
		// Pinterest sharing
		// Add to cart
		// Product quantity
	#Cart
		// Toggle cart 
		// Add to cart
		// Cart quantitiy changes
		// Empty cart alert
	#Shipping calculator
		// Select and save shipping function
		// Calculate shipping function
		// Calculate shipping by submit
		// Shipping and branch click
		// Select shipping first option on results
		// Toggle more shipping options
		// Calculate shipping on page load
		// Shipping provinces
		// Change store country
	#Forms
	#Footer
	#Empty placeholders

==============================================================================*/#}

// Move to our_content
window.urls = {
    "shippingUrl": "{{ store.shipping_calculator_url | escape('js') }}"
}

{#/*============================================================================
  #Lazy load
==============================================================================*/ #}

document.addEventListener('lazybeforeunveil', function(e){
    if ((e.target.parentElement) && (e.target.nextElementSibling)) {
        var parent = e.target.parentElement;
        var sibling = e.target.nextElementSibling;
        if (sibling.classList.contains('js-lazy-loading-preloader')) {
            sibling.style.display = 'none';
            parent.style.display = 'block';
        }
    }
});


window.lazySizesConfig = window.lazySizesConfig || {};
lazySizesConfig.hFac = 0.4;


DOMContentLoaded.addEventOrExecute(() => {

	{#/*============================================================================
	  #Notifications and tooltips
	==============================================================================*/ #}

    {# /* // Close notification and tooltip */ #}

    jQueryNuvem(".js-notification-close, .js-tooltip-close").on( "click", function(e) {
        e.preventDefault();
        jQueryNuvem(e.currentTarget).closest(".js-notification, .js-tooltip").hide();
    });

    {# /* // Open tooltip */ #}

    jQueryNuvem(document).on("click", ".js-tooltip-icon", function(e) {
        e.preventDefault();
        jQueryNuvem(this).next(".js-tooltip").show();
    });

    {# Notifications variables #}

    var $notification_status_page = jQueryNuvem(".js-notification-status-page");
    var $fixed_bottom_button = jQueryNuvem(".js-btn-fixed-bottom");
    
	{# /* // Follow order status notification */ #}
    
    if ($notification_status_page.length > 0){
        if (LS.shouldShowOrderStatusNotification($notification_status_page.data('url'))){
            $notification_status_page.show();
        };
        jQueryNuvem(".js-notification-status-page-close").on( "click", function(e) {
            e.preventDefault();
            LS.dontShowOrderStatusNotificationAgain($notification_status_page.data('url'));
        });
    }

    {# /* // Cart notification: Dismiss notification */ #}

    jQueryNuvem(".js-cart-notification-close").on("click", function(){
        jQueryNuvem(".js-alert-added-to-cart").removeClass("notification-visible").addClass("notification-hidden");
        setTimeout(function(){
            jQueryNuvem('.js-cart-notification-item-img').attr('src', '');
            jQueryNuvem(".js-alert-added-to-cart").hide();
        },2000);
    });

    {% if not settings.head_fix_desktop %}

        {# /* // Add to cart notification on non fixed header */ #}
        if (window.innerWidth > 768) {
            var adBarHeight = jQueryNuvem(".js-adbar").outerHeight();
            var logoBarHeight = jQueryNuvem(".js-nav-logo-bar").outerHeight();
            var fixedNotificationPosition = adBarHeight + logoBarHeight; 
            var $addedToCartNotification = jQueryNuvem(".js-alert-added-to-cart");

            $addedToCartNotification.css("top", fixedNotificationPosition.toString() + 'px').css("marginTop", "-1px");

            !function () {
                window.addEventListener("scroll", function (e) {
                    if (window.pageYOffset == 0) {
                        $addedToCartNotification.css("top" , fixedNotificationPosition.toString() + 'px').css("marginTop", "-10px");;
                    } else {
                        $addedToCartNotification.css("top" , "30px");
                    }
                });
            }();
        }

    {% endif %}

    {% if not params.preview %}

        {# /* // Cookie banner notification */ #}

        const footerLegal = jQueryNuvem(".js-footer-legal");

        restoreNotifications = function(){

            // Whatsapp button position
            if (window.innerWidth < 768) {
                $fixed_bottom_button.css("marginBottom", "10px");
            }

            {# Restore notifications when Cookie Banner is closed #}

            footerLegal.removeAttr("style");
        };

        if (!window.cookieNotificationService.isAcknowledged()) {
            jQueryNuvem(".js-notification-cookie-banner").show();

            {# Offset to show legal footer #}
            
            const cookieBannerHeight = jQueryNuvem(".js-notification-cookie-banner").outerHeight();
            footerLegal.css("paddingBottom", cookieBannerHeight + 10 + "px");

            {# Whatsapp button position #}

            $fixed_bottom_button.css("marginBottom", "65px");

            if (window.innerWidth > 768) {
                $fixed_bottom_button.css("marginBottom", "50px");
            }

        }

        jQueryNuvem(".js-acknowledge-cookies").on( "click", function(e) {
            window.cookieNotificationService.acknowledge();

            footerLegal.removeAttr("style");
            restoreNotifications();
        });

    {% endif %}

    {#/*============================================================================
      #Modals
    ==============================================================================*/ #}

    {% if settings.quick_shop %}

        restoreQuickshopForm = function(){

            {# Restore form to item when quickshop closes #}

            {# Clean quickshop modal #}

            jQueryNuvem("#quickshop-modal .js-item-product").removeClass("js-swiper-slide-visible js-item-slide");
            jQueryNuvem("#quickshop-modal .js-quickshop-container").attr( { 'data-variants' : '' , 'data-quickshop-id': '' } );
            jQueryNuvem("#quickshop-modal .js-item-product").attr('data-product-id', '');

            {# Wait for modal to become invisible before removing form #}
            
            setTimeout(function(){
                var $quickshop_form = jQueryNuvem("#quickshop-form").find('.js-product-form');
                var $item_form_container = jQueryNuvem(".js-quickshop-opened").find(".js-item-variants");
                
                $quickshop_form.detach().appendTo($item_form_container);
                jQueryNuvem(".js-quickshop-opened").removeClass("js-quickshop-opened");
                jQueryNuvem("#quickshop-modal .js-quickshop-img").attr('srcset', '');
            },350);

        };

    {% endif %}

    {# Reset al open searches when closing a modal #}

    resetSearchBox = function(){

        {# Reset al open searches when closing a modal #}
        
        jQueryNuvem(".js-search-input").val("");
        jQueryNuvem(".js-search-form-suggestions").hide();

        const empty_search = jQueryNuvem(".js-empty-search");
        const empty_submit = jQueryNuvem(".js-search-input-submit");

        empty_search.fadeOut(100);
        empty_submit.fadeIn(100);

    };

    {# Full screen mobile modals back events #}

    if (window.innerWidth < 768) {

        {# Clean url hash function #}

        cleanURLHash = function(){
            const uri = window.location.toString();
            const clean_uri = uri.substring(0, uri.indexOf("#"));
            window.history.replaceState({}, document.title, clean_uri);
        };

        {# Go back 1 step on browser history #}

        goBackBrowser = function(){
            cleanURLHash();
            history.back();
        };

        {# Clean url hash on page load: All modals should be closed on load #}

        if(window.location.href.indexOf("modal-fullscreen") > -1) {
            cleanURLHash();
        }

        {# Open full screen modal and url hash #}

        jQueryNuvem(document).on("click", ".js-fullscreen-modal-open", function(e) {
            e.preventDefault();
            var modal_url_hash = jQueryNuvem(this).data("modalUrl");
            window.location.hash = modal_url_hash;
        });

        {# Close full screen modal: Remove url hash #}

        jQueryNuvem(document).on("click", ".js-fullscreen-modal-close", function(e) {
            e.preventDefault();
            goBackBrowser();
        });

        {# Hide panels or modals on browser backbutton #}

        window.onhashchange = function() {
            if(window.location.href.indexOf("modal-fullscreen") <= -1) {

                {# Close opened modal #}

                if(jQueryNuvem(".js-fullscreen-modal").hasClass("modal-show")){

                    {# Remove body lock only if a single modal is visible on screen #}

                    if(jQueryNuvem(".js-modal.modal-show").length == 1){
                        jQueryNuvem("body").removeClass("overflow-none");
                    }
                    var $opened_modal = jQueryNuvem(".js-fullscreen-modal.modal-show");
                    var $opened_modal_overlay = $opened_modal.prev();

                    $opened_modal.removeClass("modal-show");
                    setTimeout(() => $opened_modal.hide(), 500);
                    $opened_modal_overlay.fadeOut(500);

                    {# Reset al open searches when closing a modal #}
        
                    resetSearchBox();

                    {% if settings.quick_shop %}
                        restoreQuickshopForm();
                    {% endif %}

                }
            }
        }

    }

    modalOpen = function(modal_id, openType){

        var $overlay_id = jQueryNuvem('.js-modal-overlay[data-modal-id="' + modal_id + '"]');

        if (jQueryNuvem(modal_id).hasClass("modal-show")) {
            {# If modal is already opened, close it #}
            if(jQueryNuvem(".js-modal.modal-show").length == 1){
                jQueryNuvem("body").removeClass("overflow-none");
            }
            let modal = jQueryNuvem(modal_id).removeClass("modal-show");
            setTimeout(() => modal.hide(), 500);
        } else {

            {# Lock body scroll if there is no modal visible on screen #}
            
            if(!jQueryNuvem(".js-modal.modal-show").length){
                jQueryNuvem("body").addClass("overflow-none move-right");
            }

            jQueryNuvem(modal_id).detach().appendTo("body");
            jQueryNuvem(modal_id).show().addClass("modal-show");
            
            {# Show overlay for all modals or tab modals only in desktop #}
            if (((jQueryNuvem(modal_id).hasClass("js-modal-overlay-md")) && (window.innerWidth > 768)) || (!jQueryNuvem(modal_id).hasClass("js-modal-overlay-md"))) {
                $overlay_id.fadeIn(400);
                $overlay_id.detach().insertBefore(modal_id);
            }
        }

        {# Add url hash to full screen modal if it is opened without click #}

        if(openType == 'openFullScreenWithoutClick' && window.innerWidth < 768 && jQueryNuvem(modal_id).hasClass("js-fullscreen-modal")){
            var modal_url_hash = jQueryNuvem(modal_id).data("modalUrl");
            window.location.hash = modal_url_hash;
        }

    };

    jQueryNuvem(document).on("click", ".js-modal-open", function(e) {
        e.preventDefault(); 
        const modal_id = jQueryNuvem(this).data('toggle');
        modalOpen(modal_id);
    });

    jQueryNuvem(document).on("click", ".js-modal-close", function(e) {
        e.preventDefault();

        {# Remove body lock only if a single modal is visible on screen #}

        if(jQueryNuvem(".js-modal.modal-show").length == 1){
            jQueryNuvem("body").removeClass("overflow-none");
        }
        var $modal = jQueryNuvem(this).closest(".js-modal");
        var modal_id = $modal.attr('id');
        var $overlay_id = jQueryNuvem('.js-modal-overlay[data-modal-id="#' + modal_id + '"]');
        $modal.removeClass("modal-show");
        setTimeout(() => $modal.hide(), 500);
        $overlay_id.fadeOut(500);
        
        {# Close full screen modal: Remove url hash #}

        if ((window.innerWidth < 768) && (jQueryNuvem(this).hasClass("js-fullscreen-modal-close") || jQueryNuvem(this).closest(".js-fullscreen-modal").length)) {
            goBackBrowser();
        }

        {# Reset al open searches when closing a modal #}

        resetSearchBox();

        {% if settings.quick_shop %}
            restoreQuickshopForm();
        {% endif %}

    });

    jQueryNuvem(document).on("click", ".js-modal-overlay", function(e) {
        e.preventDefault();

        {# Remove body lock only if a single modal is visible on screen #}

        if(jQueryNuvem(".js-modal.modal-show").length <= 1){
            jQueryNuvem("body").removeClass("overflow-none move-right");
        }

        var modal_id = jQueryNuvem(this).data('modalId');
        let modal = jQueryNuvem(modal_id).removeClass("modal-show");
        setTimeout(() => modal.hide(), 500);
        jQueryNuvem(this).fadeOut(500);

        {# Reset al open searches when closing a modal #}
        
        resetSearchBox();

        {% if settings.quick_shop %}
            restoreQuickshopForm();
        {% endif %}

        if (window.location.hash && window.location.hash.indexOf("modal-fullscreen") > -1) {
            cleanURLHash();
        }
    });

    {% if template == 'home' and settings.home_promotional_popup %}

        {# /* // Home popup and newsletter popup */ #}

        jQueryNuvem('#news-popup-form').on("submit", function () {
            jQueryNuvem(".js-news-spinner").show();
            jQueryNuvem(".js-news-popup-submit").prop("disabled", true);
        });

        LS.newsletter('#news-popup-form-container', '#home-modal', '{{ store.contact_url | escape('js') }}', function (response) {
            jQueryNuvem(".js-news-spinner").hide();
            jQueryNuvem(".js-news-popup-submit").show();
            var selector_to_use = response.success ? '.js-news-popup-success' : '.js-news-popup-failed';
            let newPopupAlert = jQueryNuvem(this).find(selector_to_use).fadeIn(100);
            setTimeout(() => newPopupAlert.fadeOut(500), 4000);
            if (jQueryNuvem(".js-news-popup-success").css("display") == "block") {
                setTimeout(function () {
                    jQueryNuvem('[data-modal-id="#home-modal"]').fadeOut(500);
                    let homeModal = jQueryNuvem("#home-modal").removeClass("modal-show");
                    setTimeout(() => homeModal.hide(), 500);
                }, 2500);
            }
            jQueryNuvem(".js-news-popup-submit").prop("disabled", false);
        });

        var callback_show = function(){
            {% if store.whatsapp %}
                jQueryNuvem('.js-btn-fixed-bottom').fadeOut(500);
            {% endif %}
            jQueryNuvem("#home-modal").detach().appendTo("body").show().addClass("modal-show");
        }
        var callback_hide = function(){
            let homeModal = jQueryNuvem("#home-modal").removeClass("modal-show");
            setTimeout(() => homeModal.hide(), 500);
        }

        {% if store.whatsapp %}
            jQueryNuvem("#home-modal .js-modal-close").on("click", function (e) {
                e.preventDefault();
                jQueryNuvem('.js-btn-fixed-bottom').fadeIn(500);
            });
        {% endif %}

        LS.homePopup({
            selector: "#home-modal",
            mobile_max_pixels: 0,
            timeout: 10000
        }, callback_hide, callback_show);

    {% endif %}

    {#/*============================================================================
      #Cards
    ==============================================================================*/ #}
    jQueryNuvem(document).on("click", ".js-card-collapse-toggle", function(e) {
        e.preventDefault();
        var parent = jQueryNuvem(this).closest(".js-card-collapse");
        parent.find(".js-card-collapse-toggle").toggleClass('active');
        parent.toggleClass('active');
    });

    {#/*============================================================================
      #Accordions
    ==============================================================================*/ #}

    function toggleAccordion(selector){
        if(jQueryNuvem(selector).hasClass("js-accordion-show-only")){
            jQueryNuvem(selector).hide();
        }else{
            jQueryNuvem(selector).find(".js-accordion-toggle-inactive").toggle();
            jQueryNuvem(selector).find(".js-accordion-toggle-active").toggle();
        }
        var container = jQueryNuvem(selector).closest(".js-accordion-container");
        container.toggleClass("active");
        var expanded = jQueryNuvem(selector).attr("aria-expanded") === "true";
        jQueryNuvem(selector).attr("aria-expanded", !expanded);
        container.find(".js-accordion-content").first().slideToggle("fast");
    }

    jQueryNuvem(document).on("click", ".js-accordion-toggle", function(e) {
        e.preventDefault();
        toggleAccordion(this);
    });

    if(window.innerWidth < 768){
        jQueryNuvem(document).on("click", ".js-accordion-toggle-mobile", function(e) {
            e.preventDefault();
            toggleAccordion(this);
        });
        jQueryNuvem(".js-accordion-content-mobile").hide();
    }else{
        jQueryNuvem(".js-accordion-toggle-mobile").css("cursor" , "default").removeAttr('href');
    }

    jQueryNuvem(document).on("submit", "#contact-form", function() {
        var inquirySelect = jQueryNuvem(this).find("#inquiry_type");
        var messageArea = jQueryNuvem(this).find("textarea[name='message']");
        if (inquirySelect.length && inquirySelect.val() && messageArea.length) {
            var selectedText = inquirySelect.find("option:selected").text();
            var currentVal = messageArea.val();
            if (currentVal.indexOf("[Motivo:") === -1) {
                messageArea.val("[Motivo: " + selectedText + "]\n\n" + currentVal);
            }
        }
    });

    {#/*============================================================================
      #Transitions
    ==============================================================================*/ #}

    const inViewport = (entries, observer) => {
      entries.forEach(entry => {
        if (entry.isIntersecting && !entry.target.observed) {
          entry.target.classList.add("is-inViewport");
          entry.target.observed = true;
        }
      });
    };

    // Attach observer to every [data-transition] element:
    const ELs_inViewport = document.querySelectorAll('[data-transition]');
    ELs_inViewport.forEach(EL => {
      EL.observed = false; // Initialize the observed flag for each element
      const Obs = new IntersectionObserver(inViewport);
      Obs.observe(EL);
    });

	{#/*============================================================================
      #Header and nav
    ==============================================================================*/ #}

    {# /* // Adbar slider */ #}

    {% set adbarMessage01 = settings.ad_bar_01_text %}
    {% set adbarMessage02 = settings.ad_bar_02_text %}
    {% set adbarMessage03 = settings.ad_bar_03_text %}
    {% set adbarMultipleMessages = (adbarMessage01 and adbarMessage02) or (adbarMessage01 and adbarMessage03) or (adbarMessage02 and adbarMessage03) %}
    {% set adbarMessages = adbarMessage01 or adbarMessage02 or adbarMessage03 %}
    {% set hasAdbar = settings.ad_bar and (adbarMessages or 'adbar_img_mobile.jpg' | has_custom_image or 'adbar_img_desktop.jpg' | has_custom_image) %}

    {% if settings.ad_bar and adbarMultipleMessages %}

        var adbarAutoplayVal = {% if settings.adbar_auto and adbarMultipleMessages %}{delay: 5000,}{% else %}false{% endif %};

        createSwiper('.js-swiper-adbar', {
            loop: true,
            autoplay: adbarAutoplayVal,
            slidesPerView: 1,
            navigation: {
                nextEl: '.js-swiper-adbar-next',
                prevEl: '.js-swiper-adbar-prev',
            },
        });

    {% endif %}

    {# /* // Nav */ #}

    {# Nav subitems hamburger #}

    jQueryNuvem(".js-toggle-menu-panel").click(function (e) {
        e.preventDefault();
        jQueryNuvem(this).next(".js-menu-panel").show().addClass("nav-list-panel-show");
    });

    jQueryNuvem(".js-toggle-menu-back").click(function (e) {
        e.preventDefault();
        var $panel_to_change = jQueryNuvem(this).closest(".js-menu-panel");
        $panel_to_change.removeClass("nav-list-panel-show");
         setTimeout(function(){
            $panel_to_change.hide();
        },600);
    });

    closeHamburgerSubpanels = function() {
        jQueryNuvem("#nav-hamburger").addClass("modal-transition-fast");
        jQueryNuvem(".js-menu-panel").removeClass("nav-list-panel-show");
        
         setTimeout(function(){
            jQueryNuvem(".js-menu-panel").hide();
            jQueryNuvem("#nav-hamburger").removeClass("modal-transition-fast");
        },1000);
    };

    jQueryNuvem(".js-toggle-menu-close, .js-modal-overlay[data-modal-id='#nav-hamburger'").click(function () {
        closeHamburgerSubpanels();
    });

    {# Nav subitems desktop #}

    var win_height = window.innerHeight;
    var head_height = jQueryNuvem(".js-head-main").height();

    jQueryNuvem(".js-desktop-dropdown").css('maxHeight', (win_height - head_height - 50).toString() + 'px');

    jQueryNuvem(".js-item-subitems-desktop").on("mouseenter", function (e) {
        jQueryNuvem(e.currentTarget).addClass("active");
    }).on("mouseleave", function(e) {
        jQueryNuvem(e.currentTarget).removeClass("active");
    });

    jQueryNuvem(".js-nav-main-item").on("mouseenter", function (e) {
        jQueryNuvem('.js-nav-desktop-list').children(".selected").removeClass("selected");
        jQueryNuvem(e.currentTarget).addClass("selected");
    }).on("mouseleave", function(e) {
        const self = jQueryNuvem(this);
        setTimeout(function(){
            self.removeClass("selected");
        },500);
    });

    jQueryNuvem(".js-nav-desktop-list-arrow").on("mouseenter", function (e) {
        jQueryNuvem('.js-desktop-nav-item').removeClass("selected");
    });

     {# Nav desktop scroller #}

    {% set desktop_nav_fixed_width = settings.category_item or (settings.head_informative_banner_01_show or settings.head_informative_banner_02_show) %}

    var menuContainer = jQueryNuvem('.js-nav-desktop-list').first(el => el.offsetWidth);
    var headerMenuBarContainer = jQueryNuvem('.js-menu-and-banners-row').first(el => el.offsetWidth);
    var headerBannerContainer = 0;
    var menuCategoriesContainer = 0;

    {% if settings.head_informative_banner_01_show or settings.head_informative_banner_02_show %}
        var headerBannerContainer = jQueryNuvem('.js-head-banners-col').first(el => el.offsetWidth);
    {% endif %}
    {% if settings.category_item %}
        var menuCategoriesContainer = jQueryNuvem('.js-desktop-nav-categories').first(el => el.offsetWidth);
    {% endif %}

    {% if desktop_nav_fixed_width %}
        var menuColWidth = (headerMenuBarContainer - 51) - menuCategoriesContainer - headerBannerContainer;
    {% endif %}

    var menuItems = 0;

    jQueryNuvem('.js-nav-desktop-list > .js-desktop-nav-item').each(function(el) {
        menuItems +=  jQueryNuvem(el).first(el => el.offsetWidth);
    });

    jQueryNuvem(".js-nav-desktop-list").on("scroll", function() {
        var position = jQueryNuvem('.js-nav-desktop-list').prop("scrollLeft");
        if(position == 0) {
            jQueryNuvem(".js-nav-desktop-list-arrow-left").addClass('disable');
        } else {
            jQueryNuvem(".js-nav-desktop-list-arrow-left").removeClass('disable');
        }
        if(position == ( menuItems - menuContainer )) {
            jQueryNuvem(".js-nav-desktop-list-arrow-right").addClass('disable');
        } else {
            jQueryNuvem(".js-nav-desktop-list-arrow-right").removeClass('disable');
        }
    }); 
    
    if (menuContainer < menuItems) {
        jQueryNuvem('.js-nav-desktop-list').addClass('nav-desktop-with-scroll');
        jQueryNuvem('.js-nav-desktop-list-arrow').show();
        {% if desktop_nav_fixed_width %}
            jQueryNuvem(".js-desktop-nav-col").css("width" , menuColWidth.toString() + 'px');
        {% endif %}
    }

    {# Show nav row once columns layout are ready #}

    jQueryNuvem(".js-menu-and-banners-row").css("visibility" , "visible").css("height" , "auto").css("overflow" , "initial");

    jQueryNuvem('.js-nav-desktop-list-arrow-right').on("click", function() {
        var posL = jQueryNuvem('.js-nav-desktop-list').prop("scrollLeft") + 400;
        jQueryNuvem('.js-nav-desktop-list').each((el) => el.scroll({ left: posL, behavior: 'smooth' }));
    });
    jQueryNuvem('.js-nav-desktop-list-arrow-left').on("click", function() {
        var posR = jQueryNuvem('.js-nav-desktop-list').prop("scrollLeft") - 400;
        jQueryNuvem('.js-nav-desktop-list').each((el) => el.scroll({ left: posR, behavior: 'smooth' }));
    });

    {# Avoid megamenu dropdown flickering when mouse leave #}

    jQueryNuvem(".js-desktop-dropdown").on("mouseleave", function (e) {
        const self = jQueryNuvem(this);
        self.css("pointer-events" , "none");
        setTimeout(function(){
            self.css("pointer-events" , "initial");
        },1000);
    });

    {# Focus search #}

    const search_input = jQueryNuvem(".js-search-input");

    jQueryNuvem(".js-search-button").on("click", function (e) {
        setTimeout(function(){
            search_input.val('').each(el => el.focus());
        },10);
    });

    {# /* // Header */ #}

    var $category_controls = jQueryNuvem(".js-category-controls");

    {# Fixed nav #}

    {% set has_only_mobile_with_fixed_nav =  not settings.head_fix_desktop %}

    {% if has_only_mobile_with_fixed_nav %}
        if (window.innerWidth < 768) {
    {% endif %}

        {# Slim header on scroll #}

        {% set adbarImagesOnly = 'adbar_img_desktop.jpg' | has_custom_image or 'adbar_img_mobile.jpg' | has_custom_image %}
        {% set adbarImageMobileOnly = 'adbar_img_mobile.jpg' | has_custom_image and not 'adbar_img_desktop.jpg' | has_custom_image %}
        {% set adbarImageDesktopOnly = 'adbar_img_desktop.jpg' | has_custom_image and not 'adbar_img_mobile.jpg' | has_custom_image %}
        {% set adbarWithoutMessages = settings.ad_bar and not adbarMessages and adbarImagesOnly %}

        var topbarHeight = jQueryNuvem(".js-adbar").outerHeight();

        window.addEventListener("scroll", function() {

            var scrolledPosition = window.pageYOffset;

            var header = jQueryNuvem(".js-head-main");
            var navbarHeight = header.outerHeight();

            {# Recalculate topbar height in case image has not loaded yet and result is 0 #}

            {% if adbarWithoutMessages %}
                {% if adbarImageMobileOnly %}
                    if (window.innerWidth < 768) {
                {% elseif adbarImageDesktopOnly %}
                    if (window.innerWidth > 768) {
                {% endif %}
                        if (topbarHeight == 0) {
                            topbarHeight = jQueryNuvem(".js-adbar").outerHeight();
                        }
                {% if adbarImageMobileOnly or adbarImageDesktopOnly %}
                    }
                {% endif %}
            {% endif %}

            if (scrolledPosition > navbarHeight) {
                header.addClass('compress').css('top', -topbarHeight + 'px' );
                {% if template == 'category' or template == 'search' %}
                    if (window.innerWidth < 768) {
                        setTimeout(function(){
                            offsetCategories();
                        },300);
                    }
                {% endif %}
            } else {
                header.removeClass('compress').css("top", "0px");
                {% if template == 'category' or template == 'search' %}
                    if (window.innerWidth < 768) {
                        setTimeout(function(){
                            offsetCategories();
                        },300);
                    }
                {% endif %}
            }
        });
        
    {% if has_only_mobile_with_fixed_nav %}
        }
    {% endif %} 


    {# /* // Lang select */ #}


    changeLang = function(element) {
        var selected_country_url = element.find("option").filter((el) => el.selected).attr("data-country-url");
        location.href = selected_country_url;
    };

    jQueryNuvem('.js-lang-select').on("change", function (e) {
        lang_select_option = jQueryNuvem(this);

        changeLang(lang_select_option);
    });

	{#/*============================================================================
	  #Sliders
	==============================================================================*/ #}

    {% set theme_editor = params.preview %}
    {% set columns_desktop = settings.grid_columns_desktop %}
    {% set columns_mobile = settings.grid_columns_mobile %}
    var slidesPerViewDesktopVal = {% if columns_desktop == 5 %}5{% else %}4{% endif %};
    var slidesPerViewMobileVal = {% if columns_mobile == 1 %}1.15{% else %}2.25{% endif %};
    var itemSwiperSpaceBetween = 15;

    {# Hide arrow controls when swiper is not swipable #}

    hideSwiperControls = function(elemPrev, elemNext) {
        if((jQueryNuvem(elemPrev).hasClass("swiper-button-disabled") && jQueryNuvem(elemNext).hasClass("swiper-button-disabled"))){
            jQueryNuvem(elemPrev).remove();
            jQueryNuvem(elemNext).remove();
        }
    };

	{% if template == 'home' %}

		{# /* // Home slider */ #}


        var width = window.innerWidth;
        if (width > 767) {
            var slider_autoplay = {delay: 6000,};
        } else {
            var slider_autoplay = false;
        }

        window.homeSlider = {
            getAutoRotation: function() {
                return slider_autoplay;
            },
            updateSlides: function(slides) {

                {% set has_mobile_slider = settings.toggle_slider_mobile and settings.slider_mobile and settings.slider_mobile is not empty %}

                if(!slides.length){
                    jQueryNuvem(".js-home-main-slider-container").addClass("hidden");
                    jQueryNuvem(".js-home-empty-slider-container").removeClass("hidden");
                    jQueryNuvem(".js-home-mobile-slider-visibility").removeClass("d-md-none");
                    {% if has_mobile_slider %}
                        jQueryNuvem(".js-home-main-slider-visibility").removeClass("d-none d-md-block");
                        homeMobileSwiper.update();
                    {% endif %}
                }else{
                    jQueryNuvem(".js-home-main-slider-container").removeClass("hidden");
                    jQueryNuvem(".js-home-empty-slider-container").addClass("hidden");
                    jQueryNuvem(".js-home-mobile-slider-visibility").addClass("d-md-none");
                    {% if has_mobile_slider %}
                        jQueryNuvem(".js-home-main-slider-visibility").addClass("d-none d-md-block");
                    {% endif %}
                }
            },
            changeAutoRotation: function(){

            },
        };

        var preloadImagesValue = false;
        var lazyValue = true;
        var loopValue = true;
        var paginationClickableValue = true;

        function arrowsColor() {
            if(jQueryNuvem(".js-home-slider").find('.swiper-slide-active').hasClass("swiper-light")){
                jQueryNuvem(".js-swiper-home-arrows").addClass("swiper-arrows-light");
            } else {
                jQueryNuvem(".js-swiper-home-arrows").removeClass("swiper-arrows-light");
            }
        }

        var homeSwiper = null;
        createSwiper(
            '.js-home-slider', {
                preloadImages: preloadImagesValue,
                lazy: lazyValue,
                {% if settings.slider | length > 1 %}
                    loop: loopValue,
                {% endif %}
                autoplay: slider_autoplay,
                observer: true,
                pagination: {
                    el: '.js-swiper-home-pagination',
                    clickable: paginationClickableValue,
                },
                navigation: {
                    nextEl: '.js-swiper-home-next',
                    prevEl: '.js-swiper-home-prev',
                },
                on: {
                  init: arrowsColor,
                  slideChangeTransitionEnd: arrowsColor,
                },
            },
            function(swiperInstance) {
                window.homeSwiper = swiperInstance;
            }
        );

        function arrowsMobileColor() {
            if(jQueryNuvem(".js-home-slider-mobile").find('.swiper-slide-active').hasClass("swiper-light")){
                jQueryNuvem(".js-swiper-home-arrows").addClass("swiper-arrows-light");
            } else {
                jQueryNuvem(".js-swiper-home-arrows").removeClass("swiper-arrows-light");
            }
        }

        var homeMobileSwiper = null;
        createSwiper(
            '.js-home-slider-mobile', {
                preloadImages: preloadImagesValue,
                lazy: lazyValue,
                {% if settings.slider_mobile | length > 1 %}
                    loop: loopValue,
                {% endif %}
                autoplay: slider_autoplay,
                observer: true,
                pagination: {
                    el: '.js-swiper-home-pagination-mobile',
                    clickable: paginationClickableValue,
                },
                navigation: {
                    nextEl: '.js-swiper-home-next-mobile',
                    prevEl: '.js-swiper-home-prev-mobile',
                },
                on: {
                  init: arrowsMobileColor,
                  slideChangeTransitionEnd: arrowsMobileColor,
                },
            },
            function(swiperInstance) {
                window.homeMobileSwiper = swiperInstance;
            }
        );

        {% if settings.slider | length == 1 %}
            jQueryNuvem('.js-swiper-home .swiper-wrapper').addClass( "disabled" );
            jQueryNuvem('.js-swiper-home-pagination, .js-swiper-home-prev, .js-swiper-home-next').remove();
        {% endif %}

        {% if settings.slider_mobile | length == 1 %}
            jQueryNuvem('.js-swiper-home-prev-mobile, .js-swiper-home-next-mobile').remove();
        {% endif %}

        {# /* // Products slider */ #}

        {% set has_featured_products_slider = sections.primary.products and settings.featured_products_format == 'slider' %}
        {% set has_new_products_slider = sections.new.products and settings.new_products_format == 'slider' %}
        {% set has_sale_products_slider = sections.sale.products and settings.sale_products_format == 'slider' %}
        {% set has_promotion_products_slider = sections.promotion.products and settings.promotion_products_format == 'slider' %}
        {% set has_best_seller_products_slider = sections.best_seller.products and settings.best_seller_products_format == 'slider' %}

        {% if (has_featured_products_slider or has_new_products_slider or has_sale_products_slider or has_promotion_products_slider or has_best_seller_products_slider) or theme_editor %}

            var lazyVal = true;
            var watchOverflowVal = true;
            var centerInsufficientSlidesVal = true;

            {% if has_featured_products_slider or theme_editor %}

                {% set featured_columns_desktop = settings.featured_products_desktop %}
                {% set featured_columns_mobile = settings.featured_products_mobile %}
                {% set featured_horizontal_item = settings.featured_products_horizontal_item %}
                var slidesPerViewFeaturedDesktopVal = {% if featured_horizontal_item %}3{% elseif featured_columns_desktop == 4 %}4{% elseif featured_columns_desktop == 5 %}5{% else %}6{% endif %};
                var slidesPerViewFeaturedMobileVal = {% if featured_columns_mobile == 1 or featured_horizontal_item %}1.15{% else %}2.25{% endif %};

                createSwiper('.js-swiper-featured', {
                    lazy: lazyVal,
                    watchOverflow: watchOverflowVal,
                    centerInsufficientSlides: centerInsufficientSlidesVal,
                    threshold: 5,
                    watchSlideProgress: true,
                    watchSlidesVisibility: true,
                    slideVisibleClass: 'js-swiper-slide-visible',
                    spaceBetween: itemSwiperSpaceBetween,
                {% if sections.primary.products | length > 4 %}
                    loop: true,
                {% endif %}
                    navigation: {
                        nextEl: '.js-swiper-featured-next',
                        prevEl: '.js-swiper-featured-prev',
                    },
                    on: {
                        afterInit: function () {
                            hideSwiperControls(".js-swiper-featured-prev", ".js-swiper-featured-next");
                        },
                    },
                    slidesPerView: slidesPerViewFeaturedMobileVal,
                    breakpoints: {
                        768: {
                            slidesPerView: slidesPerViewFeaturedDesktopVal,
                        }
                    }
                },
                function(swiperInstance) {
                    window.productsFeaturedSwiper = swiperInstance;
                });

            {% endif %}

            {% if has_new_products_slider or theme_editor %}

                {% set new_columns_desktop = settings.new_products_desktop %}
                {% set new_columns_mobile = settings.new_products_mobile %}
                {% set new_horizontal_item = settings.new_products_horizontal_item %}
                var slidesPerViewNewDesktopVal = {% if new_horizontal_item %}3{% elseif new_columns_desktop == 4 %}4{% elseif new_columns_desktop == 5 %}5{% else %}6{% endif %};
                var slidesPerViewNewMobileVal = {% if new_columns_mobile == 1 or new_horizontal_item %}1.15{% else %}2.25{% endif %};

                createSwiper('.js-swiper-new', {
                    lazy: lazyVal,
                    watchOverflow: watchOverflowVal,
                    centerInsufficientSlides: centerInsufficientSlidesVal,
                    threshold: 5,
                    watchSlideProgress: true,
                    watchSlidesVisibility: true,
                    slideVisibleClass: 'js-swiper-slide-visible',
                    spaceBetween: itemSwiperSpaceBetween,
                {% if sections.new.products | length > 4 %}
                    loop: true,
                {% endif %}
                    navigation: {
                        nextEl: '.js-swiper-new-next',
                        prevEl: '.js-swiper-new-prev',
                    },
                    on: {
                        afterInit: function () {
                            hideSwiperControls(".js-swiper-new-prev", ".js-swiper-new-next");
                        },
                    },
                    slidesPerView: slidesPerViewNewMobileVal,
                    breakpoints: {
                        768: {
                            slidesPerView: slidesPerViewNewDesktopVal,
                        }
                    }
                },
                function(swiperInstance) {
                    window.productsNewSwiper = swiperInstance;
                });

            {% endif %}

            {% if has_sale_products_slider or theme_editor %}

                {% set sale_columns_desktop = settings.sale_products_desktop %}
                {% set sale_columns_mobile = settings.sale_products_mobile %}
                {% set sale_horizontal_item = settings.sale_products_horizontal_item %}
                var slidesPerViewSaleDesktopVal = {% if sale_horizontal_item %}3{% elseif sale_columns_desktop == 4 %}4{% elseif sale_columns_desktop == 5 %}5{% else %}6{% endif %};
                var slidesPerViewSaleMobileVal = {% if sale_columns_mobile == 1 or sale_horizontal_item %}1.15{% else %}2.25{% endif %};

                createSwiper('.js-swiper-sale', {
                    lazy: lazyVal,
                    watchOverflow: watchOverflowVal,
                    centerInsufficientSlides: centerInsufficientSlidesVal,
                    threshold: 5,
                    watchSlideProgress: true,
                    watchSlidesVisibility: true,
                    slideVisibleClass: 'js-swiper-slide-visible',
                    spaceBetween: itemSwiperSpaceBetween,
                {% if sections.sale.products | length > 4 %}
                    loop: true,
                {% endif %}
                    navigation: {
                        nextEl: '.js-swiper-sale-next',
                        prevEl: '.js-swiper-sale-prev',
                    },
                    on: {
                        afterInit: function () {
                            hideSwiperControls(".js-swiper-sale-prev", ".js-swiper-sale-next");
                        },
                    },
                    slidesPerView: slidesPerViewSaleMobileVal,
                    breakpoints: {
                        768: {
                            slidesPerView: slidesPerViewSaleDesktopVal,
                        }
                    }
                },
                function(swiperInstance) {
                    window.productsSaleSwiper = swiperInstance;
                });

            {% endif %}

            {% if has_promotion_products_slider or theme_editor %}

                {% set promotion_columns_desktop = settings.promotion_products_desktop %}
                {% set promotion_columns_mobile = settings.promotion_products_mobile %}
                {% set promotion_horizontal_item = settings.promotion_products_horizontal_item %}
                var slidesPerViewPromotionDesktopVal = {% if promotion_horizontal_item %}3{% elseif promotion_columns_desktop == 4 %}4{% elseif promotion_columns_desktop == 5 %}5{% else %}6{% endif %};
                var slidesPerViewPromotionMobileVal = {% if promotion_columns_mobile == 1 or promotion_horizontal_item %}1.15{% else %}2.25{% endif %};

                createSwiper('.js-swiper-promotion', {
                    lazy: lazyVal,
                    watchOverflow: watchOverflowVal,
                    centerInsufficientSlides: centerInsufficientSlidesVal,
                    threshold: 5,
                    watchSlideProgress: true,
                    watchSlidesVisibility: true,
                    slideVisibleClass: 'js-swiper-slide-visible',
                    spaceBetween: itemSwiperSpaceBetween,
                {% if sections.promotion.products | length > 4 %}
                    loop: true,
                {% endif %}
                    navigation: {
                        nextEl: '.js-swiper-promotion-next',
                        prevEl: '.js-swiper-promotion-prev',
                    },
                    on: {
                        afterInit: function () {
                            hideSwiperControls(".js-swiper-promotion-prev", ".js-swiper-promotion-next");
                        },
                    },
                    slidesPerView: slidesPerViewPromotionMobileVal,
                    breakpoints: {
                        768: {
                            slidesPerView: slidesPerViewPromotionDesktopVal,
                        }
                    }
                },
                function(swiperInstance) {
                    window.productsPromotionSwiper = swiperInstance;
                });

            {% endif %}

            {% if has_best_seller_products_slider or theme_editor %}

                {% set best_seller_columns_desktop = settings.best_seller_products_desktop %}
                {% set best_seller_columns_mobile = settings.best_seller_products_mobile %}
                {% set best_seller_horizontal_item = settings.best_seller_products_horizontal_item %}
                var slidesPerViewBestSellerDesktopVal = {% if best_seller_horizontal_item %}3{% elseif best_seller_columns_desktop == 4 %}4{% elseif best_seller_columns_desktop == 5 %}5{% else %}6{% endif %};
                var slidesPerViewBestSellerMobileVal = {% if best_seller_columns_mobile == 1 or best_seller_horizontal_item %}1.15{% else %}2.25{% endif %};

                createSwiper('.js-swiper-best-seller', {
                    lazy: lazyVal,
                    watchOverflow: watchOverflowVal,
                    centerInsufficientSlides: centerInsufficientSlidesVal,
                    threshold: 5,
                    watchSlideProgress: true,
                    watchSlidesVisibility: true,
                    slideVisibleClass: 'js-swiper-slide-visible',
                    spaceBetween: itemSwiperSpaceBetween,
                {% if sections.best_seller.products | length > 4 %}
                    loop: true,
                {% endif %}
                    navigation: {
                        nextEl: '.js-swiper-best-seller-next',
                        prevEl: '.js-swiper-best-seller-prev',
                    },
                    on: {
                        afterInit: function () {
                            hideSwiperControls(".js-swiper-best-seller-prev", ".js-swiper-best-seller-next");
                        },
                    },
                    slidesPerView: slidesPerViewBestSellerMobileVal,
                    breakpoints: {
                        768: {
                            slidesPerView: slidesPerViewBestSellerDesktopVal,
                        }
                    }
                },
                function(swiperInstance) {
                    window.productsBestSellerSwiper = swiperInstance;
                });

            {% endif %}

        {% endif %}

        {# /* // Brands slider */ #}

        {% if settings.brands and settings.brands is not empty %}

            createSwiper('.js-swiper-brands', {
                lazy: true,
                watchOverflow: true,
                centerInsufficientSlides: true,
                threshold: 5,
                slidesPerView: 4,
                navigation: {
                    nextEl: '.js-swiper-brands-next',
                    prevEl: '.js-swiper-brands-prev',
                },
                on: {
                    afterInit: function () {
                        hideSwiperControls(".js-swiper-brands-prev", ".js-swiper-brands-next");
                    },
                    {% if settings.brands | length > 3 and settings.brands | length < 6  %}
                        beforeInit: function () {
                            if (window.innerWidth > 768) {
                                jQueryNuvem(".js-swiper-brands-wrapper").addClass("justify-content-center");
                            }
                        },
                    {% endif %}
                },
                breakpoints: {
                    768: {
                        slidesPerView: 10,
                    }
                }
            });

        {% endif %}

        {# Swiper used for demo component #}

        createSwiper('.js-swiper-brands-demo', {
            watchOverflow: true,
            centerInsufficientSlides: true,
            threshold: 5,
            slidesPerView: 4,
            navigation: {
                nextEl: '.js-swiper-brands-next-demo',
                prevEl: '.js-swiper-brands-prev-demo',
            },
            breakpoints: {
                768: {
                    slidesPerView: 10,
                }
            }
        });

        {# /* // Testimonials slider */ #}

        {% set has_testimonial_01 = settings.testimonial_01_description or settings.testimonial_01_name or "testimonial_01.jpg" | has_custom_image %}
        {% set has_testimonial_02 = settings.testimonial_02_description or settings.testimonial_02_name or "testimonial_02.jpg" | has_custom_image %}
        {% set has_testimonial_03 = settings.testimonial_03_description or settings.testimonial_03_name or "testimonial_03.jpg" | has_custom_image %}
        {% set has_testimonials = (has_testimonial_01 and has_testimonial_02) or (has_testimonial_01 and has_testimonial_03) or (has_testimonial_02 and has_testimonial_03)  %}

        {% if (has_testimonial_01 or has_testimonial_02 or has_testimonial_03) or theme_editor %}
            createSwiper('.js-swiper-testimonials', {
                lazy: true,
                {% if has_testimonials or theme_editor %}
                    loop: true,
                {% endif %}
                centeredSlides: true,
                centerInsufficientSlides: true,
                {% if has_testimonials %}
                    slidesPerView: 1.8,
                {% endif %}
                watchOverflow: true,
                threshold: 5,
                spaceBetween: itemSwiperSpaceBetween,
                pagination: {
                    el: '.js-swiper-testimonials-pagination',
                    clickable: true,
                },
                breakpoints: {
                    768: {
                        slidesPerView: 'auto',
                        centeredSlides: false,
                        loop: false,
                    }
                }
            },
            function(swiperInstance) {
                window.testimonialsSwiper = swiperInstance;
            });

        {% endif %}


        {# Swiper used for demo component #}

        createSwiper('.js-swiper-testimonials-demo', {
            lazy: true,
            loop: true,
            centeredSlides: true,
            centerInsufficientSlides: true,
            slidesPerView: 1.8,
            watchOverflow: true,
            threshold: 5,
            spaceBetween: itemSwiperSpaceBetween,
            pagination: {
                el: '.js-swiper-testimonials-pagination-demo',
                clickable: true,
            },
            breakpoints: {
                768: {
                    slidesPerView: 'auto',
                    centeredSlides: false,
                    loop: false,
                }
            }
        });

        {# /* // Banner services slider */ #}

        {% set has_banner_services_01 = settings.banner_services_01_title or settings.banner_services_01_description %}
        {% set has_banner_services_02 = settings.banner_services_02_title or settings.banner_services_02_description %}
        {% set has_banner_services_03 = settings.banner_services_03_title or settings.banner_services_03_description %}
        {% set has_banner_services_04 = settings.banner_services_04_title or settings.banner_services_04_description %}
        {% set has_banner_services = settings.banner_services and (has_banner_services_01 or has_banner_services_02 or has_banner_services_03 or has_banner_services_04) %}
        {% set has_multiple_banners_services = (has_banner_services_01 and has_banner_services_02) or (has_banner_services_01 and has_banner_services_03) or (has_banner_services_01 and has_banner_services_04) or (has_banner_services_02 and has_banner_services_03) or (has_banner_services_02 and has_banner_services_04) or (has_banner_services_03 and has_banner_services_04) %}

        {% if has_banner_services %}

            createSwiper('.js-informative-banners', {
                {% if has_multiple_banners_services %}
                    loop: true,
                    centeredSlides: true,
                    centerInsufficientSlides: true,
                    slidesPerView: 1.15,
                {% endif %}
                watchOverflow: true,
                threshold: 5,
                spaceBetween: itemSwiperSpaceBetween,
                pagination: {
                    el: '.js-informative-banners-pagination',
                    clickable: true,
                },
                breakpoints: {
                    768: {
                        slidesPerView: 'auto',
                        centeredSlides: false,
                        loop: false,
                    }
                }
            });
        {% endif %}

        {# Swiper used for demo component #}

        createSwiper('.js-informative-banners-demo', {
            loop: true,
            centeredSlides: true,
            centerInsufficientSlides: true,
            slidesPerView: 1.15,
            watchOverflow: true,
            threshold: 5,
            spaceBetween: 15,
            pagination: {
                el: '.js-informative-banners-pagination-demo',
                clickable: true,
            },
            breakpoints: {
                768: {
                    slidesPerView: 'auto',
                    centeredSlides: false,
                    loop: false,
                }
            }
        });

        {# /* // Banners slider */ #}

        {# Category banners #}

        {% if settings.banner_slider or theme_editor %}

            {% set banner_columns_desktop = settings.banner_columns_desktop %}
            {% set banner_columns_mobile = settings.banner_columns_mobile %}

            var bannersPerViewDesktopVal = {% if banner_columns_desktop == 4 %}4{% elseif banner_columns_desktop == 3 %}3{% elseif banner_columns_desktop == 2 %}2{% else %}1{% endif %};
            var bannersPerViewMobileVal = {% if banner_columns_mobile == 2 %}2.25{% else %}1.15{% endif %};
            var bannersSpaceBetween = {% if settings.banner_without_margins %}0{% else %}itemSwiperSpaceBetween{% endif %};

            {# General banners #}

            {% if (settings.banner and settings.banner is not empty) or theme_editor %}
                createSwiper('.js-swiper-banners', {
                    lazy: true,
                    watchOverflow: true,
                    threshold: 5,
                    watchSlideProgress: true,
                    watchSlidesVisibility: true,
                    slideVisibleClass: 'js-swiper-slide-visible',
                    spaceBetween: bannersSpaceBetween,
                    navigation: {
                        nextEl: '.js-swiper-banners-next',
                        prevEl: '.js-swiper-banners-prev',
                    },
                    slidesPerView: bannersPerViewMobileVal,
                    on: {
                        afterInit: function () {
                            hideSwiperControls(".js-swiper-banners-prev", ".js-swiper-banners-next");
                        },
                    },
                    breakpoints: {
                        768: {
                            slidesPerView: bannersPerViewDesktopVal,
                        }
                    },
                },
                function(swiperInstance) {
                    window.homeBannerSwiper = swiperInstance;
                });
            {% endif %}

            {# Mobile banners #}

            {% if (settings.toggle_banner_mobile and settings.banner_mobile and settings.banner_mobile is not empty) or theme_editor %}
                createSwiper('.js-swiper-banners-mobile', {
                    lazy: true,
                    watchOverflow: true,
                    threshold: 5,
                    watchSlideProgress: true,
                    watchSlidesVisibility: true,
                    slideVisibleClass: 'js-swiper-slide-visible',
                    spaceBetween: bannersSpaceBetween,
                    navigation: {
                        nextEl: '.js-swiper-banners-mobile-next',
                        prevEl: '.js-swiper-banners-mobile-prev',
                    },
                    slidesPerView: bannersPerViewMobileVal,
                    on: {
                        afterInit: function () {
                            hideSwiperControls(".js-swiper-banners-mobile-prev", ".js-swiper-banners-mobile-next");
                        },
                    },
                    breakpoints: {
                        768: {
                            slidesPerView: bannersPerViewDesktopVal,
                        }
                    },
                },
                function(swiperInstance) {
                    window.homeBannerMobileSwiper = swiperInstance;
                });
            {% endif %}

        {% endif %}

        {# Promotional banners #}

        {% if settings.banner_promotional_slider or theme_editor %}

            {% set banner_promotional_columns_desktop = settings.banner_promotional_columns_desktop %}
            {% set banner_promotional_columns_mobile = settings.banner_promotional_columns_mobile %}

            var bannersPromotionalPerViewDesktopVal = {% if banner_promotional_columns_desktop == 4 %}4{% elseif banner_promotional_columns_desktop == 3 %}3{% elseif banner_promotional_columns_desktop == 2 %}2{% else %}1{% endif %};
            var bannersPromotionalPerViewMobileVal = {% if banner_promotional_columns_mobile == 2 %}2.25{% else %}1.15{% endif %};
            var bannersPromotionalSpaceBetween = {% if settings.banner_promotional_without_margins %}0{% else %}itemSwiperSpaceBetween{% endif %};

            {# General banners #}

            {% if (settings.banner_promotional and settings.banner_promotional is not empty) or theme_editor %}
                createSwiper('.js-swiper-banners-promotional', {
                    lazy: true,
                    watchOverflow: true,
                    threshold: 5,
                    watchSlideProgress: true,
                    watchSlidesVisibility: true,
                    slideVisibleClass: 'js-swiper-slide-visible',
                    spaceBetween: bannersPromotionalSpaceBetween,
                    navigation: {
                        nextEl: '.js-swiper-banners-promotional-next',
                        prevEl: '.js-swiper-banners-promotional-prev',
                    },
                    on: {
                        afterInit: function () {
                            hideSwiperControls(".js-swiper-banners-promotional-prev", ".js-swiper-banners-promotional-next");
                        },
                    },
                    slidesPerView: bannersPromotionalPerViewMobileVal,
                    breakpoints: {
                        768: {
                            slidesPerView: bannersPromotionalPerViewDesktopVal,
                        }
                    },
                },
                function(swiperInstance) {
                    window.homeBannerPromotionalSwiper = swiperInstance;
                });
            {% endif %}

            {# Mobile banners #}

            {% if (settings.toggle_banner_promotional_mobile and settings.banner_promotional_mobile and settings.banner_promotional_mobile is not empty) or theme_editor %}
                createSwiper('.js-swiper-banners-promotional-mobile', {
                    lazy: true,
                    watchOverflow: true,
                    threshold: 5,
                    watchSlideProgress: true,
                    watchSlidesVisibility: true,
                    slideVisibleClass: 'js-swiper-slide-visible',
                    spaceBetween: bannersPromotionalSpaceBetween,
                    navigation: {
                        nextEl: '.js-swiper-banners-promotional-mobile-next',
                        prevEl: '.js-swiper-banners-promotional-mobile-prev',
                    },
                    on: {
                        afterInit: function () {
                            hideSwiperControls(".js-swiper-banners-promotional-mobile-prev", ".js-swiper-banners-promotional-mobile-next");
                        },
                    },
                    slidesPerView: bannersPromotionalPerViewMobileVal,
                    breakpoints: {
                        768: {
                            slidesPerView: bannersPromotionalPerViewDesktopVal,
                        }
                    },
                },
                function(swiperInstance) {
                    window.homeBannerPromotionalMobileSwiper = swiperInstance;
                });
            {% endif %}

        {% endif %}

        {# News banners #}

        {% if settings.banner_news_slider or theme_editor %}

            {% set banner_news_columns_desktop = settings.banner_news_columns_desktop %}
            {% set banner_news_columns_mobile = settings.banner_news_columns_mobile %}

            var bannersNewsPerViewDesktopVal = {% if banner_news_columns_desktop == 4 %}4{% elseif banner_news_columns_desktop == 3 %}3{% elseif banner_news_columns_desktop == 2 %}2{% else %}1{% endif %};
            var bannersNewsPerViewMobileVal = {% if banner_news_columns_mobile == 2 %}2.25{% else %}1.15{% endif %};
            var bannersNewsSpaceBetween = {% if settings.banner_news_without_margins %}0{% else %}itemSwiperSpaceBetween{% endif %};

            {# General banners #}

            {% if (settings.banner_news and settings.banner_news is not empty) or theme_editor %}
                createSwiper('.js-swiper-banners-news', {
                    lazy: true,
                    watchOverflow: true,
                    threshold: 5,
                    watchSlideProgress: true,
                    watchSlidesVisibility: true,
                    slideVisibleClass: 'js-swiper-slide-visible',
                    spaceBetween: bannersNewsSpaceBetween,
                    navigation: {
                        nextEl: '.js-swiper-banners-news-next',
                        prevEl: '.js-swiper-banners-news-prev',
                    },
                    on: {
                        afterInit: function () {
                            hideSwiperControls(".js-swiper-banners-news-prev", ".js-swiper-banners-news-next");
                        },
                    },
                    slidesPerView: bannersNewsPerViewMobileVal,
                    breakpoints: {
                        768: {
                            slidesPerView: bannersNewsPerViewDesktopVal,
                        }
                    },
                },
                function(swiperInstance) {
                    window.homeBannerNewsSwiper = swiperInstance;
                });
            {% endif %}

            {# Mobile banners #}

           {% if (settings.toggle_banner_news_mobile and settings.banner_news_mobile and settings.banner_news_mobile is not empty) or theme_editor %}
                createSwiper('.js-swiper-banners-news-mobile', {
                    lazy: true,
                    watchOverflow: true,
                    threshold: 5,
                    watchSlideProgress: true,
                    watchSlidesVisibility: true,
                    slideVisibleClass: 'js-swiper-slide-visible',
                    spaceBetween: bannersNewsSpaceBetween,
                    navigation: {
                        nextEl: '.js-swiper-banners-news-mobile-next',
                        prevEl: '.js-swiper-banners-news-mobile-prev',
                    },
                    on: {
                        afterInit: function () {
                            hideSwiperControls(".js-swiper-banners-news-mobile-prev", ".js-swiper-banners-news-mobile-next");
                        },
                    },
                    slidesPerView: bannersNewsPerViewMobileVal,
                    breakpoints: {
                        768: {
                            slidesPerView: bannersNewsPerViewDesktopVal,
                        }
                    },
                },
                function(swiperInstance) {
                    window.homeBannerNewsMobileSwiper = swiperInstance;
                });
            {% endif %}

        {% endif %}

        {# Image and text modules #}

        {% if (settings.module_slider or theme_editor and (settings.module and settings.module is not empty)) or theme_editor %}

            createSwiper('.js-swiper-modules', {
                lazy: true,
                watchOverflow: true,
                threshold: 5,
                watchSlideProgress: true,
                watchSlidesVisibility: true,
                slideVisibleClass: 'js-swiper-slide-visible',
                spaceBetween: itemSwiperSpaceBetween,
                navigation: {
                    nextEl: '.js-swiper-modules-next',
                    prevEl: '.js-swiper-modules-prev',
                },
                slidesPerView: 1.15,
                breakpoints: {
                    768: {
                        slidesPerView: 1,
                    }
                },
                on: {
                    afterInit: function () {
                        hideSwiperControls(".js-swiper-modules-prev", ".js-swiper-modules-next");
                    },
                },
            },
            function(swiperInstance) {
                window.homeModuleSwiper = swiperInstance;
            });

        {% endif %}

        {# /* // Main categories */ #}

        {% if settings.main_categories %}

            createSwiper('.js-swiper-categories', {
                lazy: true,
                preloadImages : false,
                watchOverflow: true,
                watchSlidesVisibility : true,
                slidesPerView: 3,
                spaceBetween: 15,
                navigation: {
                    nextEl: '.js-swiper-categories-next',
                    prevEl: '.js-swiper-categories-prev',
                },
                on: {
                    afterInit: function () {
                        hideSwiperControls(".js-swiper-categories-prev", ".js-swiper-categories-next");
                    },
                },
                breakpoints: {
                    768: {
                        slidesPerView: 'auto',
                    }
                }
            });

        {% endif %}

        {# Swiper used for demo component #}

        createSwiper('.js-swiper-categories-demo', {
            preloadImages : false,
            watchOverflow: true,
            watchSlidesVisibility : true,
            slidesPerView: 3,
            spaceBetween: 15,
            navigation: {
                nextEl: '.js-swiper-categories-next-demo',
                prevEl: '.js-swiper-categories-prev-demo',
            },
            
            breakpoints: {
                768: {
                    slidesPerView: 'auto',
                }
            }
        });

        {# /* // Product description toggle */ #}

        {% if sections.featured.products %}
            if (jQueryNuvem('.js-product-description').height() < jQueryNuvem('.js-product-description').prop("scrollHeight")){
                jQueryNuvem(".js-view-description").show();
            }

            jQueryNuvem(document).on("click", ".js-view-description", function(e) {
                e.preventDefault();
                jQueryNuvem(this).prev(".js-product-description").toggleClass("product-description-full");
                jQueryNuvem(".js-view-more, .js-view-less").toggle();
            });
        {% endif %}

	{% endif %}

    {% if template == 'product' %}

        {# /* // Product Related */ #}

        // Set loop for related products products sliders

        function calculateRelatedLoopVal(sectionSelector) {
            let productsAmount = jQueryNuvem(sectionSelector).attr("data-related-amount");
            let loopVal = false;
            const applyLoop = (window.innerWidth < 768 && productsAmount > slidesPerViewMobileVal) || (window.innerWidth > 768 && productsAmount > slidesPerViewDesktopVal);
            
            if (applyLoop) {
                loopVal = true;
            }
            
            return loopVal;
        }

        let alternativeLoopVal = calculateRelatedLoopVal(".js-related-products");
        let complementaryLoopVal = calculateRelatedLoopVal(".js-complementary-products");

        {# Alternative products #}

         createSwiper('.js-swiper-related', {
            lazy: true,
            loop: alternativeLoopVal,
            watchOverflow: true,
            threshold: 5,
            watchSlideProgress: true,
            watchSlidesVisibility: true,
            spaceBetween: itemSwiperSpaceBetween,
            slideVisibleClass: 'js-swiper-slide-visible',
            slidesPerView: slidesPerViewMobileVal,
            navigation: {
                nextEl: '.js-swiper-related-next',
                prevEl: '.js-swiper-related-prev',
            },
            on: {
                afterInit: function () {
                    hideSwiperControls(".js-swiper-related-prev", ".js-swiper-related-next");
                },
            },
            breakpoints: {
                768: {
                    slidesPerView: slidesPerViewDesktopVal,
                }
            }
        });

        {# Complementary products #}

        createSwiper('.js-swiper-complementary', {
            lazy: true,
            loop: complementaryLoopVal,
            watchOverflow: true,
            threshold: 5,
            watchSlideProgress: true,
            watchSlidesVisibility: true,
            spaceBetween: itemSwiperSpaceBetween,
            slideVisibleClass: 'js-swiper-slide-visible',
            slidesPerView: slidesPerViewMobileVal,
            navigation: {
                nextEl: '.js-swiper-complementary-next',
                prevEl: '.js-swiper-complementary-prev',
            },
            on: {
                afterInit: function () {
                    hideSwiperControls(".js-swiper-complementary-prev", ".js-swiper-complementary-next");
                },
            },
            breakpoints: {
                768: {
                    slidesPerView: slidesPerViewDesktopVal,
                }
            }
        });

    {% endif %}

	{#/*============================================================================
	  #Social
	==============================================================================*/ #}

    {% if template == 'home' and settings.video_embed %}
        {% set video_url = settings.video_embed %}
        {% if '/watch?v=' in settings.video_embed %}
            {% set video_format = '/watch?v=' %}
        {% elseif '/youtu.be/' in settings.video_embed %}
            {% set video_format = '/youtu.be/' %}
        {% elseif '/shorts/' in settings.video_embed %}
            {% set video_format = '/shorts/' %}
        {% endif %}
        {% set video_id = video_url|split(video_format)|last %}

        {# /* // Youtube video with autoplay */ #}

        function loadVideoFrame() {
            window.youtubeIframeService.executeOnReady(() => { 
                new YT.Player('player', {
                        width: '100%',
                        videoId: '{{video_id}}',
                        playerVars: { 'autoplay': 1, 'playsinline': 1, 'rel': 0, 'loop': 1, 'autopause': 0, 'controls': 0, 'showinfo': 0, 'modestbranding': 1, 'branding': 0, 'fs': 0, 'iv_load_policy': 3 },
                        events: {
                            'onReady': onPlayerReady,
                            'onStateChange':onPlayerStateChange
                        }
                    }
                );
            });
        };

        {% if settings.home_order_position_1 == 'video' and settings.video_type == 'autoplay' %}
            if (window.innerWidth < 768) {
                window.addEventListener("pointerdown", () => {
                    loadVideoFrame();
                }, { once: true });
            } else {
                loadVideoFrame();
            }
        {% else %}
            {% if settings.video_type == 'autoplay' %}
                jQueryNuvem('.js-home-video-container').on('lazyloaded', function(e){
                    loadVideoFrame();
                });
            {% else %}
                jQueryNuvem('.js-play-button').on("click", function(e){
                    e.preventDefault();
                    jQueryNuvem(this).hide();
                    jQueryNuvem(".js-home-video-image").hide();
                    loadVideoFrame();
                });
            {% endif %}
        {% endif %}
        

        function onPlayerReady(event) {
            {% if settings.video_type == 'autoplay' %}
                event.target.mute();
            {% endif %}
            event.target.playVideo();
        }

        function onPlayerStateChange(event) {
            {% if settings.home_order_position_1 == 'video' %}
                if (event.data == YT.PlayerState.PLAYING) {
                    jQueryNuvem(".js-home-video-image").addClass("fade-in");
                }
            {% endif %}
            if (event.data == YT.PlayerState.ENDED) {
                event.target.seekTo(0);
                event.target.playVideo();
            }
        }

    {% endif %}

    {% if template == 'product' and product.video_url %}
        {% set video_url = product.video_url %}
        {# /* // Youtube or Vimeo video for home or each product */ #}
        LS.loadVideo('{{ video_url }}');
    {% endif %}


	{#/*============================================================================
	  #Product grid
	==============================================================================*/ #}

    var nav_height = (jQueryNuvem(".js-head-main").innerHeight() || 0);

	{% if template == 'category' or template == 'search' %}

        {# /* // Fixed category controls */ #}

            if (window.innerWidth < 768 && $category_controls && $category_controls.length) {

                $category_controls.css("top" , (nav_height || 0).toString() + 'px');

                {# Detect if category controls are sticky and add css #}

                var observer = new IntersectionObserver(function(entries) {
                    if(entries[0].intersectionRatio === 0)
                        $category_controls.addClass("is-sticky");
                    else if(entries[0].intersectionRatio === 1)
                        $category_controls.removeClass("is-sticky");
                    }, { threshold: [0,1]
                });
                var stickyPrevTarget = document.querySelector(".js-category-controls-prev");
                if (stickyPrevTarget) {
                    observer.observe(stickyPrevTarget);
                }

                offsetCategories = function() {
                    var $sticky_category_controls = jQueryNuvem(".js-category-controls");

                    var categoriesOffset = jQueryNuvem(".js-head-main").outerHeight() || 0;
                    var topbarH = (typeof topbarHeight !== 'undefined') ? topbarHeight : (jQueryNuvem(".js-adbar").outerHeight() || 0);

                    if(jQueryNuvem(".js-head-main").hasClass("compress")){
                        categoriesOffset = categoriesOffset - topbarH;
                    }

                    $sticky_category_controls.css('top', (categoriesOffset || 0).toString() + 'px' );
                };

                offsetCategories();

                document.addEventListener("scroll", function(){
                    offsetCategories();
                });

            }

        {# /* // Filters */ #}

        {% if has_applied_filters %}
            document.querySelectorAll('.js-filter-container').forEach(function(el) {
                var filterActive = el.querySelectorAll(".js-filter-checkbox input[type='checkbox']:checked");
                if (filterActive.length > 0) {
                    var badge = el.querySelector(".js-filters-badge");
                    if (badge) {
                        badge.textContent = filterActive.length;
                        badge.style.display = "";
                    }
                }
            });
        {% endif %}

        function updateModalFilterCount() {
            var modal = document.getElementById("nav-filters");
            if (!modal) return;
            var totalChecked = modal.querySelectorAll(".js-filter-checkbox input[type='checkbox']:checked").length;
            var countBadge = modal.querySelector(".js-modal-filter-count");
            var textSpan = modal.querySelector(".js-apply-filters-text");
            if (countBadge) {
                if (totalChecked > 0) {
                    countBadge.textContent = totalChecked;
                    countBadge.style.display = "inline-block";
                } else {
                    countBadge.textContent = "0";
                    countBadge.style.display = "none";
                }
            }
            if (textSpan) {
                textSpan.textContent = "{{ 'Aplicar filtros' | translate }}";
            }
        }

        window.hmcUpdateModalFilterCount = updateModalFilterCount;
        updateModalFilterCount();

        // Use capture phase (true) so Tiendanube's linkedstore-v2 bubble listener never disables checkboxes inside #nav-filters
        document.addEventListener("click", function(e) {
            var openModalBtn = e.target.closest("[data-toggle='#nav-filters'], .js-modal-open[data-toggle='#nav-filters']");
            if (openModalBtn) {
                var modalEl = document.getElementById("nav-filters");
                if (modalEl) {
                    delete modalEl.dataset.clearedCategory;
                    modalEl.querySelectorAll(".js-filter-checkbox").forEach(function(lbl) {
                        lbl.style.opacity = "";
                        lbl.style.pointerEvents = "";
                    });
                }
                setTimeout(updateModalFilterCount, 50);
                return;
            }

            var clearModalBtn = e.target.closest(".js-modal-clear-filters");
            if (clearModalBtn) {
                e.preventDefault();
                e.stopPropagation();
                e.stopImmediatePropagation();
                var modal = document.getElementById("nav-filters");
                if (modal) {
                    modal.dataset.clearedCategory = "true";
                    modal.querySelectorAll(".js-filter-checkbox").forEach(function(label) {
                        var cb = label.querySelector("input[type='checkbox']");
                        if (cb) cb.checked = false;
                        label.style.opacity = "";
                        label.style.pointerEvents = "";
                        label.classList.remove("active", "font-weight-bold", "js-remove-filter");
                        if (!label.classList.contains("js-category-filter-checkbox")) {
                            label.classList.add("js-apply-filter");
                        }
                    });
                    modal.querySelectorAll(".js-price-filter-input").forEach(function(inp) {
                        inp.value = "";
                    });
                    modal.querySelectorAll(".filter-modal-categories .filter-item.active").forEach(function(item) {
                        item.classList.remove("active", "font-weight-bold");
                        var link = item.querySelector("a");
                        if (link) {
                            link.classList.remove("text-primary", "font-weight-bold");
                            link.classList.add("btn-link");
                        }
                        var checkIcon = item.querySelector(".fa-check");
                        if (checkIcon) {
                            checkIcon.className = "fa-regular fa-circle text-muted mr-2";
                            checkIcon.style.fontSize = "0.65rem";
                            checkIcon.style.opacity = "0.4";
                        }
                    });
                    var activeChipsContainer = modal.querySelector(".js-active-filters-modal-container");
                    if (activeChipsContainer) {
                        activeChipsContainer.classList.add("d-none");
                    }
                    if (typeof window.hmcClearSearchCategories === "function") {
                        window.hmcClearSearchCategories(false);
                    }
                }
                updateModalFilterCount();
                return;
            }

            var applyModalBtn = e.target.closest(".js-modal-apply-filters");
            if (applyModalBtn) {
                e.preventDefault();
                e.stopPropagation();
                e.stopImmediatePropagation();
                var modal = document.getElementById("nav-filters");
                if (!modal) return;

                var selectedByFilterName = {};
                modal.querySelectorAll(".js-filter-checkbox").forEach(function(label) {
                    var filterName = label.getAttribute("data-filter-name");
                    var filterValue = label.getAttribute("data-filter-value");
                    var cb = label.querySelector("input[type='checkbox']");
                    var isChecked = cb ? cb.checked : label.classList.contains("active");

                    if (filterName) {
                        if (!selectedByFilterName[filterName]) {
                            selectedByFilterName[filterName] = [];
                        }
                        if (isChecked && filterValue) {
                            selectedByFilterName[filterName].push(filterValue);
                        }
                    }
                });

                var currentUrl = new URL(window.location.href);
                var oldSearchStr = currentUrl.searchParams.toString().replace(/%7C/gi, "|");
                var params = new URLSearchParams(currentUrl.search);

                var hasServerFilterChange = false;
                Object.keys(selectedByFilterName).forEach(function(filterName) {
                    var values = selectedByFilterName[filterName];
                    var prevVal = params.get(filterName) || "";
                    var nextVal = values.join("|");
                    if (prevVal !== nextVal) {
                        hasServerFilterChange = true;
                    }
                    if (values.length > 0) {
                        params.set(filterName, nextVal);
                    } else {
                        params.delete(filterName);
                    }
                });

                // Apply client-side search category filters if on search page
                if (typeof window.hmcApplySearchCategories === "function") {
                    window.hmcApplySearchCategories();
                    // Sync updated categoria param from window.location after hmcApplySearchCategories
                    var updatedUrl = new URL(window.location.href);
                    var updatedCat = updatedUrl.searchParams.get("categoria");
                    if (updatedCat) {
                        params.set("categoria", updatedCat);
                    } else {
                        params.delete("categoria");
                        params.delete("cat");
                    }
                }

                params.delete("page");

                var targetPathname = currentUrl.pathname;
                var isSearchPage = targetPathname.indexOf("/search") === 0;
                if (!isSearchPage && modal.dataset.clearedCategory === "true") {
                    if (targetPathname !== "/productos" && targetPathname !== "/productos/") {
                        targetPathname = "/productos";
                        hasServerFilterChange = true;
                    }
                }

                // If on search page and only client-side categories changed, close modal without slow reload
                if (isSearchPage && !hasServerFilterChange) {
                    document.body.classList.remove("overflow-none", "move-right");
                    modal.classList.remove("modal-show");
                    setTimeout(function() { modal.style.display = "none"; }, 300);
                    document.querySelectorAll('.js-modal-overlay[data-modal-id="#nav-filters"]').forEach(function(ov) {
                        ov.style.display = "none";
                    });
                    return;
                }

                var overlay = modal.querySelector(".js-filters-overlay");
                var applyingMsg = modal.querySelector(".js-applying-filter");
                var spinner = modal.querySelector(".js-filtering-spinner");
                if (overlay) overlay.style.display = "flex";
                if (applyingMsg) applyingMsg.style.display = "inline-block";
                if (spinner) spinner.style.display = "inline-block";

                var queryStr = params.toString().replace(/%7C/gi, "|");
                window.location.href = targetPathname + (queryStr ? "?" + queryStr : "");
                return;
            }

            var removeAllBtn = e.target.closest(".js-remove-all-filters");
            if (removeAllBtn) {
                e.preventDefault();
                if (typeof window.hmcClearSearchCategories === "function") {
                    window.hmcClearSearchCategories(true);
                }
                LS.urlRemoveAllParamsExceptQuerySort();
                return;
            }

            var filterEl = e.target.closest(".js-apply-filter, .js-remove-filter");
            if (filterEl) {
                var isModal = !!filterEl.closest("#nav-filters");
                var filter_name = filterEl.getAttribute("data-filter-name");
                var filter_value = filterEl.getAttribute("data-filter-value");

                // Inside mobile filter modal: allow multi-selection without reloading or blocking overlay
                if (isModal && filterEl.classList.contains("js-filter-checkbox")) {
                    e.preventDefault();
                    e.stopPropagation();
                    e.stopImmediatePropagation();
                    var cb = filterEl.querySelector("input[type='checkbox']");
                    var willBeChecked = cb ? !cb.checked : !filterEl.classList.contains("active");
                    if (cb) {
                        cb.checked = willBeChecked;
                    }
                    filterEl.style.opacity = "";
                    filterEl.style.pointerEvents = "";
                    filterEl.classList.toggle("active", willBeChecked);
                    filterEl.classList.toggle("font-weight-bold", willBeChecked);
                    filterEl.classList.toggle("js-remove-filter", willBeChecked);
                    filterEl.classList.toggle("js-apply-filter", !willBeChecked);
                    updateModalFilterCount();
                    return;
                }

                e.preventDefault();
                // Desktop sidebar or filter chips behavior
                var desktopCb = filterEl.querySelector("input[type='checkbox']");
                if (filterEl.classList.contains("js-apply-filter")) {
                    if (desktopCb) desktopCb.checked = true;
                    LS.urlAddParam(filter_name, filter_value, true);
                } else {
                    if (desktopCb) desktopCb.checked = false;
                    LS.urlRemoveParam(filter_name, filter_value);
                }

                if (filterEl.classList.contains("js-filter-checkbox")) {
                    if (window.innerWidth < 768) {
                        jQueryNuvem(".js-filters-overlay").show();
                        if (filterEl.classList.contains("js-apply-filter")) {
                            jQueryNuvem(".js-applying-filter").show();
                        } else {
                            jQueryNuvem(".js-removing-filter").show();
                        }
                    }
                    filterEl.classList.toggle("js-apply-filter");
                    filterEl.classList.toggle("js-remove-filter");
                }
            }
        }, true);

	{% endif %}

    {% set has_item_slider = settings.product_item_slider %}
    
    {% if template == 'category' or template == 'search' %}

        {# /* // Product item slider */ #}

        {% if has_item_slider %}

            LS.productItemSlider();

        {% endif %}

        {% if settings.pagination == 'infinite' %}

            !function() {

                {# /* // Infinite scroll */ #}

                {% if pages.current == 1 and not pages.is_last %}
                    var isOffersInfiniteGuard = false;
                    try {
                        isOffersInfiniteGuard = new URLSearchParams(window.location.search).get("offers") === "true";
                    } catch (e) {}

                    if (!isOffersInfiniteGuard) {
                        LS.hybridScroll({
                            productGridSelector: '.js-product-table',
                            spinnerSelector: '#js-infinite-scroll-spinner',
                            loadMoreButtonSelector: '.js-load-more',
                            hideWhileScrollingSelector: ".js-hide-footer-while-scrolling",
                            productsBeforeLoadMoreButton: 50,
                            productsPerPage: 12,
                            afterLoaded: function(){
                                jQueryNuvem('.js-item-product').addClass('is-inViewport');

                                {% if has_item_slider %}
                                    LS.productItemSlider();
                                {% endif %}
                            },
                        });
                    }
                {% endif %}
            }();

        {% endif %}

    {% endif %}

    {# /* // Variants without stock */ #}

    {% set is_button_variant = settings.bullet_variants or settings.image_color_variants %}

    {% if is_button_variant %}
        const noStockVariants = (container = null) => {

            {# Configuration for variant elements #}
            const config = {
                variantsGroup: ".js-product-variants-group",
                variantButton: ".js-insta-variant",
                noStockClass: "btn-variant-no-stock",
                dataVariationId: "data-variation-id",
                dataOption: "data-option"
            };

            {# Product container wrapper #}
            const wrapper = container ? container : jQueryNuvem('#single-product');
            if (!wrapper) return;

            {# Fetch the variants data from the container #}
            const dataVariants = wrapper.data('variants');
            const variantsLength = wrapper.find(config.variantsGroup).length;

            {# Get selected options from product variations #}
            const getOptions = (productVariationId, variantOption) => {
                if (productVariationId === 2) {
                    return {
                        option0: String(wrapper.find(`${config.variantsGroup}[${config.dataVariationId}="0"] select`).val()),
                        option1: String(wrapper.find(`${config.variantsGroup}[${config.dataVariationId}="1"] select`).val()),
                        option2: String(jQueryNuvem(variantOption).attr('data-option')),
                    };
                } else if (productVariationId === 1) {
                    return {
                        option0: String(wrapper.find(`${config.variantsGroup}[${config.dataVariationId}="0"] select`).val()),
                        option1: String(jQueryNuvem(variantOption).attr('data-option')),
                    };
                } else {
                    return {
                        option0: String(jQueryNuvem(variantOption).attr('data-option')),
                    };
                }
            };

            {# Filter available variants based on selected options #}
            const filterVariants = (options) => {
                return dataVariants.filter(variant => {
                    return Object.keys(options).every(optionKey => variant[optionKey] === options[optionKey]) && variant.available;
                });
            };

            {# Update stock status for variant buttons #}
            const updateStockStatus = (productVariationId) => {
                const variationGroup = wrapper.find(`${config.variantsGroup}[${config.dataVariationId}="${productVariationId}"]`);
                variationGroup.find(`${config.variantButton}.${config.noStockClass}`).removeClass(config.noStockClass);

                variationGroup.find(config.variantButton).each((variantOption, item) => {
                    const options = getOptions(productVariationId, variantOption);
                    const itemsAvailable = filterVariants(options);
                    const button = wrapper.find(`${config.variantsGroup}[${config.dataVariationId}="${productVariationId}"] ${config.variantButton}[${config.dataOption}="${options[`option${productVariationId}`].replace(/"/g, '\\"')}"]`);
                    
                    if (!itemsAvailable.length) {
                        button.addClass(config.noStockClass);
                    }
                });
            };

            {# Iterate through all variant and update stock status #}
            for (let productVariationId = variantsLength - 1; productVariationId >= 0; productVariationId--) {
                updateStockStatus(productVariationId);
            }
        };

        noStockVariants();

    {% endif %}

    {% if settings.quick_shop %}

        {# /* // Quickshop */ #}

        jQueryNuvem(document).on("click", ".js-quickshop-modal-open", function (e) {
            e.preventDefault();
            var $this = jQueryNuvem(this);
            if($this.hasClass("js-quickshop-slide")){
                jQueryNuvem("#quickshop-modal .js-item-product").addClass("js-swiper-slide-visible js-item-slide");
            }

            {% if is_button_variant %}
                {# Updates variants without stock #}
                let container = jQueryNuvem(this).closest('.js-quickshop-container');
                if (!container.length) return;
                noStockVariants(container);
            {% endif %}

            LS.fillQuickshop($this);

            {# Image dimensions #}

            if (window.innerWidth < 768) {
                var product_image_dimension = jQueryNuvem(this).closest('.js-item-product').find('.js-item-image-padding').attr("style");
                jQueryNuvem("#quickshop-modal .js-quickshop-image-padding").attr("style", product_image_dimension);
            }
        });

    {% endif %}

    {% if settings.bullet_variants or settings.product_color_variants or settings.image_color_variants %}
        changeVariantButton = function(selector, parentSelector) {
            selector.siblings().removeClass("selected");
            selector.addClass("selected");
            var option_id = selector.attr('data-option');
            var parent = selector.closest(parentSelector);
            var selected_option = parent.find('.js-variation-option option').filter(function (el) {
                return el.value == option_id;
            });
            selected_option.prop('selected', true).trigger('change');
            parent.find('.js-insta-variation-label').html(option_id);
        }

        {% if settings.bullet_variants or settings.image_color_variants %}
            {# /* // Color and size variations */ #}

            jQueryNuvem(document).on("click", ".js-insta-variant", function (e) {
                e.preventDefault();
                $this = jQueryNuvem(this);
                changeVariantButton($this, '.js-product-variants-group');
            });

        {% endif %}


        {% if settings.product_color_variants %}

            {# Product color variations #}
            if (window.innerWidth > 767) {
                jQueryNuvem(document).on("click", ".js-color-variant", function(e) {
                    e.preventDefault();
                    $this = jQueryNuvem(this);
                    changeVariantButton($this, '.js-item-product');
                });
            }
        {% endif %}

    {% endif %}

    {% if settings.quick_shop or settings.product_color_variants %}

        LS.registerOnChangeVariant(function(variant){
            {# Show product image on color change #}
            const productContainer = jQueryNuvem('.js-item-product[data-product-id="'+variant.product_id+'"]');
            const current_image = productContainer.find('.js-item-image');
            current_image.attr('srcset', variant.image_url);

            {% if has_item_slider %}

                {# Remove slider when variant changes #}

                const swiperElement = productContainer.find('.js-product-item-slider-container-private.swiper-container-initialized');

                if(swiperElement.length){
                    productContainer.find('.js-product-item-slider-slide-private').removeClass('item-image-slide');
                    setTimeout(function(){
                        const productImageLink = productContainer.find('.js-product-item-image-link-private');
                        const imageToKeep = productContainer.find('.js-swiper-slide-visible img').clone();
                        
                        // Destroy the Swiper instance
                        if (itemProductSliders[variant.product_id]) {
                            itemProductSliders[variant.product_id].destroy(true, true);
                            delete itemProductSliders[variant.product_id];
                        }
                         // Remove the Swiper elements
                         swiperElement.remove();
                         productContainer.find('.js-product-item-slider-pagination-container').remove();

                        // Insert the cloned image into the link
                        productImageLink.append(imageToKeep);

                    },300);
                }
            {% endif %}

            {% if settings.product_hover %}
                {# Remove secondary feature on image updated from changeVariant #}
                productContainer.find(".js-product-item-private-with-secondary-images").addClass("product-item-secondary-images-disabled");
            {% endif %}
        });

    {% endif %}

    {#/*============================================================================
	  #Product detail functions
	==============================================================================*/ #}

	{# /* // Installments */ #}

	{# Installments without interest #}

	function get_max_installments_without_interests(number_of_installment, installment_data, max_installments_without_interests) {
	    if (parseInt(number_of_installment) > parseInt(max_installments_without_interests[0])) {
	        if (installment_data.without_interests) {
	            return [number_of_installment, installment_data.installment_value.toFixed(2)];
	        }
	    }
	    return max_installments_without_interests;
	}

	{# Installments with interest #}

	function get_max_installments_with_interests(number_of_installment, installment_data, max_installments_with_interests) {
	    if (parseInt(number_of_installment) > parseInt(max_installments_with_interests[0])) {
	        if (installment_data.without_interests == false) {
	            return [number_of_installment, installment_data.installment_value.toFixed(2)];
	        }
	    }
	    return max_installments_with_interests;
	}

	{# Updates installments on payment popup for native integrations #}

	function refreshInstallmentv2(price){
        jQueryNuvem(".js-modal-installment-price" ).each(function( el ) {
	        const installment = Number(jQueryNuvem(el).data('installment'));
	        jQueryNuvem(el).text(LS.currency.display_short + (price/installment).toLocaleString('de-DE', {maximumFractionDigits: 2, minimumFractionDigits: 2}));
	    });
	}

	{# /* // Change variant */ #}

	{# Updates price, installments, labels and CTA on variant change #}

	function changeVariant(variant) {
        jQueryNuvem(".js-product-detail .js-shipping-calculator-response").hide();
        jQueryNuvem("#shipping-variant-id").val(variant.id);

	    var parent = jQueryNuvem("body");
	    if (variant.element) {
            parent = jQueryNuvem(variant.element);
            if(parent.hasClass("js-quickshop-container")){
                var quick_id = parent.attr("data-quickshop-id");
                var parent = jQueryNuvem('.js-quickshop-container[data-quickshop-id="'+quick_id+'"]');
            }
	    }

        {% if is_button_variant %}
            {# Updates variants without stock #}
            if(parent.hasClass("js-quickshop-container")){
                var itemContainer = parent.closest('.js-item-product');
                if(itemContainer.hasClass("js-item-slide")){
                    var parent = jQueryNuvem('.js-swiper-slide-visible .js-quickshop-container[data-quickshop-id="'+quick_id+'"]');
                }
                noStockVariants(parent);
            } else {
                noStockVariants();
            }
        {% endif %}

	    var sku = parent.find('.js-product-sku');
	    if(sku.length) {
	        sku.text(variant.sku).show();
	    }

	    {% if settings.product_stock %}
	        var stock = parent.find('.js-product-stock');
	        if (variant.available && (variant.stock === null || variant.stock > 0)) {
	            stock.text('{{ "Hay stock" | translate }}').removeClass('text-danger').addClass('text-primary').show();
	        } else {
	            stock.text('{{ "Sin stock" | translate }}').removeClass('text-primary').addClass('text-danger').show();
	        }
	    {% endif %}

        {# Updates installments on list item and inside payment popup for Payments Apps #}
        
	    var installment_helper = function($element, amount, price){
	        $element.find('.js-installment-amount').text(amount);
	        $element.find('.js-installment-price').attr("data-value", price);
	        $element.find('.js-installment-price').text(LS.currency.display_short + parseFloat(price).toLocaleString('de-DE', { minimumFractionDigits: 2 }));
	        if(variant.price_short && Math.abs(variant.price_number - price * amount) < 1) {
	            $element.find('.js-installment-total-price').text((variant.price_short).toLocaleString('de-DE', { minimumFractionDigits: 2 }));
	        } else {
	            $element.find('.js-installment-total-price').text(LS.currency.display_short + (price * amount).toLocaleString('de-DE', { minimumFractionDigits: 2 }));
	        }
	    };

	    var $payments_module = jQueryNuvem(variant.element + ' .js-product-payments-container');

	    if (variant.installments_data) {
	        var variant_installments = JSON.parse(variant.installments_data);
	        var max_installments_without_interests = [0,0];
	        var max_installments_with_interests = [0,0];

	        {# Hide all installments rows on payments modal #}
	        jQueryNuvem('.js-payment-provider-installments-row').hide();

	        for (let payment_method in variant_installments) {

	            {# Identifies the minimum installment value #}
	            var paymentMethodId = '#installment_' + payment_method.replace(" ", "_") + '_1';
	            var minimumInstallmentValue = jQueryNuvem(paymentMethodId).closest('.js-info-payment-method').attr("data-minimum-installment-value");

                let installments = variant_installments[payment_method];
	            for (let number_of_installment in installments) {
                    let installment_data = installments[number_of_installment];
	                max_installments_without_interests = get_max_installments_without_interests(number_of_installment, installment_data, max_installments_without_interests);
	                max_installments_with_interests = get_max_installments_with_interests(number_of_installment, installment_data, max_installments_with_interests);
	                var installment_container_selector = '#installment_' + payment_method.replace(" ", "_") + '_' + number_of_installment;

	                {# Shows installments rows on payments modal according to the minimum value #}
	                if(minimumInstallmentValue <= installment_data.installment_value) {
	                    jQueryNuvem(installment_container_selector).show();
	                }

	                if(!parent.hasClass("js-quickshop-container")){
	                    installment_helper(jQueryNuvem(installment_container_selector), number_of_installment, installment_data.installment_value.toFixed(2));
	                }
	            }
	        }
	        var $installments_container = jQueryNuvem(variant.element + ' .js-max-installments-container .js-max-installments');
	        var $installments_modal_link = jQueryNuvem(variant.element + ' #btn-installments');
	        var $installmens_card_icon = jQueryNuvem(variant.element + ' .js-installments-credit-card-icon');

	        {% if product.has_direct_payment_only %}
	        var installments_to_use = max_installments_without_interests[0] >= 1 ? max_installments_without_interests : max_installments_with_interests;

	        if(installments_to_use[0] <= 0 ) {
	        {%  else %}
	        var installments_to_use = max_installments_without_interests[0] > 1 ? max_installments_without_interests : max_installments_with_interests;

	        if(installments_to_use[0] <= 1 ) {
	        {% endif %}
	            $installments_container.hide();
	            $installments_modal_link.hide();
	            $payments_module.hide();
	            $installmens_card_icon.hide();
	        } else {
	            $installments_container.show();
	            $installments_modal_link.show();
	            $payments_module.show();
	            $installmens_card_icon.show();
	            installment_helper($installments_container, installments_to_use[0], installments_to_use[1]);
	        }
	    }

	    if (variant.contact) {
	        $payments_module.hide();
	    }

	    if(!parent.hasClass("js-quickshop-container")){
            jQueryNuvem('#installments-modal .js-installments-one-payment').text(variant.price_short).attr("data-value", variant.price_number);
		}

	    if (variant.price_short){
	        parent.find('.js-price-display').text(variant.price_short).show();
	        parent.find('.js-price-display').attr("content", variant.price_number).data('productPrice', variant.price_number_raw);

            parent.find('.js-price-without-taxes').text(variant.price_without_taxes);
            parent.find('.js-price-without-taxes-container').show();

            var $transferBox = parent.find('.js-product-transfer-discount');
            var transferPercentage = parseFloat($transferBox.data('discountPercentage')) || 0;
            if (transferPercentage > 0 && variant.price_number && typeof LS !== "undefined" && LS.currency) {
                var transferPrice = variant.price_number * (100 - transferPercentage) / 100;
                parent.find('.js-transfer-discount-price').text(LS.currency.display_short + transferPrice.toLocaleString('de-DE', { minimumFractionDigits: 2, maximumFractionDigits: 2 }));
                parent.find('.js-product-transfer-discount').css('display', 'flex').show();
            }
	    } else {
	        parent.find('.js-price-display, .js-price-without-taxes-container, .js-product-transfer-discount').hide();
	    }

	    if ((variant.compare_at_price_short) && !(parent.find(".js-price-display").css("display") == "none")) {
	        parent.find('.js-compare-price-display').text(variant.compare_at_price_short).show();
	    } else {
	        parent.find('.js-compare-price-display').hide();
	    }

        var button = parent.find('.js-addtocart');
        const quickshopButtonWording = parent.find('.js-open-quickshop-wording');
        const quickshopButtonIcon = parent.find('.js-open-quickshop-icon');
        button.removeClass('cart').removeClass('contact').removeClass('nostock');
        var $product_shipping_calculator = parent.find("#product-shipping-container");

        var $stockStatus = parent.find('.js-product-stock-status');
        if ($stockStatus.length) {
            if (variant.available && (variant.stock === null || variant.stock > 0)) {
                $stockStatus.removeClass('nostock');
                $stockStatus.find('.stock-pulse-dot').removeClass('nostock');
                $stockStatus.find('.js-stock-status-text').text('{{ "Hay stock" | translate }}');
            } else {
                $stockStatus.addClass('nostock');
                $stockStatus.find('.stock-pulse-dot').addClass('nostock');
                $stockStatus.find('.js-stock-status-text').text('{{ "Sin stock" | translate }}');
            }
        }

        {# Update CTA wording and status #}

	    {% if not store.is_catalog %}
            if (!variant.available){
                button.val('{{ "Sin stock" | translate }}');
                button.addClass('nostock');
                button.attr('disabled', 'disabled');
                quickshopButtonWording.text('{{ "Sin stock" | translate }}');
                quickshopButtonIcon.addClass("d-none").removeClass("d-md-inline");
                $product_shipping_calculator.hide();
            } else if (variant.contact) {
                button.val('{{ "Consultar precio" | translate }}');
                button.addClass('contact');
                button.removeAttr('disabled');
                quickshopButtonWording.text('{{ "Consultar precio" | translate }}');
                quickshopButtonIcon.addClass("d-none").removeClass("d-md-inline");
                $product_shipping_calculator.hide();
            } else {
                button.val('{{ "Agregar al carrito" | translate }}');
                button.addClass('cart');
                button.removeAttr('disabled');
                quickshopButtonWording.text('{{ "Comprar" | translate }}');
                quickshopButtonIcon.addClass("d-md-inline");
                $product_shipping_calculator.show();
            }

	    {% endif %}

        {% if template == 'product' %}
            const base_price = Number(jQueryNuvem("#price_display").attr("content"));
            refreshInstallmentv2(base_price);
        {% endif %}

        {% if settings.last_product %}
            if(variant.stock == 1) {
                parent.find('.js-last-product').show();
            } else {
                parent.find('.js-last-product').hide();
            }
        {% endif %}


        {# Update shipping on variant change #}

        LS.updateShippingProduct();

        zipcode_on_changevariant = jQueryNuvem("#product-shipping-container .js-shipping-input").val();
        jQueryNuvem("#product-shipping-container .js-shipping-calculator-current-zip").text(zipcode_on_changevariant);

        {% if cart.free_shipping.min_price_free_shipping.min_price %}
            {# Updates free shipping bar #}

            LS.freeShippingProgress(true, parent);

        {% endif %}

        LS.subscriptionChangeVariant(variant);
	}

	{# /* // Trigger change variant */ #}

    jQueryNuvem(document).on("change", ".js-variation-option", function(e) {
        var $parent = jQueryNuvem(this).closest(".js-product-variants");
        var $variants_group = jQueryNuvem(this).closest(".js-product-variants-group");
        var $quickshop_parent_wrapper = jQueryNuvem(this).closest(".js-quickshop-container");

        {# If quickshop is used from modal, use quickshop-id from the item that opened it #}

        var quick_id = $quickshop_parent_wrapper.attr("data-quickshop-id");

        if($parent.hasClass("js-product-quickshop-variants")){

            var $quickshop_parent = jQueryNuvem(this).closest(".js-item-product");

            {# Target visible slider item if necessary #}
            
            if($quickshop_parent.hasClass("js-item-slide")){
                var $quickshop_variant_selector = '.js-swiper-slide-visible .js-quickshop-container[data-quickshop-id="'+quick_id+'"]';
            }else{
                var $quickshop_variant_selector = '.js-quickshop-container[data-quickshop-id="'+quick_id+'"]';
            }

            LS.changeVariant(changeVariant, $quickshop_variant_selector);

            {% if settings.product_color_variants or settings.bullet_variants or settings.image_color_variants %}
                {# Match selected color variant with selected quickshop variant #}

                var selected_option_id = jQueryNuvem(this).val();
                var $color_parent_to_update = jQueryNuvem('.js-quickshop-container[data-quickshop-id="'+quick_id+'"]');

                {# Update all color buttons on several places (quickshop, item, product detail) #}
                $color_parent_to_update.find('.js-color-variant[data-option="'+selected_option_id+'"]').addClass("selected").siblings().removeClass("selected");
                {# Update this specific variant button #}
                $variants_group.find('.js-insta-variant[data-option="'+selected_option_id+'"]').addClass("selected").siblings().removeClass("selected");
            {% endif %}

        } else {
            LS.changeVariant(changeVariant, '#single-product');
        }

        {# Offer and discount labels update #}

        var $this_product_container = jQueryNuvem(this).closest(".js-product-container");

        if($this_product_container.hasClass("js-quickshop-container")){
            var this_quickshop_id = $this_product_container.attr("data-quickshop-id");
            var $this_product_container = jQueryNuvem('.js-product-container[data-quickshop-id="'+this_quickshop_id+'"]');
        }
        var $this_compare_price = $this_product_container.find(".js-compare-price-display");
        var $this_price = $this_product_container.find(".js-price-display");
        var $installment_container = $this_product_container.find(".js-product-payments-container");
        var $installment_text = $this_product_container.find(".js-max-installments-container");
        var $this_add_to_cart = $this_product_container.find(".js-prod-submit-form");

        // Get the current product discount percentage value
        var current_percentage_value = $this_product_container.find(".js-offer-percentage");

        // Get the current product price and promotional price
        var compare_price_value = $this_compare_price.html();
        var price_value = $this_price.html();

        // Calculate new discount percentage based on difference between filtered old and new prices
        const percentageDifference = window.moneyDifferenceCalculator.percentageDifferenceFromString(compare_price_value, price_value);
        if(percentageDifference){
            $this_product_container.find(".js-offer-percentage").text(percentageDifference);
            $this_product_container.find(".js-offer-label").css("display" , "table");
        }

        if ($this_compare_price.css("display") == "none" || !percentageDifference) {
            $this_product_container.find(".js-offer-label").hide();
        }
        if ($this_add_to_cart.hasClass("nostock")) {
            var $stockLabel = $this_product_container.find(".js-stock-label");
            if (!$stockLabel.text().trim()) {
                $stockLabel.text($stockLabel.data('label'));
            }
            $stockLabel.show();
            $this_product_container.find(".js-offer-label").hide();
        }
        else {
            $this_product_container.find(".js-stock-label").hide();
	    }
	    if ($this_price.css('display') == 'none'){
	        $installment_container.hide();
	        $installment_text.hide();
	    }else{
	        $installment_text.show();
	    }
	});

	{# /* // Submit to contact */ #}

	{# Submit to contact form when product has no price #}

    jQueryNuvem(".js-product-form").on("submit", function (e) {
	    var button = jQueryNuvem(e.currentTarget).find('[type="submit"]');
	    button.attr('disabled', 'disabled');
	    if ((button.hasClass('contact')) || (button.hasClass('catalog'))) {
	        e.preventDefault();
	        var product_id = jQueryNuvem(e.currentTarget).find("input[name='add_to_cart']").val();
	        window.location = "{{ store.contact_url | escape('js') }}?product=" + product_id;
	    } else if (button.hasClass('cart')) {
	        button.val('{{ "Agregando..." | translate }}');
	    }
	});

    {% set home_product_main = template == 'home' ? sections.featured.products %}

    {% set native_videos_enabled = false %}
    {% if template == 'product' and product.hasNativeVideos %}
        {% set native_videos_enabled = true %}
    {% endif %}
    {% if home_product_main %}
        {# on the home, if there is at least one featured product with native videos, we enable them #}
        {% for product in sections.featured.products %}
            {% if product.hasNativeVideos %}
                {% set native_videos_enabled = true %}
            {% endif %}
        {% endfor %}
    {% endif %}

	{% if template == 'product' or home_product_main %}
       
        {% if native_videos_enabled %}
            var stream_videos = [];
            function initAllVideos(){
                jQueryNuvem(".js-external-video-iframe").each(function($el){
                    const player = Stream(document.getElementById($el.id));
                    stream_videos.push(player);
                });
            }
            initAllVideos();
            function pauseAllVideos(){
stream_videos.forEach(function(player){
                    player.pause();
                });
            }
            jQueryNuvem(".js-play-native-button").on("click", function($el){
                pauseAllVideos();
                const link = jQueryNuvem(this);
                const id = jQueryNuvem(this).data("video_uid");
                const iframe = jQueryNuvem("#video-" + id);
                const image = jQueryNuvem("img[data-video_uid='" + id + "']");
                const parent = jQueryNuvem(this).parent(".embed-responsive-16by9");
                const container = jQueryNuvem("div[data-video_uid='" + id + "']");
                iframe.attr("src", iframe.data("src"));
                container.show();
                image.hide();
                link.hide().removeClass("d-md-block");
                parent.removeClass("embed-responsive-16by9");
                let allowAttr = iframe.attr("allow");

                if (allowAttr) {
                    allowAttr = allowAttr
                        .split(";")
                        .map(item => item.trim())
                        .filter(item => item && item !== "autoplay")
                        .join("; ");

                    iframe.attr("allow", allowAttr + ";");
                }
            });
        {% endif %}


        var has_multiple_slides = false;

        {% if template == 'product' and (product.media_count > 1 or video_url) %}
            var has_multiple_slides = true;
        {% else %}
            var product_images_amount = jQueryNuvem(".js-swiper-product").attr("data-product-images-amount");
            if(product_images_amount > 1) {
                var has_multiple_slides = true;
            }
        {% endif %}

	    {# /* // Product slider */ #}

        {% if template == 'product' %}

            {% block product_fancybox %}
                Fancybox.bind('[data-fancybox="product-gallery"]', {
                    Toolbar: {
                        items: {
                            close: {
                                html: '{% include "snipplets/svg/times.tpl" with {svg_custom_class: "icon-inline icon-lg svg-icon-text"} %}',
                            },
                            counter: {
                                class: 'pt-2 mt-1',
                                type: 'div',
                                html: '<span data-fancybox-index=""></span>&nbsp;/&nbsp;<span data-fancybox-count=""></span>',
                                position: 'center',
                            },
                        },
                    },
                    Carousel: {
                        Navigation: {
                            classNames: {
                                button: 'btn',
                                next: 'swiper-button-next',
                                prev: 'swiper-button-prev',
                            },
                            prevTpl: '{% include "snipplets/svg/chevron-left.tpl" with {svg_custom_class: "icon-inline icon-lg svg-icon-invert"} %}',
                            nextTpl: '{% include "snipplets/svg/chevron-right.tpl" with {svg_custom_class: "icon-inline icon-lg svg-icon-invert"} %}',
                        },
                    },
                    Thumbs: { autoStart: false },
                    on: {
                        shouldClose: (fancybox, slide) => {
                            {# Update position of the slider #}
                            productSwiper.slideTo( fancybox.getSlide().index, 0 );
                        },
                        {% if native_videos_enabled %}
                            "Carousel.change": (fancybox) => {
                                pauseAllVideos();
                            },
                        {% endif %}
                    },
                });
            {% endblock %}
        {% endif %}

        function productSliderNav(){

            var width = window.innerWidth;

            var productSwiper = null;
            createSwiper(
                '.js-swiper-product', {
                    lazy: true,
                    slidesPerView: 'auto',
                    threshold: 5,
                    centerInsufficientSlides: true,
                    watchOverflow: true,
                    pagination: {
                        el: '.js-swiper-product-pagination',
                        clickable: true,
                    },
                    navigation: {
                        nextEl: '.js-swiper-product-next',
                        prevEl: '.js-swiper-product-prev',
                    },
                    on: {
                        {% if product.video_url and template == 'product' %}
                            init: function () {
                                if (window.innerWidth < 768) {
                                    productSwiperHeight = jQueryNuvem(".js-swiper-product").height();
                                    jQueryNuvem(".js-product-video-slide").height(productSwiperHeight);
                                }
                            },
                            slideChangeTransitionEnd: function () {
                                const $parent = jQueryNuvem(this.el).closest(".js-product-detail");
                                const $labelsFloatingGroup = $parent.find(".js-labels-floating-group");
                                if(jQueryNuvem(".js-product-video-slide").hasClass("swiper-slide-active")){
                                    $labelsFloatingGroup.fadeOut(100);
                                }else{
                                    $labelsFloatingGroup.fadeIn(100);
                                }
                                jQueryNuvem('.js-video').show();
                                jQueryNuvem('.js-video-iframe').hide().find("iframe").remove();
                            },
                        {% endif %}
                        {% if native_videos_enabled %}
                            slideChange : function () {
                                pauseAllVideos();
                            },
                        {% endif %}
                    },
                },
                function(swiperInstance) {
                    productSwiper = swiperInstance;
                }
            );

            {% if template == 'product' %}
                {{ block ('product_fancybox') }}
            {% endif %}

            if(has_multiple_slides){
                LS.registerOnChangeVariant(function(variant){
                    var liImage = jQueryNuvem('.js-swiper-product').find("[data-image='"+variant.image+"']");
                    var selectedPosition = liImage.data('imagePosition');
                    var slideToGo = parseInt(selectedPosition);
                    productSwiper.slideTo(slideToGo);
                    jQueryNuvem(".js-product-slide-img").removeClass("js-active-variant");
                    liImage.find(".js-product-slide-img").addClass("js-active-variant");
                });

                jQueryNuvem(".js-product-thumb").on("click", function(e){
                    e.preventDefault();
                    jQueryNuvem(".js-product-thumb").removeClass("selected");
                    jQueryNuvem(e.currentTarget).addClass("selected");
                    var thumbLoop = jQueryNuvem(e.currentTarget).data("thumbLoop");
                    var slideToGo = parseInt(thumbLoop);
                    productSwiper.slideTo(slideToGo);
                    if(jQueryNuvem(e.currentTarget).hasClass("js-product-thumb-modal")){
                         var video_id = jQueryNuvem(e.currentTarget).data("video_id");
                        if(video_id){
                            jQueryNuvem('#trigger-video-modal-' + video_id).trigger('click');
                            return;
                        }
                        jQueryNuvem('.js-swiper-product').find("[data-image-position='"+slideToGo+"'] .js-product-slide-link").trigger('click');
                    }
                });
            }
        }

        createSwiper('.js-swiper-product-thumbs', {
            lazy: true,
            watchOverflow: true,
            threshold: 5,
            direction: 'vertical',
            navigation: {
                nextEl: '.js-swiper-product-thumbs-next',
                prevEl: '.js-swiper-product-thumbs-prev',
            },
            slidesPerView: 'auto',
            on: {
                afterInit: function () {
                    hideSwiperControls(".js-swiper-product-thumbs-prev", ".js-swiper-product-thumbs-next");
                },
            },
        });

        productSliderNav()

        {# /* // Pinterest sharing */ #}

        jQueryNuvem('.js-pinterest-share').on("click", function(e){
            e.preventDefault();
            jQueryNuvem(".pinterest-hidden a").get()[0].click();
        });

	{% endif %}

    {# Product quantity #}

    jQueryNuvem(document).on("click", ".js-quantity .js-quantity-up", function (e) {
        $quantity_input = jQueryNuvem(this).closest(".js-quantity").find(".js-quantity-input");
        $quantity_input.val( parseInt($quantity_input.val(), 10) + 1);
    });

    jQueryNuvem(document).on("click", ".js-quantity .js-quantity-down", function (e) {
        $quantity_input = jQueryNuvem(this).closest(".js-quantity").find(".js-quantity-input");
        quantity_input_val = $quantity_input.val();
        if (quantity_input_val>1) {
            $quantity_input.val( parseInt($quantity_input.val(), 10) - 1);
        }
    });


	{#/*============================================================================
	  #Cart
	==============================================================================*/ #}

    {% if cart.free_shipping.min_price_free_shipping.min_price %}

        {# Updates free progress on page load #}

        LS.freeShippingProgress(true);

    {% endif %}

    {# /* // Position of cart page summary */ #}

    var head_height = jQueryNuvem(".js-head-main").outerHeight();

    if (window.innerWidth > 768) {
        {% if settings.head_fix_desktop %}
            jQueryNuvem("#cart-sticky-summary").css("top" , (head_height + 10).toString() + 'px');
        {% else %}
            jQueryNuvem("#cart-sticky-summary").css("top" , "10px");
        {% endif %}
    }


    {# /* // Add to cart */ #}

    function getQuickShopImgSrc(element){
        const image = jQueryNuvem(element).closest('.js-quickshop-container').find('img');
        return String(image.attr('srcset')); 
    }

    jQueryNuvem(document).on("click", ".js-addtocart:not(.js-addtocart-placeholder)", function (e) {

        {# Button variables for transitions on add to cart #}

        var $productContainer = jQueryNuvem(this).closest('.js-product-container');
        var $productVariants = $productContainer.find(".js-variation-option");
        var $productButton = $productContainer.find("input[type='submit'].js-addtocart");

        {# Define if event comes from quickshop, product page or cross selling #}

        var isQuickShop = $productContainer.hasClass('js-quickshop-container');
        if (isQuickShop) {
            var $productButtonContainer = $productButton.closest(".js-item-submit-container");
        }
        var isCrossSelling = $productContainer.hasClass('js-cross-selling-container');
        var $quickshopBagIcon = $productButton.next(".js-quickshop-bag");
        var $productButtonPlaceholder = $productContainer.find(".js-addtocart-placeholder");
        var $productButtonText = $productButtonPlaceholder.find(".js-addtocart-text");
        var $productButtonAdding = $productButtonPlaceholder.find(".js-addtocart-adding");
        var $productButtonSuccess = $productButtonPlaceholder.find(".js-addtocart-success");

        {# Added item information for notification #}

        if (isCrossSelling) {
            var imageSrc = $productContainer.find('.js-cross-selling-product-image').attr('src');
            var quantity = $productContainer.data('quantity')
            var name = $productContainer.find('.js-cross-selling-product-name').text();
            var price = $productContainer.find('.js-cross-selling-promo-price').text();
            var addedToCartCopy = $productContainer.data('add-to-cart-translation');
        } else if (!isQuickShop) {
            if(jQueryNuvem(".js-product-slide-img.js-active-variant").length) {
                var $activeVariantImg = $productContainer.find('.js-product-slide-img.js-active-variant');
                var imageSrc = $activeVariantImg.attr('srcset') || $activeVariantImg.data('srcset');
            } else {
                var $defaultImg = $productContainer.find('.js-product-slide-img');
                var imageSrc = $defaultImg.attr('srcset') || $defaultImg.data('srcset');
            }
            
            imageSrc = imageSrc ? imageSrc.split(' ')[0] : '';
            var quantity = $productContainer.find('.js-quantity-input').val();
            var name = $productContainer.find('.js-product-name').text();
            var price = $productContainer.find('.js-price-display').text();
            var addedToCartCopy = "{{ 'Agregar al carrito' | translate }}";
        } else {
            var imageSrc = getQuickShopImgSrc(this);
            var quantity = 1;
            var name = $productContainer.find('.js-item-name').text();
            var price = $productContainer.find('.js-price-display').text().trim();
            var addedToCartCopy = "{{ 'Comprar' | translate }}";
            if ($productContainer.hasClass("js-quickshop-has-variants")) {
                var addedToCartCopy = "{{ 'Agregar al carrito' | translate }}";
            }else{
                var addedToCartCopy = "{{ 'Comprar' | translate }}";
            }
        }

        if (!jQueryNuvem(this).hasClass('contact')) {

            {% if settings.ajax_cart %}
                e.preventDefault();
            {% endif %}

            {# Hide real button and show button placeholder during event #}

            $productButton.hide();
            $quickshopBagIcon.hide();
            if (isQuickShop) {
                $productButtonContainer.hide();
            }
            $productButtonPlaceholder.css('display' , 'block');
            $productButtonText.fadeOut();
            $productButtonAdding.addClass("active");

            {# Restore button state in case of error #}

            function restore_button_initial_state(){
                $productButtonAdding.removeClass("active");
                $productButtonText.fadeIn();
                $productButtonPlaceholder.removeAttr("style").hide();
                $productButton.show();
                {% if columns_mobile == 2 %}
                    if (window.innerWidth > 768) {
                {% endif %}
                $quickshopBagIcon.show();
                {% if columns_mobile == 2 %}
                    }
                {% endif %}
                if (isQuickShop) {
                    $productButtonContainer.show();
                }
            }

            {# Restore button state for subscriptions stock error #}

            var subscription_callback_error = function() {
                setTimeout(function() {
                    restore_button_initial_state();
                }, 500);
            }

            {# Handle subscribable product submit #}

            LS.subscriptionSubmit($productContainer, subscription_callback_error, e);

            {% if settings.ajax_cart %}

                var callback_add_to_cart = function(html_notification_related_products, html_notification_cross_selling) {

                    {# Fill notification info #}

                    jQueryNuvem('.js-cart-notification-item-img').attr('srcset', imageSrc);
                    jQueryNuvem('.js-cart-notification-item-name').text(name);
                    jQueryNuvem('.js-cart-notification-item-quantity').text(quantity);
                    jQueryNuvem('.js-cart-notification-item-price').text(price);

                    LS.updateNotificationDiscountLabel($productContainer[0]);

                    if($productVariants.length){
                        var output = [];

                        $productVariants.each( function(el){
                            var variants = jQueryNuvem(el);
                            output.push(variants.val());
                        });
                        jQueryNuvem(".js-cart-notification-item-variant-container").show();
                        jQueryNuvem(".js-cart-notification-item-variant").text(output.join(', '))
                    }else{
                        jQueryNuvem(".js-cart-notification-item-variant-container").hide();
                    }

                    {# Set products amount wording visibility #}

                    var cartItemsBadge = jQueryNuvem(".js-cart-widget-amount");
                    var cartItemsMoney = jQueryNuvem(".js-cart-widget-total");
                    var cartItemsAmount = cartItemsBadge.text();

                    cartItemsBadge.removeClass("d-none d-md-inline-block");
                    
                    if (window.innerWidth > 768) {
                        cartItemsMoney.removeClass("d-none d-md-inline-block");
                    }

                    if(cartItemsAmount > 1){
                        jQueryNuvem(".js-cart-counts-plural").show();
                        jQueryNuvem(".js-cart-counts-singular").hide();
                    }else{
                        jQueryNuvem(".js-cart-counts-singular").show();
                        jQueryNuvem(".js-cart-counts-plural").hide();
                    }

                    {# Show button placeholder with transitions #}

                    $productButtonAdding.removeClass("active");
                    $productButtonSuccess.addClass("active");
                    if (isQuickShop) {
                        $productButtonContainer.show();
                    }

                    setTimeout(function(){
                        $productButtonSuccess.removeClass("active");
                        $productButtonText.fadeIn();
                    },2000);
                    setTimeout(function(){
                        $productButtonPlaceholder.removeAttr("style").hide();
                        $productButton.show();
                        {% if columns_mobile == 2 %}
                            if (window.innerWidth > 768) {
                        {% endif %}
                        $quickshopBagIcon.show();
                        {% if columns_mobile == 2 %}
                            }
                        {% endif %}
                    },3000);

                    $productContainer.find(".js-added-to-cart-product-message").slideDown();

                    if (isQuickShop) {
                        jQueryNuvem("#quickshop-modal").removeClass('modal-show');
                        jQueryNuvem(".js-modal-overlay[data-modal-id='#quickshop-modal']").hide();
                        jQueryNuvem("body").removeClass("overflow-none");
                        restoreQuickshopForm();
                        if (window.innerWidth < 768) {
                            cleanURLHash();
                        }
                    }

                    let notificationWithRelatedProducts = false;

                    {% if settings.add_to_cart_recommendations %}

                        {# Show added to cart product related products #}

                        function recommendProductsOnAddToCart(){

                            jQueryNuvem('.js-related-products-notification-container').html("");

                            modalOpen('#related-products-notification');

                            jQueryNuvem('.js-related-products-notification-container').html(html_notification_related_products).show();

                            {# Recommendations swiper #}

                            // Set loop for recommended products

                            function calculateRelatedNotificationLoopVal(sectionSelector) {
                                let productsAmount = jQueryNuvem(sectionSelector).attr("data-related-amount");
                                let loopVal = false;
                                const applyLoop = (window.innerWidth < 768 && productsAmount > 2.5) || (window.innerWidth > 768 && productsAmount > 3);
                                
                                if (applyLoop) {
                                    loopVal = true;
                                }
                                
                                return loopVal;
                            }

                            let cartRelatedLoopVal = calculateRelatedNotificationLoopVal(".js-related-products-notification");

                            // Create new swiper on add to cart

                            createSwiper('.js-swiper-related-products-notification', {
                                lazy: true,
                                loop: cartRelatedLoopVal,
                                watchOverflow: true,
                                threshold: 5,
                                watchSlideProgress: true,
                                watchSlidesVisibility: true,
                                spaceBetween: itemSwiperSpaceBetween,
                                slideVisibleClass: 'js-swiper-slide-visible',
                                slidesPerView: 2.5,
                                navigation: {
                                    nextEl: '.js-swiper-related-products-notification-next',
                                    prevEl: '.js-swiper-related-products-notification-prev',
                                },
                                on: {
                                    afterInit: function () {
                                        hideSwiperControls(".js-swiper-related-products-notification-prev", ".js-swiper-related-products-notification-next");
                                    },
                                },
                                breakpoints: {
                                    768: {
                                        slidesPerView: 3.5,
                                    }
                                }
                            });
                        }
                        
                        notificationWithRelatedProducts = html_notification_related_products != null;

                        if(notificationWithRelatedProducts){
                            if (isQuickShop) {
                                setTimeout(function(){
                                    recommendProductsOnAddToCart();
                                },300);
                            }else{
                                recommendProductsOnAddToCart();
                            }
                        }

                    {% endif %}

                    let shouldShowCrossSellingModal = html_notification_cross_selling != null;

                    if(!notificationWithRelatedProducts){

                        const cartOpenType = jQueryNuvem("#modal-cart").attr('data-cart-open-type');

                        if((cartOpenType === 'show_cart') && !shouldShowCrossSellingModal){

                            {# Open cart on add to cart #}

                            modalOpen('#modal-cart', 'openFullScreenWithoutClick');

                        }else{

                            {# Show added to cart notification #}

                            setTimeout(function(){
                                jQueryNuvem(".js-alert-added-to-cart").show().addClass("notification-visible").removeClass("notification-hidden");
                            },500);

                            if (!cookieService.get('first_product_added_successfully')) {
                                cookieService.set('first_product_added_successfully', 1, 7 );
                            } else{
                                setTimeout(function(){
                                    jQueryNuvem(".js-alert-added-to-cart").removeClass("notification-visible").addClass("notification-hidden");
                                    setTimeout(function(){
                                        jQueryNuvem('.js-cart-notification-item-img').attr('src', '');
                                        jQueryNuvem(".js-alert-added-to-cart").hide();
                                    },2000);
                                },8000);
                            }
                        }
                    }

                    {# Display cross-selling promotion modal #}

                    if (html_notification_cross_selling != null) {
                        jQueryNuvem('.js-cross-selling-modal-body').html("");
                        modalOpen('#js-cross-selling-modal');
                        jQueryNuvem('.js-cross-selling-modal-body').html(html_notification_cross_selling).show();
                    }

                    {# Change prices on cross-selling promotion modal #}

                    const crossSellingContainer = document.querySelector('.js-cross-selling-container');

                    if (crossSellingContainer) {
                        LS.fillCrossSelling(crossSellingContainer);
                    }

                    {# Update shipping input zipcode on add to cart #}

                    {# Use zipcode from input if user is in product page, or use zipcode cookie if is not #}

                    if (jQueryNuvem("#product-shipping-container .js-shipping-input").val()) {
                        zipcode_on_addtocart = jQueryNuvem("#product-shipping-container .js-shipping-input").val();
                        jQueryNuvem("#cart-shipping-container .js-shipping-input").val(zipcode_on_addtocart);
                        jQueryNuvem(".js-shipping-calculator-current-zip").text(zipcode_on_addtocart);
                    } else if (cookieService.get('calculator_zipcode')){
                        var zipcode_from_cookie = cookieService.get('calculator_zipcode');
                        jQueryNuvem('.js-shipping-input').val(zipcode_from_cookie);
                        jQueryNuvem(".js-shipping-calculator-current-zip").text(zipcode_from_cookie);
                    }


                    {# Update free shipping wording #}

                    jQueryNuvem(".js-fs-add-this-product").hide();
                    jQueryNuvem(".js-fs-add-one-more").show();

                    {# Automatically close the cross-selling modal by triggering its close button #}

                    if (isCrossSelling) {
                        jQueryNuvem('#js-cross-selling-modal .js-modal-close').trigger('click');
                    }
                }
                var callback_error = function(){
                    
                    {# Restore real button visibility in case of error #}
                    restore_button_initial_state();
                }
                $prod_form = jQueryNuvem(this).closest("form");
                LS.addToCartEnhanced(
                    $prod_form,
                    addedToCartCopy,
                    '{{ "Agregando..." | translate }}',
                    '{{ "No hay más stock de este producto." | translate }}',
                    {{ store.editable_ajax_cart_enabled ? 'true' : 'false' }},
                        callback_add_to_cart,
                        callback_error
                );
            {% endif %}
        }
    });


    {# /* // Cart quantitiy changes */ #}

    jQueryNuvem(document).on("keypress", ".js-cart-quantity-input", function (e) {
        if (e.which != 8 && e.which != 0 && (e.which < 48 || e.which > 57)) {
            return false;
        }
    });

    jQueryNuvem(document).on("focusout", ".js-cart-quantity-input", function (e) {
        var itemID = jQueryNuvem(this).attr("data-item-id");
        var itemVAL = jQueryNuvem(this).val();
        if (itemVAL == 0) {
            var r = confirm("{{ '¿Seguro que quieres borrar este artículo?' | translate }}");
            if (r == true) {
                LS.removeItem(itemID, true);
            } else {
                jQueryNuvem(this).val(1);
            }
        } else {
            LS.changeQuantity(itemID, itemVAL, true);
        }
    });

    {# /* // Empty cart alert */ #}

    jQueryNuvem(".js-trigger-empty-cart-alert").on("click", function (e) {
        e.preventDefault();
        let emptyCartAlert = jQueryNuvem(".js-mobile-nav-empty-cart-alert").fadeIn(100);
        setTimeout(() => emptyCartAlert.fadeOut(500), 1500);
    });

    {# /* // Update amount wording */ #}

    document.addEventListener( 'cart.released', () => {
        const cart_amount = jQueryNuvem(".js-cart-widget-amount").text();
        if(cart_amount == 1) {
            jQueryNuvem(".js-amount-one-item").show();
            jQueryNuvem(".js-amount-many-items").hide();
        }else{
            jQueryNuvem(".js-amount-one-item").hide();
            jQueryNuvem(".js-amount-many-items").show();
        }
    });

    {# /* // Go to checkout */ #}

    {# Clear cart notification cookie after consumers continues to checkout #}

    jQueryNuvem('form[action="{{ store.cart_url | escape('js') }}"]').on("submit", function() {
        cookieService.remove('first_product_added_successfully');
    });


	{#/*============================================================================
	  #Shipping calculator
	==============================================================================*/ #}

    {# /* // Update calculated cost wording */ #}

    {% if settings.shipping_calculator_cart_page %}
        if (jQueryNuvem('.js-selected-shipping-method').length) {
            LS.ShippingDiscountRow.apply(jQueryNuvem('.js-selected-shipping-method')[0], {});
            jQueryNuvem("#shipping-cost").removeClass('opacity-40');
        }
    {% endif %}

	{# /* // Select and save shipping function */ #}

    selectShippingOption = function(elem, save_option) {
        jQueryNuvem(".js-shipping-method, .js-branch-method").removeClass('js-selected-shipping-method');
        jQueryNuvem(elem).addClass('js-selected-shipping-method');

        {% if settings.shipping_calculator_cart_page %}

            LS.ShippingDiscountRow.apply(elem, {});
            jQueryNuvem("#shipping-cost").removeClass('opacity-40');

        {% endif %}

        if (save_option) {
            LS.saveCalculatedShipping(true);
        }
        if (jQueryNuvem(elem).hasClass("js-shipping-method-hidden")) {
            {# Toggle other options visibility depending if they are pickup or delivery for cart and product at the same time #}
            if (jQueryNuvem(elem).hasClass("js-pickup-option")) {
                jQueryNuvem(".js-other-pickup-options, .js-show-other-pickup-options .js-shipping-see-less").show();
                jQueryNuvem(".js-show-other-pickup-options .js-shipping-see-more").hide();
            } else {
                jQueryNuvem(".js-other-shipping-options, .js-show-more-shipping-options .js-shipping-see-less").show();
                jQueryNuvem(".js-show-more-shipping-options .js-shipping-see-more").hide()
            }
        }
    };

    {# Apply zipcode saved by cookie if there is no zipcode saved on cart from backend #}

    if (cookieService.get('calculator_zipcode')) {

        {# If there is a cookie saved based on previous calcualtion, add it to the shipping input to triggert automatic calculation #}

        var zipcode_from_cookie = cookieService.get('calculator_zipcode');

        {% if settings.ajax_cart %}

            {# If ajax cart is active, target only product input to avoid extra calulation on empty cart #}

            jQueryNuvem('#product-shipping-container .js-shipping-input').val(zipcode_from_cookie);

        {% else %}

            {# If ajax cart is inactive, target the only input present on screen #}

            jQueryNuvem('.js-shipping-input').val(zipcode_from_cookie);

        {% endif %}

        jQueryNuvem(".js-shipping-calculator-current-zip").text(zipcode_from_cookie);

        {# Hide the shipping calculator and show spinner  #}

        jQueryNuvem(".js-shipping-calculator-head").addClass("with-zip").removeClass("with-form");
        jQueryNuvem(".js-shipping-calculator-with-zipcode").addClass("transition-up-active");
        jQueryNuvem(".js-shipping-calculator-spinner").show();
    } else {

        {# If there is no cookie saved, show calcualtor #}

        jQueryNuvem(".js-shipping-calculator-form").addClass("transition-up-active");
    }

    {# Remove shipping suboptions from DOM to avoid duplicated modals #}

    removeShippingSuboptions = function(){
        var shipping_suboptions_id = jQueryNuvem(".js-modal-shipping-suboptions").attr("id");
        jQueryNuvem("#" + shipping_suboptions_id).remove();
        jQueryNuvem('.js-modal-overlay[data-modal-id="#' + shipping_suboptions_id + '"').remove();
    };

    {# /* // Calculate shipping function */ #}


    jQueryNuvem(".js-calculate-shipping").on("click", function (e) {
	    e.preventDefault();

        {# Take the Zip code to all shipping calculators on screen #}
        let shipping_input_val = jQueryNuvem(e.currentTarget).closest(".js-shipping-calculator-form").find(".js-shipping-input").val();

        jQueryNuvem(".js-shipping-input").val(shipping_input_val);

        {# Calculate on page load for both calculators: Product and Cart #}

        if (jQueryNuvem(".js-cart-item").length) {
            LS.calculateShippingAjax(
            jQueryNuvem('#cart-shipping-container').find(".js-shipping-input").val(),
            '{{store.shipping_calculator_url | escape('js')}}',
            jQueryNuvem("#cart-shipping-container").closest(".js-shipping-calculator-container") );
        }

        jQueryNuvem(".js-shipping-calculator-current-zip").html(shipping_input_val);
        removeShippingSuboptions();
	});

	{# /* // Calculate shipping by submit */ #}

    jQueryNuvem(".js-shipping-input").on('keydown', function (e) {
	    var key = e.which ? e.which : e.keyCode;
	    var enterKey = 13;
	    if (key === enterKey) {
	        e.preventDefault();
            jQueryNuvem(e.currentTarget).closest(".js-shipping-calculator-form").find(".js-calculate-shipping").trigger('click');
	        if (window.innerWidth < 768) {
                jQueryNuvem(e.currentTarget).trigger('blur');
	        }
	    }
	});

    {# /* // Shipping and branch click */ #}

    jQueryNuvem(document).on("change", ".js-shipping-method, .js-branch-method", function (e) {
        selectShippingOption(this, true);
        jQueryNuvem(".js-shipping-method-unavailable").hide();
    });

    {# /* // Select shipping first option on results */ #}

    jQueryNuvem(document).on('shipping.options.checked', '.js-shipping-method', function (e) {
        let shippingPrice = jQueryNuvem(this).attr("data-price");
        LS.addToTotal(shippingPrice);

        let total = (LS.data.cart.total / 100) + parseFloat(shippingPrice);
        jQueryNuvem(".js-cart-widget-total").html(LS.formatToCurrency(total));

        selectShippingOption(this, false);
    });

    {# /* // Toggle more shipping options */ #}

    jQueryNuvem(document).on("click", ".js-toggle-more-shipping-options", function(e) {
	    e.preventDefault();

        {# Toggle other options depending if they are pickup or delivery for cart and product at the same time #}

        if(jQueryNuvem(this).hasClass("js-show-other-pickup-options")){
            jQueryNuvem(".js-other-pickup-options").slideToggle(600);
            jQueryNuvem(".js-show-other-pickup-options .js-shipping-see-less, .js-show-other-pickup-options .js-shipping-see-more").toggle();
        }else{
            jQueryNuvem(".js-other-shipping-options").slideToggle(600);
            jQueryNuvem(".js-show-more-shipping-options .js-shipping-see-less, .js-show-more-shipping-options .js-shipping-see-more").toggle();
        }
	});

    {# /* // Calculate shipping on page load */ #}

    {# Only shipping input has value, cart has saved shipping and there is no branch selected #}

    calculateCartShippingOnLoad = function() {
        {# Triggers function when a zipcode input is filled #}
        if (jQueryNuvem("#cart-shipping-container .js-shipping-input").val()) {
            // If user already had calculated shipping: recalculate shipping
            setTimeout(function() {
                LS.calculateShippingAjax(
                    jQueryNuvem('#cart-shipping-container').find(".js-shipping-input").val(),
                    '{{store.shipping_calculator_url | escape('js')}}',
                    jQueryNuvem("#cart-shipping-container").closest(".js-shipping-calculator-container") );
                removeShippingSuboptions();
                toggleAccordion("#cart-shipping-container .js-toggle-shipping");
            }, 100);
        }

        if (jQueryNuvem(".js-branch-method").hasClass('js-selected-shipping-method')) {
            {% if store.branches|length > 1 %}
                toggleAccordion("#cart-shipping-container .js-toggle-branches");
            {% endif %}
        }
    };

    {% if cart.has_shippable_products %}
        calculateCartShippingOnLoad();
    {% endif %}

    {# /* // Change CP */ #}

    jQueryNuvem(document).on("click", ".js-shipping-calculator-change-zipcode", function(e) {
        e.preventDefault();
        jQueryNuvem(".js-shipping-calculator-response").fadeOut(100);
        jQueryNuvem(".js-shipping-calculator-head").addClass("with-form").removeClass("with-zip");
        jQueryNuvem(".js-shipping-calculator-with-zipcode").removeClass("transition-up-active");
        jQueryNuvem(".js-shipping-calculator-form").addClass("transition-up-active");
    });

	{# /* // Shipping provinces */ #}

	{% if provinces_json %}
        jQueryNuvem('select[name="country"]').on("change", function (e) {
		    var provinces = {{ provinces_json | default('{}') | raw }};
		    LS.swapProvinces(provinces[jQueryNuvem(e.currentTarget).val()]);
		}).trigger('change');
	{% endif %}


    {# /* // Change store country: From invalid zipcode message */ #}

    jQueryNuvem(document).on("click", ".js-save-shipping-country", function(e) {

        e.preventDefault();

        {# Change shipping country #}

        lang_select_option = jQueryNuvem(this).closest(".js-modal-shipping-country");
        changeLang(lang_select_option);

        jQueryNuvem(this).text('{{ "Aplicando..." | translate }}').addClass("disabled");
    });

    {#/*============================================================================
      #Forms
    ==============================================================================*/ #}

    {# IOS form CSS to avoid autozoom on focus #}

    var isIOS = /iPad|iPhone|iPod/.test(navigator.userAgent) && !window.MSStream;
    if (isIOS) {
        var ios_input_fields = jQueryNuvem("input[type='text'], input[type='number'], input[type='password'], input[type='tel'], textarea, input[type='search'], input[type='hidden'], input[type='email']");
        ios_input_fields.addClass("form-control-ios");
        jQueryNuvem(".js-quantity").addClass("form-group-quantity-ios");
        jQueryNuvem(".js-cart-quantity-container").addClass("cart-quantity-container-ios");
        jQueryNuvem(".js-search-form").toggleClass("search-form-ios");
        jQueryNuvem(".js-price-filter-btn").addClass("price-btn-ios");
        jQueryNuvem(".js-price-filter-empty").addClass("input-clear-content-ios");
    }

    jQueryNuvem(".js-winnie-pooh-form").on("submit", function (e) {
        jQueryNuvem(e.currentTarget).attr('action', '');
    });

    jQueryNuvem(".js-form").on("submit", function (e) {
        jQueryNuvem(e.currentTarget).find('.js-form-spinner').show();
    });

    {% if template == 'account.login' %}
        {% if result.invalid %}
            jQueryNuvem(".js-account-input").addClass("alert-danger");
            jQueryNuvem(".js-account-input.alert-danger").on("focus", function() {
                jQueryNuvem(".js-account-input").removeClass("alert-danger");
            });
        {% endif %}
    {% endif %}

    {# Show the success or error message when resending the validation link #}

    {% if template == 'account.register' or template == 'account.login' %}
        jQueryNuvem(".js-resend-validation-link").on("click", function(e){
            window.accountVerificationService.resendVerificationEmail('{{ customer_email }}');
        });
    {% endif %}

    jQueryNuvem('.js-password-view').on("click", function (e) {
        jQueryNuvem(e.currentTarget).toggleClass('password-view');

        if(jQueryNuvem(e.currentTarget).hasClass('password-view')){
            jQueryNuvem(e.currentTarget).parent().find(".js-password-input").attr('type', '');
            jQueryNuvem(e.currentTarget).find(".js-eye-open, .js-eye-closed").toggle();
        } else {
            jQueryNuvem(e.currentTarget).parent().find(".js-password-input").attr('type', 'password');
            jQueryNuvem(e.currentTarget).find(".js-eye-open, .js-eye-closed").toggle();
        }
    });


    {#/*============================================================================
      #Footer
    ==============================================================================*/ #}

    {% if store.afip %}

        {# Add alt attribute to external AFIP logo to improve SEO #}

        jQueryNuvem('img[src*="www.afip.gob.ar"]').attr('alt', '{{ "Logo de AFIP" | translate }}');

    {% endif %}


    {#/*============================================================================
      #Empty placeholders
    ==============================================================================*/ #}

    {% if template == 'home' %}

        {# /* // Home slider */ #}

        var width = window.innerWidth;
        if (width > 767) {
            var slider_empty_autoplay = {delay: 6000,};
        } else {
            var slider_empty_autoplay = false;
        }

        window.homeEmptySlider = {
            getAutoRotation: function() {
                return slider_empty_autoplay;
            },
        };
        createSwiper('.js-home-empty-slider', {
            {% if not params.preview %}
            lazy: true,
            {% endif %}
            loop: true,
            autoplay: slider_empty_autoplay,
            pagination: {
                el: '.js-swiper-empty-home-pagination',
                clickable: true,
            },
            navigation: {
                nextEl: '.js-swiper-empty-home-next',
                prevEl: '.js-swiper-empty-home-prev',
            },
            on: {
                init: function () {
                    jQueryNuvem(".js-home-empty-slider").css("visibility", "visible").css("height", "100%");
                },
            },
        });

    {% endif %}

    {% if template == '404' or template == 'home' %}

        {# /* // Product Related */ #}

        {# Swiper used for demo component #}

        createSwiper('.js-swiper-related-demo', {
            lazy: true,
            loop: true,
            watchOverflow: true,
            slidesPerView: slidesPerViewMobileVal,
            watchSlideProgress: true,
            watchSlidesVisibility: true,
            spaceBetween: itemSwiperSpaceBetween,
            slideVisibleClass: 'js-swiper-slide-visible',
            navigation: {
                nextEl: '.js-swiper-related-next-demo',
                prevEl: '.js-swiper-related-prev-demo',
            },
            pagination: {
                el: '.js-swiper-related-pagination-demo',
                type: 'fraction',
            },
            breakpoints: {
                640: {
                    slidesPerView: slidesPerViewDesktopVal,
                }
            }
        });

        {# /* // Product slider */ #}

        {# Swiper used for demo component #}

        createSwiper('.js-swiper-product-demo', {
            lazy: true,
            slidesPerView: 'auto',
            watchOverflow: true,
            navigation: {
                nextEl: '.js-swiper-product-next-demo',
                prevEl: '.js-swiper-product-prev-demo',
            },
            pagination: {
                el: '.js-swiper-product-pagination-demo',
            },
            breakpoints: {
                768: {
                    slidesPerView: 'auto',
                }
            },
        });

        {# Swiper used for demo component #}

        createSwiper('.js-swiper-product-thumbs-demo', {
            lazy: true,
            watchOverflow: true,
            threshold: 5,
            direction: 'vertical',
            navigation: {
                nextEl: '.js-swiper-product-thumbs-next-demo',
                prevEl: '.js-swiper-product-thumbs-prev-demo',
            },
            slidesPerView: 'auto',
            on: {
                afterInit: function () {
                    hideSwiperControls(".js-swiper-product-thumbs-prev-demo", ".js-swiper-product-thumbs-next-demo");
                },
            },
        });

        {# /* 404 handling to show the example product */ #}

        if ( window.location.pathname === "/product/example/" || window.location.pathname === "/br/product/example/" ) {
            document.title = "{{ "Producto de ejemplo" | translate | escape('js') }}";
            jQueryNuvem("#page-error").hide();
            jQueryNuvem("#product-example").show();
        } else {
            jQueryNuvem("#product-example").hide();
        }

    {% endif %}

    /* ==========================================================================
       HMC HUB Phase 2: Unified Navigation & Mobile Experience
       ========================================================================== */

    // 1. Mobile Slide-Down Search Toggle
    function toggleMobileSearch(forceState) {
        var bar = document.getElementById("mobileSearchBar");
        var btn = document.querySelector("#btnMobileSearchToggle, .js-toggle-mobile-search");
        var input = document.getElementById("mobileHeaderSearchInput");
        if (!bar) return;
        var willOpen = typeof forceState === "boolean" ? forceState : !bar.classList.contains("active");

        if (willOpen) {
            bar.classList.add("active");
            if (btn) {
                btn.classList.add("active");
                btn.innerHTML = '<i class="fa-solid fa-xmark" style="pointer-events: none;"></i>';
            }
            setTimeout(function() {
                if (input) input.focus();
            }, 120);
        } else {
            bar.classList.remove("active");
            if (btn) {
                btn.classList.remove("active");
                btn.innerHTML = '<i class="fa-solid fa-magnifying-glass" style="pointer-events: none;"></i>';
            }
            var dropdown = document.getElementById("mobileSearchDropdown");
            if (dropdown) {
                dropdown.classList.remove("active");
                dropdown.style.display = "none";
            }
        }
    }

    document.addEventListener("click", function(e) {
        var toggleBtn = e.target.closest("#btnMobileSearchToggle, .js-toggle-mobile-search");
        if (toggleBtn) {
            e.preventDefault();
            e.stopPropagation();
            toggleMobileSearch();
            return;
        }

        var closeBtn = e.target.closest("#mobileSearchCloseBtn, .js-close-mobile-search");
        if (closeBtn) {
            e.preventDefault();
            toggleMobileSearch(false);
            return;
        }

        var clearBtn = e.target.closest("#mobileSearchClearBtn, .js-empty-search");
        if (clearBtn) {
            e.preventDefault();
            var input = document.getElementById("mobileHeaderSearchInput");
            if (input) {
                input.value = "";
                input.focus();
            }
            clearBtn.style.display = "none";
            var dropdown = document.getElementById("mobileSearchDropdown");
            if (dropdown) {
                dropdown.classList.remove("active");
                dropdown.style.display = "none";
            }
            return;
        }

        var bar = document.getElementById("mobileSearchBar");
        if (bar && bar.classList.contains("active")) {
            if (!e.target.closest("#mobileSearchBar, #btnMobileSearchToggle, .js-toggle-mobile-search")) {
                toggleMobileSearch(false);
            }
        }
    });

    document.addEventListener("input", function(e) {
        if (e.target && e.target.id === "mobileHeaderSearchInput") {
            var clearBtn = document.getElementById("mobileSearchClearBtn");
            if (clearBtn) {
                clearBtn.style.display = e.target.value.length > 0 ? "block" : "none";
            }
        }
    });

    document.addEventListener("keydown", function(e) {
        if (e.key === "Escape") {
            var bar = document.getElementById("mobileSearchBar");
            if (bar && bar.classList.contains("active")) {
                toggleMobileSearch(false);
            }
        }
    });

    // 1.1 Enhanced Search Suggestions: Keyboard Navigation & Dropdown Polish
    (function setupEnhancedSearchSuggestions() {
        function setupEngine(inputSelector, dropdownSelector) {
            var input = document.querySelector(inputSelector);
            var dropdown = document.querySelector(dropdownSelector);
            if (!input || !dropdown) return;

            var selectedIndex = -1;

            function getItems() {
                return Array.from(dropdown.querySelectorAll(".search-suggestions-item, .search-result-item"));
            }

            function isDropdownVisible() {
                return dropdown.classList.contains("active") ||
                    (dropdown.style.display !== "none" && (dropdown.offsetWidth > 0 || dropdown.offsetHeight > 0));
            }

            function updateSelection(items, newIndex) {
                items.forEach(function(el, idx) {
                    if (idx === newIndex) {
                        el.classList.add("is-selected");
                        if (typeof el.scrollIntoView === "function") {
                            el.scrollIntoView({ block: "nearest", behavior: "smooth" });
                        }
                    } else {
                        el.classList.remove("is-selected");
                    }
                });
                selectedIndex = newIndex;
            }

            input.addEventListener("keydown", function(e) {
                var items = getItems();
                if (!items.length || !isDropdownVisible()) return;

                if (e.key === "ArrowDown") {
                    e.preventDefault();
                    var nextIndex = selectedIndex + 1;
                    if (nextIndex >= items.length) nextIndex = 0;
                    updateSelection(items, nextIndex);
                } else if (e.key === "ArrowUp") {
                    e.preventDefault();
                    var prevIndex = selectedIndex - 1;
                    if (prevIndex < 0) {
                        items.forEach(function(el) { el.classList.remove("is-selected"); });
                        selectedIndex = -1;
                    } else {
                        updateSelection(items, prevIndex);
                    }
                } else if (e.key === "Enter") {
                    if (selectedIndex >= 0 && items[selectedIndex]) {
                        e.preventDefault();
                        var link = items[selectedIndex].querySelector("a.search-suggestions-link, a");
                        if (link && link.href) {
                            window.location.href = link.href;
                        } else {
                            items[selectedIndex].click();
                        }
                    }
                } else if (e.key === "Escape") {
                    dropdown.classList.remove("active");
                    dropdown.style.display = "none";
                    selectedIndex = -1;
                    input.blur();
                }
            });

            input.addEventListener("input", function() {
                selectedIndex = -1;
            });

            dropdown.addEventListener("mouseover", function(e) {
                var item = e.target.closest(".search-suggestions-item, .search-result-item");
                if (item) {
                    var items = getItems();
                    var idx = items.indexOf(item);
                    if (idx !== -1 && idx !== selectedIndex) {
                        updateSelection(items, idx);
                    }
                }
            });

            function decorateSuggestions() {
                var items = getItems();
                if (!items.length) return;

                // 1. Ensure header is present at the top
                if (!dropdown.querySelector(".search-dropdown-header")) {
                    var header = document.createElement("div");
                    header.className = "search-dropdown-header";
                    header.innerHTML = '<i class="fa-solid fa-magnifying-glass"></i> Sugerencias destacadas';
                    dropdown.insertBefore(header, dropdown.firstChild);
                }

                // 2. Append arrow icon to each item if missing
                var links = dropdown.querySelectorAll(".search-suggestions-link, .search-result-item");
                links.forEach(function(link) {
                    if (!link.querySelector(".search-suggestions-action-icon, .search-result-arrow")) {
                        var arrow = document.createElement("i");
                        arrow.className = "fa-solid fa-chevron-right search-suggestions-action-icon";
                        arrow.setAttribute("aria-hidden", "true");
                        link.appendChild(arrow);
                    }
                });
            }

            if (window.MutationObserver) {
                var observer = new MutationObserver(function() {
                    decorateSuggestions();
                });
                observer.observe(dropdown, { childList: true });
            }
        }

        try {
            setupEngine("#mainSearchInput", "#searchDropdown");
            setupEngine("#mobileHeaderSearchInput", "#mobileSearchDropdown");

            document.addEventListener("click", function(e) {
                if (!e.target.closest(".header-search, .mobile-search-bar")) {
                    var d1 = document.getElementById("searchDropdown");
                    var d2 = document.getElementById("mobileSearchDropdown");
                    if (d1) { d1.classList.remove("active"); d1.style.display = "none"; }
                    if (d2) { d2.classList.remove("active"); d2.style.display = "none"; }
                }
            });
        } catch(err) {
            console.warn("Search suggestions init warning:", err);
        }
    })();

    // 2. Mobile Off-Canvas Drawer Menu & Accordions
    var $mobileDrawer = jQueryNuvem("#mobileDrawerMenu");
    var $mobileDrawerOverlay = jQueryNuvem("#mobileDrawerOverlay");

    function openMobileDrawer() {
        $mobileDrawer.addClass("active");
        $mobileDrawerOverlay.addClass("active");
        document.body.style.overflow = "hidden";
    }

    function closeMobileDrawer() {
        $mobileDrawer.removeClass("active");
        $mobileDrawerOverlay.removeClass("active");
        document.body.style.overflow = "";
    }

    jQueryNuvem(document).on("click", ".js-open-mobile-menu, #mobileMenuToggle", function(e) {
        e.preventDefault();
        openMobileDrawer();
    });

    jQueryNuvem(document).on("click", ".js-close-mobile-menu, #mobileDrawerClose, #mobileDrawerOverlay", function(e) {
        e.preventDefault();
        closeMobileDrawer();
    });

    // Drawer Accordions (Categorías y Marcas)
    jQueryNuvem(document).on("click", ".js-drawer-accordion", function(e) {
        e.preventDefault();
        var $header = jQueryNuvem(this);
        var $content = $header.next(".mobile-drawer-accordion-content");
        var $icon = $header.find("i.fa-chevron-down");
        
        $content.toggleClass("active");
        if ($content.hasClass("active")) {
            $icon.css("transform", "rotate(180deg)");
        } else {
            $icon.css("transform", "rotate(0deg)");
        }
    });

    // 3. Sync Active Navigation State (Desktop, Drawer & Bottom Bar)
    function syncNavigationActiveState() {
        var currentPath = window.location.pathname.toLowerCase();
        var searchParams = new URLSearchParams(window.location.search);
        var isOffers = searchParams.get("offers") === "true";
        var hasCategory = searchParams.has("category") || searchParams.has("cat");
        var hasBrand = searchParams.has("brand") || searchParams.get("brand_filter") === "true";

        // Desktop nav links
        jQueryNuvem(".nav-link").each(function() {
            var $link = jQueryNuvem(this);
            var href = ($link.attr("href") || "").toLowerCase().trim();
            var isActive = false;
            var isHomePath = currentPath === "/" || currentPath.endsWith("/home") || currentPath === "";
            var isHomeHref = href === "/" || href === window.location.origin.toLowerCase() || href === (window.location.origin.toLowerCase() + "/") || href.endsWith("/home");

            if (isOffers && href.indexOf("offers=true") !== -1) {
                isActive = true;
            } else if (!isOffers && hasCategory && (href.indexOf("categoria") !== -1 || href.indexOf("category") !== -1)) {
                isActive = true;
            } else if (!isOffers && (hasBrand || currentPath.indexOf("marcas") !== -1 || currentPath.indexOf("brands") !== -1) && (href.indexOf("marca") !== -1 || href.indexOf("brand") !== -1)) {
                isActive = true;
            } else if (!isOffers && !hasCategory && !hasBrand) {
                if (isHomePath && isHomeHref) {
                    isActive = true;
                } else if (currentPath.indexOf("nosotros") !== -1 && href.indexOf("nosotros") !== -1) {
                    isActive = true;
                } else if (currentPath.indexOf("contacto") !== -1 && href.indexOf("contacto") !== -1) {
                    isActive = true;
                }
            }

            if (isActive) {
                $link.addClass("active").closest(".nav-item").addClass("active");
            } else if (!isHomePath && isHomeHref) {
                $link.removeClass("active").closest(".nav-item").removeClass("active");
            }
        });

        // Mobile drawer nav links
        jQueryNuvem(".mobile-nav-link-item").each(function() {
            var $drawerLink = jQueryNuvem(this);
            var drawerHref = ($drawerLink.attr("href") || "").toLowerCase().trim();
            if (isOffers && drawerHref.indexOf("offers=true") !== -1) {
                $drawerLink.addClass("active");
            } else if (isOffers && drawerHref === "/") {
                $drawerLink.removeClass("active");
            }
        });

        // Bottom nav buttons
        jQueryNuvem(".mobile-nav-btn").each(function() {
            var $btn = jQueryNuvem(this);
            var page = $btn.data("page");
            if (page === "index" && (currentPath === "/" || currentPath.endsWith("home"))) {
                $btn.addClass("active");
            } else if (page === "categories" && (hasCategory || currentPath.indexOf("categoria") !== -1)) {
                $btn.addClass("active");
            } else if (page === "brands" && (hasBrand || currentPath.indexOf("marca") !== -1)) {
                $btn.addClass("active");
            } else if (page === "cart" && currentPath.indexOf("cart") !== -1) {
                $btn.addClass("active");
            }
        });

        // Fail-safe: ensure all home links always point to "/"
        jQueryNuvem("a[data-link-home='true'], .nav-link-home, .logo-link, .mobile-nav-btn[data-page='index'], a:has(.mobile-drawer-logo)").each(function() {
            var $el = jQueryNuvem(this);
            var h = $el.attr("href");
            if (!h || h === "" || h === "#") {
                $el.attr("href", "/");
            }
        });
    }

    // Direct navigation handler: clicking any home link when not on home navigates directly to "/"
    jQueryNuvem(document).on("click", "a[data-link-home='true'], .nav-link-home, .logo-link, .mobile-nav-btn[data-page='index'], a:has(.mobile-drawer-logo)", function(e) {
        var currentPath = window.location.pathname.toLowerCase();
        if (currentPath !== "/" && !currentPath.endsWith("/home") && currentPath !== "") {
            e.preventDefault();
            window.location.href = "/";
        }
    });

    syncNavigationActiveState();

    /* ==========================================================================
       HMC HUB Phase 3: Catalog View Modes & Promotional Banner Reactivity
       ========================================================================== */

    // 1. Grid vs. List View Toggle
    try {
        var savedViewMode = localStorage.getItem("hmc_catalog_view") || "grid";
        if (savedViewMode === "list") {
            jQueryNuvem(".js-product-table").addClass("list-view");
            jQueryNuvem('.js-view-mode[data-view="list"]').addClass("active");
            jQueryNuvem('.js-view-mode[data-view="grid"]').removeClass("active");
        }

        jQueryNuvem(document).on("click", ".js-view-mode", function(e) {
            e.preventDefault();
            var $btn = jQueryNuvem(this);
            var view = $btn.data("view");
            
            jQueryNuvem(".js-view-mode").removeClass("active");
            $btn.addClass("active");
            
            if (view === "list") {
                jQueryNuvem(".js-product-table").addClass("list-view");
                localStorage.setItem("hmc_catalog_view", "list");
            } else {
                jQueryNuvem(".js-product-table").removeClass("list-view");
                localStorage.setItem("hmc_catalog_view", "grid");
            }
        });
    } catch(e) {}

    // 2. Promotional Offers Mode (?offers=true): Show ONLY Discounted Products across Catalog
    (function initOffersDiscountFilter() {
        var urlParams;
        try {
            urlParams = new URLSearchParams(window.location.search);
        } catch (e) {
            return;
        }
        if (urlParams.get("offers") !== "true") {
            return;
        }

        document.documentElement.classList.add("hmc-offers-mode");

        var promoBanner = document.getElementById("catalogOffersPromoBanner");
        if (promoBanner) {
            promoBanner.style.display = "block";
        }

        // Update breadcrumb active text from "Productos" to "Ofertas"
        var activeCrumb = document.querySelector(".breadcrumb-item.active");
        if (activeCrumb) {
            var crumbText = (activeCrumb.textContent || "").trim().toLowerCase();
            if (crumbText === "productos" || crumbText === "todos los productos") {
                activeCrumb.textContent = "Ofertas";
            }
        }

        var productTable = document.querySelector(".js-product-table");
        if (!productTable) {
            return;
        }

        var paginationWrapper = document.querySelector(".js-catalog-pagination-wrapper");
        if (paginationWrapper) {
            paginationWrapper.style.display = "none";
        }

        var countOffersEl = document.querySelector(".js-catalog-count-offers");
        var scanStatusEl = document.getElementById("offersScanStatus");
        var scanLabelEl = scanStatusEl ? scanStatusEl.querySelector(".js-offers-scan-label") : null;
        var scanProgressEl = scanStatusEl ? scanStatusEl.querySelector(".js-offers-scan-progress") : null;
        var scanBarFillEl = scanStatusEl ? scanStatusEl.querySelector(".js-offers-scan-bar-fill") : null;
        var emptyStateEl = document.getElementById("offersEmptyState");
        var toolbarActionsEl = document.querySelector(".catalog-toolbar-actions");

        function isProductCardDiscounted(cardEl) {
            if (!cardEl) return false;
            var attr = cardEl.getAttribute("data-has-discount");
            if (attr === "true") return true;

            // Secondary check: inspect variant prices in data-variants JSON
            var quickshopEl = cardEl.querySelector("[data-variants]");
            if (quickshopEl) {
                try {
                    var variants = JSON.parse(quickshopEl.getAttribute("data-variants") || "[]");
                    for (var i = 0; i < variants.length; i++) {
                        var v = variants[i];
                        var priceNum = parseFloat(v.price_number);
                        var compareNum = parseFloat(v.compare_at_price_number);
                        if (!v.contact && priceNum > 0 && (compareNum > priceNum || (v.compare_at_price_short && isNaN(compareNum)))) {
                            return true;
                        }
                    }
                } catch (e) {}
            }

            if (attr === "false") return false;

            // Fallback DOM inspection if data-has-discount is absent
            var compareEl = cardEl.querySelector(".js-compare-price-display");
            if (compareEl && compareEl.style.display !== "none" && (compareEl.textContent || "").trim().length > 0) {
                return true;
            }
            if (cardEl.querySelector(".js-offer-label")) {
                return true;
            }
            return false;
        }

        function activateCard(cardEl) {
            cardEl.setAttribute("data-has-discount", "true");
            cardEl.style.display = "";
            cardEl.classList.add("is-inViewport");
            if (window.lazySizes && window.lazySizes.loader && typeof window.lazySizes.loader.checkElems === "function") {
                window.lazySizes.loader.checkElems();
            }
        }

        function updateCountUI(count, isScanning) {
            if (!countOffersEl) return;
            if (isScanning) {
                if (count > 0) {
                    countOffersEl.innerHTML = '<i class="fa-solid fa-spinner fa-spin mr-2 text-primary"></i> Buscando ofertas... (<strong>' + count + '</strong> ' + (count === 1 ? 'encontrada' : 'encontradas') + ')';
                } else {
                    countOffersEl.innerHTML = '<i class="fa-solid fa-spinner fa-spin mr-2 text-primary"></i> Buscando productos con descuento...';
                }
            } else {
                if (count === 0) {
                    countOffersEl.innerHTML = '<strong>0</strong> productos con descuento';
                } else if (count === 1) {
                    countOffersEl.innerHTML = 'Mostrando <strong>1</strong> producto con descuento';
                } else {
                    countOffersEl.innerHTML = 'Mostrando <strong>' + count + '</strong> productos con descuento';
                }
            }
        }

        function hasOtherFiltersApplied() {
            var ignored = { offers: true, page: true, sort_by: true, mpage: true, results_only: true };
            var hasOther = false;
            urlParams.forEach(function(val, key) {
                if (!ignored[key] && val) {
                    hasOther = true;
                }
            });
            return hasOther;
        }

        function finalizeOffersUI(count) {
            if (scanStatusEl) {
                scanStatusEl.style.display = "none";
            }
            updateCountUI(count, false);

            if (count === 0) {
                productTable.style.display = "none";
                if (emptyStateEl) {
                    emptyStateEl.style.display = "block";
                }
                if (toolbarActionsEl) {
                    toolbarActionsEl.style.display = "none";
                }
                if (!hasOtherFiltersApplied()) {
                    var sidebar = document.querySelector(".filters-sidebar");
                    if (sidebar) sidebar.style.display = "none";
                    var mobileControls = document.querySelector(".js-category-controls");
                    if (mobileControls) mobileControls.style.display = "none";
                }
            } else {
                productTable.style.display = "";
                if (emptyStateEl) {
                    emptyStateEl.style.display = "none";
                }
                if (toolbarActionsEl) {
                    toolbarActionsEl.style.display = "";
                }
                if (typeof LS !== "undefined" && typeof LS.productItemSlider === "function") {
                    try {
                        LS.productItemSlider();
                    } catch (e) {}
                }
                if (window.lazySizes && window.lazySizes.loader && typeof window.lazySizes.loader.checkElems === "function") {
                    window.lazySizes.loader.checkElems();
                }
            }
        }

        var seenIds = {};
        var foundCount = 0;

        // 1. Filter products already rendered on current page
        var initialCards = Array.prototype.slice.call(productTable.querySelectorAll(".js-item-product"));
        initialCards.forEach(function(card) {
            var prodId = card.getAttribute("data-product-id") || "";
            if (isProductCardDiscounted(card)) {
                if (prodId && seenIds[prodId]) {
                    card.parentNode && card.parentNode.removeChild(card);
                    return;
                }
                if (prodId) seenIds[prodId] = true;
                activateCard(card);
                foundCount++;
            } else {
                card.parentNode && card.parentNode.removeChild(card);
            }
        });

        var totalPages = parseInt(productTable.getAttribute("data-total-pages"), 10) || 1;
        var currentPage = parseInt(productTable.getAttribute("data-current-page"), 10) || 1;
        var nextPageUrl = (productTable.getAttribute("data-next-page-url") || "").trim();
        var isLastPage = productTable.getAttribute("data-is-last-page") === "true";

        if ((totalPages <= 1 && isLastPage) || (!nextPageUrl && totalPages <= 1)) {
            finalizeOffersUI(foundCount);
            return;
        }

        // Check sessionStorage cache ONLY for browser Back/Forward navigation to avoid stale results after reload
        var cacheKey = "hmc_offers_cache_v1:" + window.location.pathname + window.location.search;
        var isBackForward = false;
        try {
            var navEntries = window.performance && window.performance.getEntriesByType ? window.performance.getEntriesByType("navigation") : [];
            if (navEntries && navEntries.length > 0 && navEntries[0].type === "back_forward") {
                isBackForward = true;
            }
        } catch (e) {}

        if (isBackForward) {
            try {
                var cachedRaw = sessionStorage.getItem(cacheKey);
                if (cachedRaw) {
                    var cachedObj = JSON.parse(cachedRaw);
                    if (cachedObj && cachedObj.ts && (Date.now() - cachedObj.ts) < 300000 && Array.isArray(cachedObj.cards) && cachedObj.cards.length > 0) {
                        var parser = new DOMParser();
                        cachedObj.cards.forEach(function(cardHtml) {
                            var parsedDoc = parser.parseFromString(cardHtml, "text/html");
                            var cardEl = parsedDoc.querySelector(".js-item-product");
                            if (!cardEl) return;
                            var pid = cardEl.getAttribute("data-product-id") || "";
                            if (pid && seenIds[pid]) return;
                            if (pid) seenIds[pid] = true;
                            var imported = document.importNode(cardEl, true);
                            productTable.appendChild(imported);
                            activateCard(imported);
                            foundCount++;
                        });
                        finalizeOffersUI(foundCount);
                        return;
                    }
                }
            } catch (e) {}
        }

        // 2. Build list of remaining pages to scan across the catalog
        var maxPages = totalPages > 1 ? Math.min(totalPages, 350) : 100;
        var pagesToScan = [];
        for (var p = 1; p <= maxPages; p++) {
            if (p !== currentPage) {
                pagesToScan.push(p);
            }
        }

        if (pagesToScan.length === 0) {
            finalizeOffersUI(foundCount);
            return;
        }

        updateCountUI(foundCount, true);
        if (scanStatusEl) {
            scanStatusEl.style.display = "block";
        }

        function buildPageUrl(pageNum, useResultsOnly) {
            var rawUrl = "";
            if (nextPageUrl) {
                if (/\/page\/\d+/.test(nextPageUrl)) {
                    rawUrl = nextPageUrl.replace(/\/page\/\d+/, "/page/" + pageNum);
                } else if (/([?&])(page|mpage|pagina)=\d+/.test(nextPageUrl)) {
                    rawUrl = nextPageUrl.replace(/([?&])(page|mpage|pagina)=\d+/, "$1$2=" + pageNum);
                } else {
                    rawUrl = window.location.pathname + window.location.search;
                }
            } else {
                rawUrl = window.location.pathname + window.location.search;
            }

            var urlObj = new URL(rawUrl, window.location.origin);
            urlObj.searchParams.delete("offers");
            if (
                !/\/page\/\d+/.test(urlObj.pathname) &&
                !urlObj.searchParams.has("page") &&
                !urlObj.searchParams.has("mpage") &&
                !urlObj.searchParams.has("pagina")
            ) {
                urlObj.searchParams.set("page", String(pageNum));
            }
            if (useResultsOnly) {
                urlObj.searchParams.set("results_only", "true");
            } else {
                urlObj.searchParams.delete("results_only");
            }
            return urlObj.pathname + urlObj.search;
        }

        function extractHtmlFromResponse(text) {
            var trimmed = (text || "").trim();
            if (trimmed.charAt(0) === "{") {
                try {
                    var parsed = JSON.parse(trimmed);
                    if (typeof parsed.html === "string") return parsed.html;
                    if (typeof parsed.results === "string") return parsed.results;
                    if (typeof parsed.products === "string") return parsed.products;
                } catch (e) {}
            }
            return trimmed;
        }

        var domParser = new DOMParser();

        function fetchCatalogPage(pageNum, useResultsOnly) {
            var targetUrl = buildPageUrl(pageNum, useResultsOnly);
            return fetch(targetUrl, {
                method: "GET",
                credentials: "same-origin",
                headers: useResultsOnly ? { "X-Requested-With": "XMLHttpRequest" } : {}
            })
            .then(function(res) {
                if (!res.ok) {
                    return { pageNum: pageNum, cards: [], hasLastPage: res.status === 404, failed: true };
                }
                return res.text().then(function(bodyText) {
                    var html = extractHtmlFromResponse(bodyText);
                    var doc = domParser.parseFromString(html, "text/html");
                    var cards = Array.prototype.slice.call(doc.querySelectorAll(".js-item-product"));
                    var hasLast = Boolean(doc.querySelector(".last-page"));
                    return { pageNum: pageNum, cards: cards, hasLastPage: hasLast, failed: false };
                });
            })
            .catch(function() {
                return { pageNum: pageNum, cards: [], hasLastPage: false, failed: true };
            });
        }

        function appendDiscountedFromResult(result) {
            if (!result || !result.cards || result.cards.length === 0) return;
            result.cards.forEach(function(card) {
                if (!isProductCardDiscounted(card)) return;
                var prodId = card.getAttribute("data-product-id") || "";
                if (prodId && seenIds[prodId]) return;
                if (prodId) seenIds[prodId] = true;

                var imported = document.importNode(card, true);
                productTable.appendChild(imported);
                activateCard(imported);
                foundCount++;
            });
        }

        var totalToScan = pagesToScan.length;
        var scannedCount = 0;

        function updateScanProgress() {
            var pct = Math.min(100, Math.max(8, Math.round((scannedCount / totalToScan) * 100)));
            if (scanBarFillEl) {
                scanBarFillEl.style.width = pct + "%";
            }
            if (scanProgressEl) {
                scanProgressEl.textContent = pct + "%";
            }
            if (scanLabelEl && foundCount > 0) {
                scanLabelEl.textContent = "Buscando más ofertas en el catálogo (" + foundCount + " " + (foundCount === 1 ? "encontrada" : "encontradas") + ")...";
            }
            updateCountUI(foundCount, true);
        }

        var useResultsOnly = true;
        var firstPageToProbe = pagesToScan.shift();

        function finishScan() {
            if (foundCount > 0) {
                try {
                    var allDiscountCards = Array.prototype.slice.call(productTable.querySelectorAll(".js-item-product"));
                    var serialized = allDiscountCards.map(function(el) { return el.outerHTML; });
                    sessionStorage.setItem(cacheKey, JSON.stringify({ ts: Date.now(), cards: serialized }));
                } catch (e) {}
            }
            finalizeOffersUI(foundCount);
        }

        function scanRemainingBatches(startIndex) {
            if (startIndex >= pagesToScan.length) {
                finishScan();
                return;
            }

            var BATCH_SIZE = 6;
            var batch = pagesToScan.slice(startIndex, startIndex + BATCH_SIZE);

            Promise.all(batch.map(function(pg) {
                return fetchCatalogPage(pg, useResultsOnly);
            })).then(function(results) {
                var reachedEnd = false;
                for (var i = 0; i < results.length; i++) {
                    var res = results[i];
                    scannedCount++;
                    appendDiscountedFromResult(res);
                    if (res.hasLastPage || (!res.failed && res.cards.length === 0)) {
                        reachedEnd = true;
                    }
                }
                updateScanProgress();

                if (reachedEnd) {
                    finishScan();
                } else {
                    scanRemainingBatches(startIndex + BATCH_SIZE);
                }
            }).catch(function() {
                finishScan();
            });
        }

        // Probe first page with results_only=true; fallback automatically to full HTML if needed
        fetchCatalogPage(firstPageToProbe, true).then(function(probeRes) {
            if (probeRes.cards.length === 0 && !probeRes.hasLastPage) {
                useResultsOnly = false;
                return fetchCatalogPage(firstPageToProbe, false);
            }
            return probeRes;
        }).then(function(firstRes) {
            scannedCount++;
            appendDiscountedFromResult(firstRes);
            updateScanProgress();

            if (firstRes.hasLastPage || (!firstRes.failed && firstRes.cards.length === 0)) {
                finishScan();
            } else {
                scanRemainingBatches(0);
            }
        }).catch(function() {
            finishScan();
        });
    })();

    /* ==========================================================================
       HMC HUB Phase 4: Product Detail Tabs & Mobile Sticky Buy Bar
       ========================================================================== */

    // 1. Technical Product Tabs Switcher
    jQueryNuvem(document).on("click", ".js-product-tab-btn", function(e) {
        e.preventDefault();
        var $btn = jQueryNuvem(this);
        var targetId = $btn.data("tab");
        
        jQueryNuvem(".js-product-tab-btn").removeClass("active");
        jQueryNuvem(".js-product-tab-panel").removeClass("active");
        
        $btn.addClass("active");
        jQueryNuvem("#" + targetId).addClass("active");
    });

    // 2. Mobile Sticky Bottom Buy Bar
    var $stickyBar = jQueryNuvem("#mobileStickyBuyBar");
    if ($stickyBar.length) {
        var checkStickyBuyBar = function() {
            if (window.scrollY > 380 && window.innerWidth <= 768) {
                $stickyBar.addClass("active");
                jQueryNuvem("body").addClass("sticky-buy-active");
            } else {
                $stickyBar.removeClass("active");
                jQueryNuvem("body").removeClass("sticky-buy-active");
            }
        };

        window.addEventListener("scroll", checkStickyBuyBar, { passive: true });
        window.addEventListener("resize", checkStickyBuyBar, { passive: true });
        checkStickyBuyBar();
    }

    /* ==========================================================================
       HMC HUB Phase 5.2: Brands Directory Page (/marcas) Interactive Filtering
       ========================================================================== */
    var brandsGrid = document.getElementById("brandsAlphabetGrid");
    if (brandsGrid) {
        var searchInput = document.getElementById("brandsPageSearchInput");
        var clearBtn = document.getElementById("brandsPageClearSearch");
        var alphaBtns = document.querySelectorAll(".js-brands-page-alpha-bar .alpha-btn");
        var countPills = document.querySelectorAll(".js-brands-page-count");
        var emptyState = document.getElementById("brandsEmptyState");
        var emptyQuerySpan = emptyState ? emptyState.querySelector(".js-empty-query") : null;
        var resetBtn = document.getElementById("btnResetBrandsFilter");
        var groupCards = Array.prototype.slice.call(document.querySelectorAll(".js-brand-group-card"));

        var currentLetter = "ALL";
        var currentSearch = "";

        function filterBrands(searchText, letter) {
            var query = (searchText || "").trim().toLowerCase();
            var targetLetter = letter || "ALL";
            var totalVisible = 0;

            groupCards.forEach(function(card) {
                var cardLetter = card.getAttribute("data-letter");
                var matchesLetter = false;

                if (targetLetter === "ALL") {
                    matchesLetter = true;
                } else if (targetLetter === "#" || targetLetter === "0-9") {
                    matchesLetter = (cardLetter === "#" || /^\d/.test(cardLetter));
                } else {
                    matchesLetter = (cardLetter === targetLetter);
                }

                if (!matchesLetter) {
                    card.style.display = "none";
                    return;
                }

                var items = card.querySelectorAll(".js-brand-item");
                var visibleInGroup = 0;

                for (var i = 0; i < items.length; i++) {
                    var item = items[i];
                    var brandName = item.getAttribute("data-brand") || item.textContent.trim().toLowerCase();
                    if (!query || brandName.indexOf(query) !== -1) {
                        item.style.display = "";
                        visibleInGroup++;
                    } else {
                        item.style.display = "none";
                    }
                }

                if (visibleInGroup > 0) {
                    card.style.display = "";
                    var countBadge = card.querySelector(".js-brand-group-count");
                    if (countBadge) {
                        countBadge.textContent = visibleInGroup;
                    }
                    totalVisible += visibleInGroup;
                } else {
                    card.style.display = "none";
                }
            });

            // Update Counter
            countPills.forEach(function(pill) {
                pill.innerHTML = "<strong>" + totalVisible + "</strong> " + (totalVisible === 1 ? "marca disponible" : "marcas disponibles");
            });

            // Empty State
            if (emptyState) {
                if (totalVisible === 0) {
                    emptyState.style.display = "block";
                    if (emptyQuerySpan) {
                        emptyQuerySpan.textContent = query || targetLetter;
                    }
                } else {
                    emptyState.style.display = "none";
                }
            }
        }

        // Search: live filtering on desktop; on mobile it runs on submit ("Buscar" button or keyboard search key)
        var brandsSearchForm = document.getElementById("brandsPageSearchForm");
        var isMobileBrandsDirectory = function() { return window.matchMedia("(max-width: 768px)").matches; }; // matches the .btn-directory-search breakpoint

        function runBrandsSearch(value) {
            currentSearch = value;
            // Reset active letter to ALL when searching
            for (var i = 0; i < alphaBtns.length; i++) {
                alphaBtns[i].classList.remove("active");
            }
            var allBtn = document.querySelector(".js-brands-page-alpha-bar .alpha-btn[data-letter='ALL']");
            if (allBtn) allBtn.classList.add("active");
            currentLetter = "ALL";

            filterBrands(currentSearch, "ALL");
        }

        if (searchInput) {
            searchInput.addEventListener("input", function(e) {
                var value = e.target.value;
                if (clearBtn) {
                    clearBtn.style.display = value.length > 0 ? "flex" : "none";
                }
                // Mobile: wait for submit, except when the field is emptied (restore the full directory)
                if (isMobileBrandsDirectory() && value.trim().length > 0) return;
                runBrandsSearch(value);
            });
        }

        if (brandsSearchForm) {
            brandsSearchForm.addEventListener("submit", function(e) {
                e.preventDefault();
                runBrandsSearch(searchInput ? searchInput.value : "");
                if (searchInput) searchInput.blur(); // closes the mobile keyboard so results are visible

                if (isMobileBrandsDirectory()) {
                    brandsGrid.scrollIntoView({ behavior: "smooth", block: "start" });
                }
            });
        }

        if (clearBtn) {
            clearBtn.addEventListener("click", function() {
                if (searchInput) {
                    searchInput.value = "";
                    searchInput.focus();
                }
                clearBtn.style.display = "none";
                currentSearch = "";
                filterBrands("", currentLetter);
            });
        }

        for (var i = 0; i < alphaBtns.length; i++) {
            (function(btn) {
                btn.addEventListener("click", function() {
                    for (var j = 0; j < alphaBtns.length; j++) {
                        alphaBtns[j].classList.remove("active");
                    }
                    btn.classList.add("active");
                    currentLetter = btn.getAttribute("data-letter");
                    filterBrands(currentSearch, currentLetter);
                });
            })(alphaBtns[i]);
        }

        if (resetBtn) {
            resetBtn.addEventListener("click", function() {
                if (searchInput) searchInput.value = "";
                if (clearBtn) clearBtn.style.display = "none";
                currentSearch = "";
                currentLetter = "ALL";
                for (var j = 0; j < alphaBtns.length; j++) {
                    alphaBtns[j].classList.remove("active");
                }
                var allBtn = document.querySelector(".js-brands-page-alpha-bar .alpha-btn[data-letter='ALL']");
                if (allBtn) allBtn.classList.add("active");
                filterBrands("", "ALL");
            });
        }

        // Deep linking support (/marcas?q=bosch or /marcas?letter=B)
        try {
            var brandsUrlParams = new URLSearchParams(window.location.search);
            var initialSearch = brandsUrlParams.get("q") || brandsUrlParams.get("search");
            var initialLetter = brandsUrlParams.get("letter");
            if (initialSearch) {
                if (searchInput) searchInput.value = initialSearch;
                if (clearBtn) clearBtn.style.display = "flex";
                currentSearch = initialSearch;
                filterBrands(currentSearch, "ALL");
            } else if (initialLetter) {
                currentLetter = initialLetter.toUpperCase();
                for (var k = 0; k < alphaBtns.length; k++) {
                    if (alphaBtns[k].getAttribute("data-letter") === currentLetter) {
                        alphaBtns[k].classList.add("active");
                    } else {
                        alphaBtns[k].classList.remove("active");
                    }
                }
                filterBrands("", currentLetter);
            }
        } catch(e) {}
    }

    /* ==========================================================================
       HMC HUB Phase 5.1: Categories Directory Page (/categorias)
       Master-Detail Architecture (13 Rubros, 79 Subcategorías, 464 Familias)
       ========================================================================== */
    var categoriesSection = document.getElementById("directorioCategorias");
    var categoriesSidebarNav = document.getElementById("categoriesMasterNavList");
    var categoryDetailHero = document.getElementById("categoryDetailHero");

    if (categoriesSection && categoriesSidebarNav && categoryDetailHero) {
        var categoriesSearchInput = document.getElementById("categoriesPageSearchInput");
        var categoriesClearBtn = document.getElementById("categoriesPageClearSearch");
        var categoriesSidebarCountBadge = document.getElementById("categoriesSidebarCount");
        var categoriesCountPills = document.querySelectorAll(".js-categories-page-count");
        var categoriesMobileBackBtn = document.getElementById("btnMobileBackToRubros");

        var expandedSubcategories = new Set();
        var activeCatId = "agua";
        var catSearchQuery = "";

        function highlightMatches(text, query) {
            if (!query || !text) return text || "";
            var escaped = query.replace(/[.*+?^${}()|[\]\\]/g, "\\$&");
            var regex = new RegExp("(" + escaped + ")", "gi");
            return text.replace(regex, '<mark class="search-highlight">$1</mark>');
        }

        function renderMasterSidebar(sortedCats) {
            var query = catSearchQuery.toLowerCase();
            var matchingCategories = sortedCats;

            if (query) {
                matchingCategories = sortedCats.filter(function(cat) {
                    var catNameMatches = cat.name.toLowerCase().indexOf(query) !== -1 ||
                        (cat.displayName && cat.displayName.toLowerCase().indexOf(query) !== -1) ||
                        (cat.description && cat.description.toLowerCase().indexOf(query) !== -1);
                    if (catNameMatches) return true;

                    return (cat.subcategories || []).some(function(sub) {
                        if (sub.name.toLowerCase().indexOf(query) !== -1 || (sub.displayName && sub.displayName.toLowerCase().indexOf(query) !== -1)) return true;
                        return (sub.subsubcategories || []).some(function(sss) {
                            return sss.name.toLowerCase().indexOf(query) !== -1;
                        });
                    });
                });
            }

            if (categoriesSidebarCountBadge) {
                categoriesSidebarCountBadge.textContent = matchingCategories.length;
            }

            var navHtml = "";
            if (matchingCategories.length === 0) {
                navHtml = '<div style="padding: 16px 12px; font-size: 0.82rem; color: #888; text-align: center;">Sin coincidencias en rubros</div>';
            } else {
                matchingCategories.forEach(function(cat) {
                    var isActive = (!query && cat.id === activeCatId) ? " active" : "";
                    navHtml += '<button type="button" class="master-nav-item' + isActive + '" data-cat-id="' + cat.id + '">' +
                        '<span class="master-nav-name">' + highlightMatches(cat.displayName || cat.name, catSearchQuery) + '</span>' +
                        '<i class="fa-solid fa-chevron-right master-nav-arrow"></i>' +
                    '</button>';
                });
            }

            categoriesSidebarNav.innerHTML = navHtml;

            var navItems = categoriesSidebarNav.querySelectorAll(".master-nav-item");
            for (var i = 0; i < navItems.length; i++) {
                (function(item) {
                    item.addEventListener("click", function() {
                        var catId = item.getAttribute("data-cat-id");
                        if (!catId) return;

                        activeCatId = catId;
                        if (catSearchQuery) {
                            catSearchQuery = "";
                            if (categoriesSearchInput) categoriesSearchInput.value = "";
                            if (categoriesClearBtn) categoriesClearBtn.style.display = "none";
                        }

                        renderMasterSidebar(sortedCats);
                        renderDetailPanel(sortedCats);

                        if (categoriesSection) {
                            categoriesSection.classList.remove("mobile-step-categories");
                            categoriesSection.classList.add("mobile-step-detail");
                        }

                        if (window.innerWidth <= 992 && categoryDetailHero) {
                            categoryDetailHero.scrollIntoView({ behavior: "smooth", block: "start" });
                        }
                    });
                })(navItems[i]);
            }
        }

        function renderDetailPanel(sortedCats) {
            var query = catSearchQuery.toLowerCase();

            if (query) {
                renderSearchResults(query, sortedCats);
                return;
            }

            var currentCat = null;
            for (var i = 0; i < sortedCats.length; i++) {
                if (sortedCats[i].id === activeCatId) {
                    currentCat = sortedCats[i];
                    break;
                }
            }
            if (!currentCat) currentCat = sortedCats[0];
            if (!currentCat) return;

            var subcats = (currentCat.subcategories || []).slice().sort(function(a, b) {
                return (a.displayName || a.name).localeCompare(b.displayName || b.name, "es");
            });

            var subgridHtml = "";
            subcats.forEach(function(sub) {
                var subKey = currentCat.id + "__" + (sub.slug || sub.name);
                var isExpanded = expandedSubcategories.has(subKey);

                var subsubsList = (sub.subsubcategories || []).slice().sort(function(a, b) {
                    return a.name.localeCompare(b.name, "es");
                });

                var totalItems = subsubsList.length;
                var visibleItems = (totalItems <= 5 || isExpanded) ? subsubsList : subsubsList.slice(0, 5);

                var itemsHtml = "";
                if (visibleItems.length > 0) {
                    itemsHtml = '<div class="detail-subsub-list">' +
                        visibleItems.map(function(item) {
                            return '<a href="/search/?q=' + encodeURIComponent(item.name) + '" class="detail-subsub-item" title="Ver ' + item.count + ' productos de ' + item.name + '">' +
                                '<span class="detail-subsub-name">' + item.name + '</span>' +
                                '<span class="detail-subsub-count">' + item.count + '</span>' +
                            '</a>';
                        }).join("") +
                    '</div>';
                } else {
                    itemsHtml = '<div style="padding: 10px 8px; font-size: 0.80rem; color: #888;">Productos de catálogo general</div>';
                }

                var expandBtnHtml = "";
                if (totalItems > 5) {
                    if (!isExpanded) {
                        var remaining = totalItems - 5;
                        expandBtnHtml = '<button type="button" class="btn-expand-subsubs js-expand-subsubs" data-sub-key="' + subKey + '">' +
                            '<span>+ Ver ' + remaining + ' familias más</span>' +
                            '<i class="fa-solid fa-chevron-down"></i>' +
                        '</button>';
                    } else {
                        expandBtnHtml = '<button type="button" class="btn-expand-subsubs js-expand-subsubs" data-sub-key="' + subKey + '">' +
                            '<span>- Ver menos</span>' +
                            '<i class="fa-solid fa-chevron-up"></i>' +
                        '</button>';
                    }
                }

                subgridHtml += '<div class="detail-sub-card">' +
                    '<div class="detail-sub-card-header">' +
                        '<div class="detail-sub-card-title-group">' +
                            '<a href="/search/?q=' + encodeURIComponent(sub.name) + '" class="detail-sub-card-title" title="Ver productos de ' + (sub.displayName || sub.name) + '">' +
                                (sub.displayName || sub.name) +
                            '</a>' +
                        '</div>' +
                    '</div>' +
                    '<div class="detail-sub-card-body">' +
                        itemsHtml +
                        expandBtnHtml +
                    '</div>' +
                '</div>';
            });

            var catLink = currentCat.url || (currentCat.id === "agua" ? "/agua1" : (currentCat.id === "riego" ? "/riego1" : "/" + currentCat.id));

            categoryDetailHero.innerHTML = '<div class="category-detail-hero-header">' +
                '<div style="flex-grow: 1;">' +
                    '<h2 class="category-detail-hero-title">' + (currentCat.displayName || currentCat.name) + '</h2>' +
                    '<p class="category-detail-hero-desc">' + (currentCat.description || 'Catálogo industrial de repuestos y equipos especializados.') + '</p>' +
                '</div>' +
                '<div class="category-detail-hero-pills">' +
                    '<span class="hero-pill">' + subcats.length + ' subcategorías</span>' +
                '</div>' +
            '</div>' +
            '<div class="category-subcategories-grid" id="categoryDetailSubgrid">' +
                subgridHtml +
            '</div>' +
            '<div class="category-detail-hero-meta">' +
                '<a href="' + catLink + '" class="btn btn-primary btn-sm btn-detail-full-catalog" title="Explorar todos los productos de ' + (currentCat.displayName || currentCat.name) + '">' +
                    'Ver catálogo de ' + (currentCat.displayName || currentCat.name) + ' <i class="fa-solid fa-arrow-right ml-1"></i>' +
                '</a>' +
            '</div>';

            var totalInitialProducts = sortedCats.reduce(function(sum, c) { return sum + (c.count || 0); }, 0);
            categoriesCountPills.forEach(function(pill) {
                pill.innerHTML = '<strong>' + sortedCats.length + '</strong> rubros • <strong>' + totalInitialProducts.toLocaleString('es-AR') + '</strong> productos';
            });
        }

        function renderSearchResults(query, sortedCats) {
            var matchedCards = [];
            var totalMatches = 0;

            sortedCats.forEach(function(cat) {
                var catMatches = cat.name.toLowerCase().indexOf(query) !== -1 ||
                    (cat.displayName && cat.displayName.toLowerCase().indexOf(query) !== -1) ||
                    (cat.description && cat.description.toLowerCase().indexOf(query) !== -1);

                var subcats = cat.subcategories || [];
                subcats.forEach(function(sub) {
                    var subMatches = sub.name.toLowerCase().indexOf(query) !== -1 ||
                        (sub.displayName && sub.displayName.toLowerCase().indexOf(query) !== -1);

                    var matchedSubsubs = [];
                    var allSubsubs = sub.subsubcategories || [];
                    allSubsubs.forEach(function(sss) {
                        if (sss.name.toLowerCase().indexOf(query) !== -1 || catMatches || subMatches) {
                            matchedSubsubs.push(sss);
                        }
                    });

                    if (catMatches || subMatches || matchedSubsubs.length > 0) {
                        matchedCards.push({
                            catId: cat.id,
                            catName: cat.displayName || cat.name,
                            subName: sub.displayName || sub.name,
                            subCount: sub.count,
                            items: matchedSubsubs.length > 0 ? matchedSubsubs : allSubsubs
                        });
                        totalMatches += sub.count;
                    }
                });
            });

            if (matchedCards.length === 0) {
                categoryDetailHero.innerHTML = '<div class="search-results-hero">' +
                    '<div>' +
                        '<h3 class="search-results-hero-title">Búsqueda: "' + catSearchQuery + '"</h3>' +
                        '<p style="margin: 4px 0 0 0; font-size: 0.85rem; color: #666;">Sin coincidencias en categorías ni familias de repuestos.</p>' +
                    '</div>' +
                    '<button type="button" class="btn btn-outline-primary btn-sm" id="btnResetSearchHero">' +
                        '<i class="fa-solid fa-rotate-left mr-1"></i> Restablecer Búsqueda' +
                    '</button>' +
                '</div>' +
                '<div class="brands-empty-state" style="margin-top: 20px; background: #fff; border: 1px solid var(--color-gray-border, #E2E8F0); border-radius: var(--radius-md, 8px); padding: 40px 20px; text-align: center;">' +
                    '<i class="fa-solid fa-circle-exclamation" style="font-size: 2.2rem; color: #aaa; margin-bottom: 12px;"></i>' +
                    '<h4 style="margin-bottom: 8px;">No encontramos coincidencias para "' + catSearchQuery + '"</h4>' +
                    '<p style="font-size: 0.88rem; color: #666; max-width: 480px; margin: 0 auto 20px auto;">' +
                        'Revisá la ortografía o consultá directamente con nuestros asesores comerciales para cotizar repuestos o equipos a pedido.' +
                    '</p>' +
                    '<button type="button" class="btn btn-primary btn-sm" id="btnResetSearchAction">' +
                        '<i class="fa-solid fa-layer-group mr-1"></i> Ver todos los rubros' +
                    '</button>' +
                '</div>';
                return;
            }

            var subgridHtml = "";
            matchedCards.forEach(function(card) {
                var items = card.items.slice(0, 8);
                subgridHtml += '<div class="detail-sub-card">' +
                    '<div class="detail-sub-card-header">' +
                        '<div class="detail-sub-card-title-group">' +
                            '<span class="detail-sub-card-category-tag">' + card.catName + '</span>' +
                            '<a href="/search/?q=' + encodeURIComponent(card.subName) + '" class="detail-sub-card-title" title="Ver ' + card.subName + '">' +
                                highlightMatches(card.subName, catSearchQuery) +
                            '</a>' +
                        '</div>' +
                    '</div>' +
                    '<div class="detail-sub-card-body">' +
                        '<div class="detail-subsub-list">' +
                            items.map(function(item) {
                                return '<a href="/search/?q=' + encodeURIComponent(item.name) + '" class="detail-subsub-item" title="Ver ' + item.name + '">' +
                                    '<span class="detail-subsub-name">' + highlightMatches(item.name, catSearchQuery) + '</span>' +
                                    '<span class="detail-subsub-count">' + item.count + '</span>' +
                                '</a>';
                            }).join("") +
                        '</div>' +
                        (card.items.length > 8 ? '<a href="/search/?q=' + encodeURIComponent(card.subName) + '" class="btn-expand-subsubs" style="text-decoration: none;"><span>Ver ' + (card.items.length - 8) + ' repuestos más en catálogo →</span></a>' : "") +
                    '</div>' +
                '</div>';
            });

            categoryDetailHero.innerHTML = '<div class="search-results-hero">' +
                '<div>' +
                    '<h3 class="search-results-hero-title">Resultados para "' + highlightMatches(catSearchQuery, catSearchQuery) + '"</h3>' +
                    '<p style="margin: 4px 0 0 0; font-size: 0.88rem; color: #666;">Mostrando ' + matchedCards.length + ' subcategorías que coinciden con tu búsqueda técnica.</p>' +
                '</div>' +
                '<div style="display: flex; align-items: center; gap: 10px;">' +
                    '<span class="search-results-badge">' + matchedCards.length + ' grupos</span>' +
                    '<button type="button" class="btn btn-outline-primary btn-sm" id="btnResetSearchHero">' +
                        '<i class="fa-solid fa-xmark mr-1"></i> Limpiar' +
                    '</button>' +
                '</div>' +
            '</div>' +
            '<div class="category-subcategories-grid" id="categoryDetailSubgrid" style="margin-top: 20px;">' +
                subgridHtml +
            '</div>';

            categoriesCountPills.forEach(function(pill) {
                pill.innerHTML = '<strong>' + matchedCards.length + '</strong> subcategorías • <strong>' + totalMatches.toLocaleString('es-AR') + '</strong> productos';
            });
        }

        // Initialize with available categories data
        var categoriesInitDone = false;

        // Category names are shown in sentence case ("Máquinas a batería"), never Title Case or ALL CAPS
        function toSentenceCase(str) {
            if (!str) return str;
            var lower = str.toLocaleLowerCase("es");
            return lower.charAt(0).toLocaleUpperCase("es") + lower.slice(1);
        }

        function runCategoriesInit() {
            var tree = window.REAL_CATEGORIES_TREE;
            if (!tree || tree.length === 0 || categoriesInitDone) return;
            categoriesInitDone = true; // "load" and the polling fallback can both fire

            tree.forEach(function(cat) {
                cat.displayName = toSentenceCase(cat.displayName || cat.name);
                (cat.subcategories || []).forEach(function(sub) {
                    sub.displayName = toSentenceCase(sub.displayName || sub.name);
                    (sub.subsubcategories || []).forEach(function(sss) { sss.name = toSentenceCase(sss.name); });
                });
            });

            var sortedCats = tree.slice().sort(function(a, b) {
                return (a.displayName || a.name).localeCompare(b.displayName || b.name, "es");
            });

            activeCatId = sortedCats[0] ? sortedCats[0].id : "agua";

            try {
                var urlParams = new URLSearchParams(window.location.search);
                var initialCat = urlParams.get("cat") || urlParams.get("category");
                var initialQuery = urlParams.get("search") || urlParams.get("q");

                if (initialCat) {
                    for (var i = 0; i < sortedCats.length; i++) {
                        if (sortedCats[i].id.toLowerCase() === initialCat.toLowerCase()) {
                            activeCatId = sortedCats[i].id;
                            if (categoriesSection) {
                                categoriesSection.classList.remove("mobile-step-categories");
                                categoriesSection.classList.add("mobile-step-detail");
                            }
                            break;
                        }
                    }
                }

                if (initialQuery && categoriesSearchInput) {
                    categoriesSearchInput.value = initialQuery;
                    catSearchQuery = initialQuery.trim();
                    if (categoriesClearBtn) categoriesClearBtn.style.display = "flex";
                }
            } catch(e) {}

            renderMasterSidebar(sortedCats);
            renderDetailPanel(sortedCats);

            // Progressive disclosure delegation on detailHero
            categoryDetailHero.addEventListener("click", function(e) {
                var btn = e.target.closest(".js-expand-subsubs");
                if (btn) {
                    var subKey = btn.getAttribute("data-sub-key");
                    if (subKey) {
                        if (expandedSubcategories.has(subKey)) {
                            expandedSubcategories.delete(subKey);
                        } else {
                            expandedSubcategories.add(subKey);
                        }
                        renderDetailPanel(sortedCats);
                    }
                    return;
                }

                var resetBtn = e.target.closest("#btnResetSearchHero, #btnResetSearchAction");
                if (resetBtn) {
                    catSearchQuery = "";
                    if (categoriesSearchInput) categoriesSearchInput.value = "";
                    if (categoriesClearBtn) categoriesClearBtn.style.display = "none";
                    renderMasterSidebar(sortedCats);
                    renderDetailPanel(sortedCats);
                }
            });

            if (categoriesMobileBackBtn) {
                categoriesMobileBackBtn.addEventListener("click", function() {
                    if (categoriesSection) {
                        categoriesSection.classList.remove("mobile-step-detail");
                        categoriesSection.classList.add("mobile-step-categories");
                        categoriesSection.scrollIntoView({ behavior: "smooth", block: "start" });
                    }
                });
            }

            // Search: live filtering on desktop; on mobile the query only runs when the user taps "Buscar"
            var categoriesSearchForm = document.getElementById("categoriesPageSearchForm");
            var isMobileDirectory = function() { return window.matchMedia("(max-width: 992px)").matches; };

            function runCategoriesSearch(value) {
                catSearchQuery = value.trim();
                renderMasterSidebar(sortedCats);
                renderDetailPanel(sortedCats);
                return catSearchQuery;
            }

            if (categoriesSearchInput) {
                categoriesSearchInput.addEventListener("input", function(e) {
                    var value = e.target.value;
                    if (categoriesClearBtn) {
                        categoriesClearBtn.style.display = value.trim().length > 0 ? "flex" : "none";
                    }
                    // Mobile: wait for submit, except when the field is emptied (restore the full list)
                    if (isMobileDirectory() && value.trim().length > 0) return;
                    runCategoriesSearch(value);
                });
            }

            if (categoriesSearchForm) {
                categoriesSearchForm.addEventListener("submit", function(e) {
                    e.preventDefault();
                    var query = runCategoriesSearch(categoriesSearchInput ? categoriesSearchInput.value : "");
                    if (categoriesSearchInput) categoriesSearchInput.blur(); // closes the mobile keyboard

                    if (query.length > 0 && isMobileDirectory() && categoriesSection) {
                        categoriesSection.classList.remove("mobile-step-categories");
                        categoriesSection.classList.add("mobile-step-detail");
                        categoriesSection.scrollIntoView({ behavior: "smooth", block: "start" });
                    }
                });
            }

            if (categoriesClearBtn) {
                categoriesClearBtn.addEventListener("click", function() {
                    if (categoriesSearchInput) {
                        categoriesSearchInput.value = "";
                        categoriesSearchInput.focus();
                    }
                    categoriesClearBtn.style.display = "none";
                    catSearchQuery = "";
                    renderMasterSidebar(sortedCats);
                    renderDetailPanel(sortedCats);
                });
            }
        }

        if (window.REAL_CATEGORIES_TREE && window.REAL_CATEGORIES_TREE.length > 0) {
            runCategoriesInit();
        } else {
            window.addEventListener("load", runCategoriesInit);
            // Polling fallback
            var checkCatTree = setInterval(function() {
                if (window.REAL_CATEGORIES_TREE && window.REAL_CATEGORIES_TREE.length > 0) {
                    clearInterval(checkCatTree);
                    runCategoriesInit();
                }
            }, 100);
            setTimeout(function() { clearInterval(checkCatTree); }, 4000);
        }
    }

    /* ==========================================================================
       Brands Marquee Controls (Manual navigation with left/right arrows)
       ========================================================================== */
    (function setupBrandsMarqueeControls() {
        var resumeTimer = null;
        var currentOffset = null;
        var isHovered = false;

        function getTrack() {
            return document.querySelector(".brands-marquee-track");
        }

        function getContainer() {
            return document.querySelector(".brands-marquee-container");
        }

        function getTrackOffset(trackEl) {
            if (!trackEl) return 0;
            var style = window.getComputedStyle(trackEl);
            var matrix = style.transform || style.webkitTransform;
            if (!matrix || matrix === "none") return 0;
            var values = matrix.split('(')[1].split(')')[0].split(',');
            return parseFloat(values[4]) || 0;
        }

        function freezeAtCurrentPosition() {
            var trackEl = getTrack();
            if (!trackEl) return;
            if (currentOffset === null) {
                currentOffset = getTrackOffset(trackEl);
                trackEl.style.animation = "none";
                trackEl.style.transition = "none";
                trackEl.style.transform = "translateX(" + currentOffset + "px)";
            }
        }

        function resumeMarquee() {
            var trackEl = getTrack();
            if (!trackEl) return;
            var containerEl = getContainer();
            var speed = parseFloat(containerEl ? containerEl.dataset.speed : 42) || 42;
            var singleGroupWidth = trackEl.scrollWidth / 2;
            if (singleGroupWidth <= 0) return;

            if (currentOffset !== null) {
                var normalized = currentOffset % singleGroupWidth;
                if (normalized > 0) {
                    normalized -= singleGroupWidth;
                }
                var progress = Math.abs(normalized) / singleGroupWidth;
                var negativeDelay = -(progress * speed);

                trackEl.style.transition = "none";
                trackEl.style.transform = "";
                trackEl.style.animation = "";
                trackEl.style.animationDelay = negativeDelay + "s";
                currentOffset = null;
            }
        }

        function moveBrandsMarquee(direction) {
            var trackEl = getTrack();
            if (!trackEl) return;

            var singleGroupWidth = trackEl.scrollWidth / 2;
            if (singleGroupWidth <= 0) return;

            freezeAtCurrentPosition();

            // Step size: ~1.5 cards depending on screen width
            var step = window.innerWidth < 768 ? 160 : 280;

            // Wrap backward if moving prev and reaching > 0 to avoid blank space on the left
            if (direction === "prev" && (currentOffset + step > 0)) {
                currentOffset -= singleGroupWidth;
                trackEl.style.transition = "none";
                trackEl.style.transform = "translateX(" + currentOffset + "px)";
                void trackEl.offsetHeight; // trigger reflow
            } else if (direction === "next" && (currentOffset - step < -singleGroupWidth * 1.5)) {
                currentOffset += singleGroupWidth;
                trackEl.style.transition = "none";
                trackEl.style.transform = "translateX(" + currentOffset + "px)";
                void trackEl.offsetHeight;
            }

            if (direction === "next") {
                currentOffset -= step;
            } else {
                currentOffset += step;
            }

            trackEl.style.transition = "transform 0.35s cubic-bezier(0.25, 1, 0.5, 1)";
            trackEl.style.transform = "translateX(" + currentOffset + "px)";

            // Resume after inactivity timeout if mouse moves away or on touch devices
            clearTimeout(resumeTimer);
            resumeTimer = setTimeout(function() {
                var wrapper = document.querySelector(".brands-marquee-wrapper");
                if (!wrapper || !wrapper.matches(":hover")) {
                    isHovered = false;
                    resumeMarquee();
                }
            }, 2500);
        }

        // Freeze when mouse enters wrapper or arrows
        document.addEventListener("mouseenter", function(e) {
            var target = e.target;
            if (target && (target.closest && (target.closest(".brands-marquee-wrapper") || target.closest(".brands-marquee-arrow")))) {
                isHovered = true;
                clearTimeout(resumeTimer);
                freezeAtCurrentPosition();
            }
        }, true);

        // Resume when mouse leaves wrapper
        document.addEventListener("mouseleave", function(e) {
            var target = e.target;
            if (target && target.classList && target.classList.contains("brands-marquee-wrapper")) {
                isHovered = false;
                clearTimeout(resumeTimer);
                resumeTimer = setTimeout(function() {
                    var wrapper = document.querySelector(".brands-marquee-wrapper");
                    if (!wrapper || !wrapper.matches(":hover")) {
                        isHovered = false;
                        resumeMarquee();
                    }
                }, 400);
            }
        }, true);

        document.addEventListener("click", function(e) {
            var prevBtn = e.target.closest(".js-brands-marquee-prev");
            var nextBtn = e.target.closest(".js-brands-marquee-next");
            var btn = prevBtn || nextBtn;
            if (btn) {
                e.preventDefault();
                e.stopPropagation();
                if (btn.blur) btn.blur();
                moveBrandsMarquee(prevBtn ? "prev" : "next");
            }
        });

        document.addEventListener("touchend", function(e) {
            var btn = e.target.closest(".brands-marquee-arrow");
            if (btn) {
                if (btn.blur) btn.blur();
                clearTimeout(resumeTimer);
                resumeTimer = setTimeout(function() {
                    isHovered = false;
                    resumeMarquee();
                }, 2000);
            }
        }, { passive: true });
    })();

});
