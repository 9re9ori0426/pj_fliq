<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<!DOCTYPE html>
<html lang="ko">
<head>
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>구매 확인 | FLIQ</title>
    <link rel="stylesheet" href="<c:url value='/css/home.css?ui=3'/>">
    <link rel="stylesheet" href="<c:url value='/css/product-detail.css?ui=3'/>">
    <%-- 페이지별 레이아웃을 읽은 뒤 FLIQ 공통 색상과 버튼 스타일을 적용한다. --%>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/fliq-theme.css">
</head>
<body>
<main class="purchase-confirmation">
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
        <p class="purchase-confirmation__method">구매 방식 · 테스트 결제</p>

        <form method="post" action="<c:url value='/product-purchase'/>">
            <%-- 확인 화면에서 본 상품과 가격을 구매 요청에 전달한다. --%>
            <input type="hidden" name="productId" value="${product.p_id}">
            <input type="hidden" name="price" value="${product.p_sale_price}">
            <input type="hidden" name="token" value="${sessionScope.purchaseToken}">
            <button type="submit" class="fliq-button fliq-button--primary">구매 완료</button>
        </form>
    </section>
</main>
</body>
</html>