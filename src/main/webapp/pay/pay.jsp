<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>

<section class="pay" aria-labelledby="pay-title">
    <header class="pay__heading">
        <button class="pay__back" type="button" onclick="window.history.back()">
            <span aria-hidden="true">←</span> 돌아가기
        </button>
        <h1 id="pay-title">결제 확인</h1>
    </header>

    <div class="pay__layout">
        <div class="pay__content">
            <section class="pay__panel pay__product" aria-labelledby="pay-item-title">
                <div>
                    <h2 id="pay-item-title">주문 상품</h2>
                    <p class="pay__type">${checkout.entry_type eq 'AUCTION' ? '낙찰 구매' : '일반판매'}</p>
                    <h3><c:out value="${checkout.p_title}"/></h3>
                </div>

                <c:choose>
                    <c:when test="${not empty checkout.pi_storage}">
                        <c:set var="photoPath" value="${checkout.pi_storage}"/>
                        <c:if test="${not fn:startsWith(photoPath, 'https://')
                                      and not fn:startsWith(photoPath, 'http://')
                                      and not fn:startsWith(photoPath, '/')}">
                            <c:set var="photoPath" value="/${photoPath}"/>
                        </c:if>
                        <c:url var="photoUrl" value="${photoPath}"/>
                        <img class="pay__photo" src="<c:out value='${photoUrl}'/>"
                             alt="상품 대표 사진" width="88" height="88">
                    </c:when>
                    <c:otherwise>
                        <span class="pay__photo pay__photo--empty">사진 없음</span>
                    </c:otherwise>
                </c:choose>
            </section>

            <section class="pay__panel" aria-labelledby="pay-delivery-title">
                <h2 id="pay-delivery-title">배송지</h2>
                <div class="pay__fields">
                    <label class="pay__field">
                        주소
                        <input type="text" placeholder="도로명과 건물 번호" autocomplete="off" spellcheck="false">
                    </label>
                    <label class="pay__field">
                        상세주소
                        <input type="text" placeholder="동·호수 등 상세주소" autocomplete="off" spellcheck="false">
                    </label>
                </div>
            </section>

            <section class="pay__panel" aria-labelledby="pay-method-title">
                <h2 id="pay-method-title">결제수단</h2>
                <div class="pay__methods" role="radiogroup" aria-labelledby="pay-method-title">
                    <label class="pay__option">
                        <input type="radio" name="pay-method" value="card" checked>
                        <span class="pay__option-face">신용·체크카드</span>
                    </label>
                    <label class="pay__option">
                        <input type="radio" name="pay-method" value="transfer">
                        <span class="pay__option-face">계좌이체</span>
                    </label>
                    <label class="pay__option">
                        <input type="radio" name="pay-method" value="deposit">
                        <span class="pay__option-face">무통장입금</span>
                    </label>
                    <label class="pay__option">
                        <input type="radio" name="pay-method" value="mobile">
                        <span class="pay__option-face">QR 결제</span>
                    </label>
                    <label class="pay__option">
                        <input type="radio" name="pay-method" value="toss">
                        <span class="pay__option-face">
                            <img class="pay__logo pay__logo--mark" src="<c:url value='https://res.cloudinary.com/e1rax3tu/image/upload/v1796870538/toss.png'/>"
                                 alt="" width="21" height="18">
                            toss pay
                        </span>
                    </label>
                    <label class="pay__option">
                        <input type="radio" name="pay-method" value="naver">
                        <span class="pay__option-face">
                            <img class="pay__logo pay__logo--mark" src="<c:url value='https://res.cloudinary.com/e1rax3tu/image/upload/v1796870537/naver.png'/>"
                                 alt="" width="18" height="18">
                            네이버페이
                        </span>
                    </label>
                    <label class="pay__option">
                        <input type="radio" name="pay-method" value="kakao">
                        <span class="pay__option-face">
                            <img class="pay__logo" src="<c:url value='https://res.cloudinary.com/e1rax3tu/image/upload/v1796870537/kakao.png'/>"
                                 alt="" width="36" height="14">
                            카카오페이
                        </span>
                    </label>
                    <label class="pay__option">
                        <input type="radio" name="pay-method" value="payco">
                        <span class="pay__option-face">
                            <img class="pay__logo" src="<c:url value='https://res.cloudinary.com/e1rax3tu/image/upload/v1796870537/payco.png'/>"
                                 alt="" width="38" height="12">
                            페이코
                        </span>
                    </label>
                </div>
            </section>
        </div>

        <section class="pay__panel pay__summary" aria-labelledby="pay-total-title">
            <h2 id="pay-total-title">총 결제 금액</h2>
            <p class="pay__amount"><fmt:formatNumber value="${checkout.o_total_amount}" pattern="#,##0"/>원</p>

            <form method="post" action="<c:url value='/product-purchase'/>">
                <input type="hidden" name="productId" value="${checkout.o_product_id}">
                <input type="hidden" name="price" value="${checkout.o_total_amount}">
                <input type="hidden" name="token" value="<c:out value='${sessionScope.purchaseToken}'/>">
                <button class="fliq-button fliq-button--primary pay__button" type="submit">결제하기</button>
            </form>
        </section>
    </div>
</section>