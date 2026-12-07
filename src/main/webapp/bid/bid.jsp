<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>

<c:url var="detailUrl" value="/auction-detail">
    <c:param name="productId" value="${auction.p_id}"/>
</c:url>
<fmt:formatNumber var="money" value="${param.amount}" pattern="#,##0"/>

<section class="sale-detail auction-view">
    <h1><c:out value="${auction.p_title}"/></h1>
    <p>입찰 전 금액 확인</p>

    <div class="sale-detail__summary bid-confirm-card">
        <h2>${money}원으로 입찰할까요?</h2>

        <p>
            현재가 <fmt:formatNumber value="${auction.a_current_price}" pattern="#,##0"/>원
            · 현재 최소 입찰가 <fmt:formatNumber value="${auction.minBid}" pattern="#,##0"/>원
        </p>

        <p class="bid-confirm-price">입찰 금액 ${money}원</p>

        <c:if test="${not empty bidError}">
            <p role="alert"><c:out value="${bidError}"/></p>
        </c:if>

        <div class="bid-controls">
            <a class="fliq-button" href="${detailUrl}">돌아가기</a>

            <c:if test="${not empty auction and not empty sessionScope.user
                          and auction.p_users_id ne sessionScope.user.u_id
                          and auction.a_open eq 'Y'}">
                <form method="post" action="<c:url value='/bid'/>">
                    <input type="hidden" name="productId" value="${auction.p_id}">
                    <input type="hidden" name="amount"
                           value="<c:out value='${param.amount}'/>">

                    <button type="submit" class="fliq-button fliq-button--primary">
                            ${money}원 입찰하기
                    </button>
                </form>
            </c:if>
        </div>
    </div>
</section>
