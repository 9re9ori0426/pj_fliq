<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>

<c:url var="detailUrl" value="/auction-detail">
    <c:param name="productId" value="${auction.p_id}"/>
</c:url>
<fmt:formatNumber var="money" value="${param.amount}" pattern="#,##0"/>

<link rel="stylesheet" href="<c:url value='/css/bid.css'/>">

<section class="bid-confirm" aria-labelledby="bid-title">
    <header class="bid-confirm__heading">
        <h1 id="bid-title"><c:out value="${auction.p_title}"/></h1>
        <p>입찰 전 금액 확인</p>
    </header>

    <div class="bid-confirm__card">
        <h2>이 금액으로 입찰할까요?</h2>

        <dl class="bid-confirm__prices">
            <div>
                <dt>현재가</dt>
                <dd><fmt:formatNumber value="${auction.a_current_price}" pattern="#,##0"/>원</dd>
            </div>
            <div>
                <dt>최소 입찰가</dt>
                <dd><fmt:formatNumber value="${auction.minBid}" pattern="#,##0"/>원</dd>
            </div>
            <div class="bid-confirm__amount">
                <dt>내 입찰 금액</dt>
                <dd><c:out value="${money}"/>원</dd>
            </div>
        </dl>

        <c:if test="${not empty bidError}">
            <p class="bid-confirm__error" role="alert"><c:out value="${bidError}"/></p>
        </c:if>

        <div class="bid-confirm__actions">
            <a class="fliq-button" href="${detailUrl}">돌아가기</a>

            <c:if test="${not empty auction and not empty sessionScope.user
                          and auction.p_users_id ne sessionScope.user.u_id
                          and auction.a_open eq 'Y'}">
                <form method="post" action="<c:url value='/bid'/>">
                    <input type="hidden" name="productId" value="${auction.p_id}">
                    <input type="hidden" name="amount" value="<c:out value='${param.amount}'/>">
                    <button type="submit" class="fliq-button fliq-button--primary">
                        입찰 확정
                    </button>
                </form>
            </c:if>
        </div>
    </div>
</section>
