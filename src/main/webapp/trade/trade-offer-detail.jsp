<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>

<%-- 로그인한 회원이 제안을 받은 경우와 보낸 경우를 나눠 상품 방향을 정한다. --%>
<c:url var="offersUrl" value="/trade-offers">
    <c:param name="box" value="${isTradeReceiver ? 'received' : 'sent'}"/>
</c:url>
<section class="trade-page" aria-labelledby="trade-title">
    <a class="trade-back" href="<c:out value='${offersUrl}'/>">← 제안함으로 돌아가기</a>
    <header class="trade-heading trade-heading--status">
        <div>
            <h1 id="trade-title">물물교환 제안 상세</h1>
        </div>
        <span class="trade-status" data-status="<c:out value='${offer.to_status}'/>">
            <c:out value="${offer.status_label}"/>
        </span>
    </header>

    <%-- 현재 제안 상세 DTO는 상품명만 전달하므로 해당 정보로 비교한다. --%>
    <div class="trade-comparison">
        <article class="trade-panel trade-item">
            <h2 class="trade-label">내가 줄 상품</h2>
            <p class="trade-item__title"><c:out value="${isTradeReceiver ? offer.target_title : offer.offered_title}"/></p>
        </article>
        <article class="trade-panel trade-item trade-item--receive">
            <h2 class="trade-label">내가 받을 상품</h2>
            <p class="trade-item__title"><c:out value="${isTradeReceiver ? offer.offered_title : offer.target_title}"/></p>
        </article>
        <span class="trade-swap" aria-hidden="true">⇄</span>
    </div>

    <c:if test="${offer.to_status eq 'PENDING'}">
        <div class="trade-actions">
                <%-- 기존 처리 값과 권한 분기를 유지한다. 받은 제안은 수락·거절, 보낸 제안은 철회만 표시한다. --%>
            <form action="<c:url value='/trade-offers'/>" method="post">
                <input type="hidden" value="${offer.to_id}" name="offerId">
                <c:choose>
                    <c:when test="${isTradeReceiver}">
                        <button class="fliq-button fliq-button--primary" type="submit" name="action" value="accept"
                                onclick="return confirm('교환을 수락하시겠습니다?');">수락</button>
                        <button class="fliq-button" type="submit" name="action" value="reject"
                                onclick="return confirm('교환을 거절하시겠습니다?');">거절</button>
                    </c:when>
                    <c:otherwise>
                        <button class="fliq-button trade-button--danger" type="submit" name="action" value="withdraw"
                                onclick="return confirm('교환을 철회하시겠습니다?');">철회</button>
                    </c:otherwise>
                </c:choose>
            </form>
        </div>
    </c:if>
</section>