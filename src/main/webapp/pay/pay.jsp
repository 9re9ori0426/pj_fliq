<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>

<section class="pay" aria-labelledby="pay-title">
    <header class="pay__heading">
        <a href="<c:url value='/home'/>">← 메인으로</a>
        <h1 id="pay-title">결제 확인</h1>
    </header>

    <div class="pay__layout">
        <section class="pay__panel" aria-labelledby="pay-item-title">
            <h2 id="pay-item-title">주문 상품</h2>
            <div class="pay__item">
                <c:if test="${not empty checkout.pi_storage}">
                    <c:set var="photoUrl" value="${checkout.pi_storage}"/>
                    <c:if test="${not fn:startsWith(photoUrl, 'https://')}">
                        <c:if test="${not fn:startsWith(photoUrl, '/')}">
                            <c:set var="photoUrl" value="/${photoUrl}"/>
                        </c:if>
                        <c:url var="photoUrl" value="${photoUrl}"/>
                    </c:if>
                    <img src="<c:out value='${photoUrl}'/>" alt="상품 대표 사진" width="104" height="104">
                </c:if>
                <div>
                    <p class="pay__type">${checkout.entry_type eq 'AUCTION' ? '낙찰 구매' : '일반판매'}</p>
                    <h3><c:out value="${checkout.p_title}"/></h3>
                </div>
            </div>
        </section>

        <section class="pay__panel pay__summary" aria-labelledby="pay-total-title">
            <h2 id="pay-total-title">총 결제 금액</h2>
            <p class="pay__amount"><fmt:formatNumber value="${checkout.o_total_amount}" pattern="#,##0"/>원</p>

            <%-- 결제하기를 누르면 기존 주문 저장 요청으로 연결해주는 로직 --%>
            <form method="post" action="<c:url value='/product-purchase'/>">
                <input type="hidden" name="productId" value="${checkout.o_product_id}">
                <input type="hidden" name="price" value="${checkout.o_total_amount}">
                <input type="hidden" name="token" value="${sessionScope.purchaseToken}">
                <button class="fliq-button fliq-button--primary pay__button" type="submit">결제하기</button>
            </form>
            <p class="pay__note">시연용 주문 화면</p>
        </section>
    </div>
</section>
