<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>

<%-- 제안 상세에서 돌아올 때 받은 제안과 보낸 제안 중 같은 목록을 연다. --%>
<c:set var="showSent" value="${param.box eq 'sent'}"/>
<section class="trade-page" aria-labelledby="trade-title">
    <header class="trade-heading">
        <h1 id="trade-title">물물교환 제안함</h1>
        <p>받거나 보낸 제안을 열어 상품과 처리 상태를 확인하세요.</p>
    </header>

    <nav class="trade-tabs" aria-label="교환 제안 목록">
        <button class="fliq-button ${showSent ? '' : 'fliq-button--primary'}" id="receivedTab" type="button"
                aria-controls="receivedPanel" aria-pressed="${not showSent}">받은 제안</button>
        <button class="fliq-button ${showSent ? 'fliq-button--primary' : ''}" id="sentTab" type="button"
                aria-controls="sentPanel" aria-pressed="${showSent}">보낸 제안</button>
    </nav>

    <%-- 두 목록은 같은 구조를 사용한다. 상대 닉네임과 줄 상품·받을 상품의 방향만 바꾼다. --%>
    <c:forEach var="position" begin="0" end="1">
        <c:set var="received" value="${position eq 0}"/>
        <c:set var="offers" value="${received ? receivedOffers : sentOffers}"/>
        <section id="${received ? 'receivedPanel' : 'sentPanel'}"
                 aria-labelledby="${received ? 'receivedTab' : 'sentTab'}"
            ${received eq showSent ? 'hidden' : ''}>
            <c:choose>
                <c:when test="${empty offers}">
                    <div class="trade-panel trade-empty">
                        <strong>${received ? '아직 받은 제안이 없습니다.' : '아직 보낸 제안이 없습니다.'}</strong>
                        <p>${received ? '새로운 교환 제안이 도착하면 여기에 표시됩니다.' : '상품 상세에서 교환 제안을 보낼 수 있습니다.'}</p>
                        <c:if test="${not received}">
                            <a class="fliq-button" href="<c:url value='/home'/>">상품 둘러보기</a>
                        </c:if>
                    </div>
                </c:when>
                <c:otherwise>
                    <ul class="trade-offer-list">
                        <c:forEach items="${offers}" var="item">
                            <c:url var="offerUrl" value="/trade-offers">
                                <c:param name="offerId" value="${item.to_id}"/>
                            </c:url>
                            <li>
                                <a class="trade-offer" href="<c:out value='${offerUrl}'/>">
                                    <div class="trade-offer__head">
                                        <strong><c:out value="${received ? item.sender_nickname : item.receiver_nickname}"/>님</strong>
                                        <span class="trade-status" data-status="<c:out value='${item.to_status}'/>">
                                            <c:out value="${item.status_label}"/>
                                        </span>
                                    </div>
                                    <dl class="trade-offer__products">
                                        <div><dt>내가 줄 상품</dt><dd><c:out value="${received ? item.target_title : item.offered_title}"/></dd></div>
                                        <div><dt>내가 받을 상품</dt><dd><c:out value="${received ? item.offered_title : item.target_title}"/></dd></div>
                                    </dl>
                                    <span class="trade-offer__link">상세 보기 <span aria-hidden="true">›</span></span>
                                </a>
                            </li>
                        </c:forEach>
                    </ul>
                </c:otherwise>
            </c:choose>
        </section>
    </c:forEach>
</section>

<script defer src="<c:url value='/trade/trade-offers.js'/>"></script>