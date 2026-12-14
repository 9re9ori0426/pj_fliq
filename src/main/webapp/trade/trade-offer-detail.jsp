<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>

<%-- 로그인한 회원이 제안을 받은 경우와 보낸 경우를 나눠 상품 방향을 정한다. --%>
<c:url var="offersUrl" value="/trade-offers">
    <c:param name="box" value="${isTradeReceiver ? 'received' : 'sent'}"/>
</c:url>
<section class="trade-page" aria-labelledby="trade-title">
    <a class="fliq-button trade-back" href="<c:out value='${offersUrl}'/>">← 제안함</a>
    <header class="trade-heading trade-heading--status">
        <div>
            <h1 id="trade-title">물물교환 제안 상세</h1>
        </div>
        <span class="trade-status" data-status="<c:out value='${offer.to_status}'/>">
            <c:out value="${offer.status_label}"/>
        </span>
    </header>

    <div class="trade-comparison">
        <c:forEach var="side" begin="0" end="1">
            <c:set value="${side eq 0}" var="giving"/>
            <c:set value="${giving eq isTradeReceiver}" var="isTarget"/>
            <c:set value="${isTarget ? offer.target_image : offer.offered_image}" var="photoUrl"/>

            <c:if test="${not empty photoUrl and not fn:startsWith(photoUrl, 'https://')}">
                <c:url value="${photoUrl}" var="photoUrl"/>
            </c:if>

            <article class="trade-panel trade-item trade-item--with-thumb ${giving ? '' : 'trade-item--receive'}">
                <div class="trade-item__summary">
                    <h2 class="trade-label">${giving ? '내가 줄 상품' : '내가 받을 상품'}</h2>
                    <p class="trade-item__title">
                        <c:out value="${isTarget ? offer.target_title : offer.offered_title}"/>
                    </p>
                    <p class="trade-muted">
                        <fmt:formatNumber value="${isTarget ? offer.target_price : offer.offered_price}"
                                          pattern="#,##0"/>원
                    </p>
                </div>

                <div class="trade-thumb">
                    <c:choose>
                        <c:when test="${empty photoUrl}">사진 없음</c:when>
                        <c:otherwise>
                            <img src="${photoUrl}" alt="">
                        </c:otherwise>
                    </c:choose>
                </div>
            </article>
        </c:forEach>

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
                                onclick="return confirm('교환을 수락하시겠습니다?');">수락
                        </button>
                        <button class="fliq-button" type="submit" name="action" value="reject"
                                onclick="return confirm('교환을 거절하시겠습니다?');">거절
                        </button>
                    </c:when>
                    <c:otherwise>
                        <button class="fliq-button trade-button--danger" type="submit" name="action" value="withdraw"
                                onclick="return confirm('교환을 철회하시겠습니다?');">철회
                        </button>
                    </c:otherwise>
                </c:choose>
            </form>
        </div>
    </c:if>
</section>