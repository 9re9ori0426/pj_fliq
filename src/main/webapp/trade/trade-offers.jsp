<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>

<section>
    <h1>물물교환 제안함</h1>

    <nav>
        <%-- 받은/보낸 제안 버튼 --%>
        <button class="fliq-button fliq-button--primary" id="receivedTab" type="button"
                aria-controls="receivedPanel" aria-pressed="true">받은 제안</button>
        <button class="fliq-button" id="sentTab" type="button"
                aria-controls="sentPanel" aria-pressed="false">보낸 제안</button>
    </nav>

    <%-- 받은 제안 영역 --%>
    <section id="receivedPanel" aria-labelledby="receivedTab">
        <c:if test="${empty receivedOffers}">
            <p>받은 제안이 없습니다.</p>
        </c:if>
        <ul>
            <c:forEach items="${receivedOffers}" var="item">
                <li>
                    <a href="trade-offers?offerId=${item.to_id}">
                        <c:out value="${item.sender_nickname}"/>님의 제안
                        . <c:out value="${item.offered_title}"/> ↔ <c:out value="${item.target_title}"/>
                        . <c:out value="${item.status_label}"/>
                    </a>
                </li>
            </c:forEach>
        </ul>
    </section>

    <%-- 보낸 제안 영역 --%>
    <section id="sentPanel" aria-labelledby="sentTab" hidden>
        <c:if test="${empty sentOffers}">
            <p>보낸 제안이 없습니다.</p>
        </c:if>
        <ul>
            <c:forEach items="${sentOffers}" var="item">
                <li>
                    <a href="trade-offers?offerId=${item.to_id}">
                        <c:out value="${item.receiver_nickname}"/>님에게 보낸 제안
                        . <c:out value="${item.target_title}"/> ↔ <c:out value="${item.offered_title}"/>
                        . <c:out value="${item.status_label}"/>
                    </a>
                </li>
            </c:forEach>
        </ul>
    </section>
</section>

<script defer src="<c:url value='/trade/trade-offers.js'/> "></script>