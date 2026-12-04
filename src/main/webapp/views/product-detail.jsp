<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<!DOCTYPE html>
<html lang="ko">
<head>
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title><c:out value="${product.p_title}"/> | FLIQ</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/home.css?ui=3">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/product-detail.css?ui=3">
    <%-- 페이지별 레이아웃을 읽은 뒤 FLIQ 공통 색상과 버튼 스타일을 적용한다. --%>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/fliq-theme.css">
</head>
<body>
<div class="fliq-page">
    <header class="fliq-header">
        <a class="fliq-logo" href="<c:url value='/home'/>">FLIQ</a>
    </header>

    <main class="sale-detail">
        <a class="sale-detail__back" href="<c:url value='/sell'/>#product-list">
            ← 일반판매 목록
        </a>

        <div class="sale-detail__layout">
            <div class="sale-detail__photo">
                <c:choose>
                    <c:when test="${not empty product.pi_storage}">
                        <%-- Cloudinary 주소는 그대로 쓰고, 이전 사진 경로에는 웹앱 주소를 붙인다. --%>
                        <c:choose>
                            <c:when test="${fn:startsWith(product.pi_storage, 'https://')}">
                                <c:set var="photoUrl" value="${product.pi_storage}"/>
                            </c:when>
                            <c:otherwise>
                                <c:url var="photoUrl" value="/${product.pi_storage}"/>
                            </c:otherwise>
                        </c:choose>

                        <img src="<c:out value='${photoUrl}'/>"
                             alt="<c:out value='${product.p_title}'/> 대표 사진">
                    </c:when>
                    <c:otherwise>
                        <span>등록된 사진이 없습니다.</span>
                    </c:otherwise>
                </c:choose>
            </div>

            <section class="sale-detail__summary" aria-labelledby="product-title">
                <div class="sale-detail__labels">
                    <%-- 판매 중인 상품에는 강조 색상을 적용한다. --%>
                    <span class="sale-detail__status ${product.p_sale_status eq 'AVAILABLE' ? 'sale-detail__status--available' : ''}">
                        <c:choose>
                            <c:when test="${product.p_sale_status eq 'AVAILABLE'}">판매 중</c:when>
                            <c:when test="${product.p_sale_status eq 'RESERVED'}">예약 중</c:when>
                            <c:when test="${product.p_sale_status eq 'SOLD'}">판매 완료</c:when>
                            <c:when test="${product.p_sale_status eq 'TRADED'}">교환 완료</c:when>
                            <c:when test="${product.p_sale_status eq 'ENDED'}">거래 종료</c:when>
                            <c:otherwise>일반판매</c:otherwise>
                        </c:choose>
                    </span>

                    <c:if test="${product.p_trade_ok eq 'Y'}">
                        <span class="sale-detail__status">교환 가능</span>
                    </c:if>
                </div>

                <h1 id="product-title"><c:out value="${product.p_title}"/></h1>

                <p class="sale-detail__price">
                    <%-- 가격에 천 단위 쉼표를 넣는다. --%>
                    <fmt:formatNumber value="${product.p_sale_price}" pattern="#,##0"/><span>원</span>
                </p>

                <dl class="sale-detail__meta">
                    <dt>거래 방식</dt>
                    <dd>일반판매</dd>
                    <dt>상품 번호</dt>
                    <dd><c:out value="${product.p_id}"/></dd>
                </dl>

                <a class="fliq-button sale-detail__description-link"
                   href="#product-description">상품 설명 보기 ↓</a>
                <%--   다른 회원의 판매 중 삼품을 볼때 구매 링크를 표시             --%>
                <c:if test="${not empty sessionScope.user and sessionScope.user.u_id ne product.p_users_id
                and product.p_sale_status eq 'AVAILABLE'}">
                    <c:url var="purchaseUrl" value="/product-purchase">
                        <c:param name="productId" value="${product.p_id}"/>
                    </c:url>
                    <a class="fliq-button fliq-button--primary sale-detail__buy"
                       href="${purchaseUrl}">구매하기</a>
                    <%--  productId 가지고 채팅방 접속  --%>
                    <form action="chatRoom" method="post">
                        <button class="fliq-button" value="${product.p_id}" name="productId">채팅하기</button>
                    </form>
                </c:if>
                <button>교환 제안</button>
            </section>
        </div>

        <section id="product-description" class="sale-detail__description">
            <h2>상품 설명</h2>
            <c:choose>
                <c:when test="${not empty product.p_description}">
                    <p><c:out value="${product.p_description}"/></p>
                </c:when>
                <c:otherwise>
                    <p>등록된 설명이 없습니다.</p>
                </c:otherwise>
            </c:choose>
        </section>
    </main>
</div>
</body>
</html>