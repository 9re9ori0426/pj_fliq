<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>

<section class="purchase-confirmation">
    <c:url var="productUrl" value="/product-detail">
        <c:param name="productId" value="${product.p_id}"/>
    </c:url>
    <a class="sale-detail__back" href="${productUrl}">← 상품 상세</a>

    <section class="purchase-confirmation__panel"
             aria-labelledby="purchase-confirmation-title">
        <h1 id="purchase-confirmation-title">구매 확인</h1>
        <h2><c:out value="${product.p_title}"/></h2>

        <p class="sale-detail__price">
            <fmt:formatNumber value="${product.p_sale_price}" pattern="#,##0"/><span>원</span>
        </p>
        <p class="purchase-confirmation__method">일반판매</p>

        <%-- 일반판매 구매 확인을 공통 결제 화면으로 연결해주는 로직 --%>
        <c:url var="payUrl" value="/pay">
            <c:param name="productId" value="${product.p_id}"/>
        </c:url>
        <a class="fliq-button fliq-button--primary" href="${payUrl}">결제 화면으로</a>
    </section>
</section>
