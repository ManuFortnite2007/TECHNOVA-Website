(() => {
  'use strict';

  const menuButton = document.querySelector('.menu-toggle');
  const mainNav = document.querySelector('.main-nav');
  const backToTop = document.querySelector('.back-to-top');
  const contactForm = document.querySelector('#contact-form');
  const feedback = document.querySelector('#form-feedback');
  const interestSelect = document.querySelector('#interest');
  const privacyModal = document.querySelector('#privacy-modal');
  const privacyLink = document.querySelector('#privacy-link');
  const currentYear = document.querySelector('#current-year');

  if (currentYear) currentYear.textContent = String(new Date().getFullYear());

  if (menuButton && mainNav) {
    menuButton.addEventListener('click', () => {
      const isOpen = menuButton.getAttribute('aria-expanded') === 'true';
      menuButton.setAttribute('aria-expanded', String(!isOpen));
      menuButton.setAttribute('aria-label', isOpen ? 'Abrir menú' : 'Cerrar menú');
      mainNav.classList.toggle('is-open', !isOpen);
    });

    mainNav.querySelectorAll('a').forEach((link) => {
      link.addEventListener('click', () => {
        mainNav.classList.remove('is-open');
        menuButton.setAttribute('aria-expanded', 'false');
        menuButton.setAttribute('aria-label', 'Abrir menú');
      });
    });
  }

  document.querySelectorAll('[data-interest]').forEach((link) => {
    link.addEventListener('click', () => {
      const value = link.getAttribute('data-interest');
      if (!interestSelect || !value) return;
      const option = Array.from(interestSelect.options).find((item) => item.value === value || item.textContent.trim() === value);
      if (option) interestSelect.value = option.value || option.textContent.trim();
    });
  });

  if (contactForm && feedback) {
    contactForm.addEventListener('submit', (event) => {
      event.preventDefault();
      feedback.hidden = true;
      feedback.textContent = '';
      if (!contactForm.reportValidity()) return;

      const data = new FormData(contactForm);
      const contactName = String(data.get('contactName') || '').trim();
      const businessName = String(data.get('businessName') || '').trim();
      const interest = String(data.get('interest') || '').trim();
      const summary = `Solicitud demostrativa de ${contactName} (${businessName}) sobre ${interest}.`;

      feedback.textContent = `${summary} El formulario de esta versión es una demostración: no se enviaron ni almacenaron tus datos. Para recibir solicitudes reales, este módulo deberá conectarse al backend y al CRM de TECHNOVA.`;
      feedback.hidden = false;
      feedback.scrollIntoView({ behavior: 'smooth', block: 'nearest' });
    });
  }

  const closePrivacy = () => {
    if (!privacyModal) return;
    privacyModal.classList.remove('is-open');
    privacyModal.setAttribute('aria-hidden', 'true');
  };

  const openPrivacy = (event) => {
    event.preventDefault();
    if (!privacyModal) return;
    privacyModal.classList.add('is-open');
    privacyModal.setAttribute('aria-hidden', 'false');
    const closeButton = privacyModal.querySelector('.privacy-close');
    if (closeButton) closeButton.focus();
  };

  if (privacyLink) privacyLink.addEventListener('click', openPrivacy);
  document.querySelectorAll('[data-close-privacy]').forEach((button) => button.addEventListener('click', closePrivacy));
  document.addEventListener('keydown', (event) => {
    if (event.key === 'Escape') closePrivacy();
  });

  if (backToTop) {
    const updateTopButton = () => backToTop.classList.toggle('visible', window.scrollY > 650);
    window.addEventListener('scroll', updateTopButton, { passive: true });
    updateTopButton();
    backToTop.addEventListener('click', () => window.scrollTo({ top: 0, behavior: 'smooth' }));
  }

  const sections = Array.from(document.querySelectorAll('main section[id]'));
  const navLinks = Array.from(document.querySelectorAll('.main-nav a[href^="#"]'));
  if ('IntersectionObserver' in window && sections.length && navLinks.length) {
    const observer = new IntersectionObserver((entries) => {
      entries.forEach((entry) => {
        if (!entry.isIntersecting) return;
        navLinks.forEach((link) => {
          const isCurrent = link.getAttribute('href') === `#${entry.target.id}`;
          link.classList.toggle('active', isCurrent);
        });
      });
    }, { rootMargin: '-25% 0px -65% 0px', threshold: 0 });
    sections.forEach((section) => observer.observe(section));
  }
})();
