/* 동작 줄이기를 켠 사용자는 등장 효과 없이 상품을 본다. */
if ('IntersectionObserver' in window &&
    !window.matchMedia('(prefers-reduced-motion: reduce)').matches) {
    const cardObserver = new IntersectionObserver(function (entries, observer) {
        entries.forEach(function (entry) {
            if (entry.isIntersecting) {
                entry.target.classList.add('fliq-card--enter');

                // 이미 나타난 카드는 스크롤해도 다시 움직이지 않게 한다.
                observer.unobserve(entry.target);
            }
        });
    }, { threshold: 0.12 });

    document.querySelectorAll('.fliq-product-list .fliq-product-grid .fliq-card')
        .forEach(function (card) {
            cardObserver.observe(card);
        });
}