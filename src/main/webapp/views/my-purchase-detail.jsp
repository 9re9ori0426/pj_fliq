<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<!DOCTYPE html>
<html lang="ko">
<head>
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>구매 상세 | FLIQ</title>
    <link rel="stylesheet" href="<c:url value='/css/home.css'/>">
    <link rel="stylesheet" href="<c:url value='/css/product-detail.css'/>">
    <%-- 페이지별 레이아웃을 읽은 뒤 FLIQ 공통 색상과 버튼 스타일을 적용한다. --%>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/fliq-theme.css">
</head>
<body>
<main class="sale-detail">
    <a class="sale-detail__back" href="<c:url value='/my-products?tab=purchases'/>">
        ← 구매 목록
    </a>

    <div class="sale-detail__layout">
        <div class="sale-detail__photo">
            <c:choose>
                <c:when test="${empty order.pi_storage}">
                    <span>등록된 사진이 없습니다.</span>
                </c:when>
                <c:otherwise>
                    <%-- 외부 사진은 저장된 주소를 쓰고, 로컬 사진에는 앱 경로를 붙인다. --%>
                    <c:choose>
                        <c:when test="${fn:startsWith(order.pi_storage, 'https://')}">
                            <c:set var="photoUrl" value="${order.pi_storage}"/>
                        </c:when>
                        <c:otherwise>
                            <c:url var="photoUrl" value="/${order.pi_storage}"/>
                        </c:otherwise>
                    </c:choose>
                    <img src="<c:out value='${photoUrl}'/>"
                         alt="<c:out value='${order.p_title}'/> 상품 사진">
                </c:otherwise>
            </c:choose>
        </div>

        <section class="sale-detail__summary">
            <p class="sale-detail__status">구매 확정</p>
            <h1><c:out value="${order.p_title}"/></h1>
            <p class="sale-detail__price">
                <fmt:formatNumber value="${order.o_total_amount}" pattern="#,##0"/>원
            </p>
            <p>주문 번호 <c:out value="${order.o_id}"/></p>
        </section>
    </div>

    <section class="sale-detail__description">
        <h2>상품 설명</h2>
        <p><c:out value="${order.p_description}"/></p>
    </section>
</main>
</body>
</html>