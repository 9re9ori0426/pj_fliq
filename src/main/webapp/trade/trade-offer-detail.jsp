<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>

<section>
    <h1>물물교환 상세</h1>
    <p>교환상태 : ${offer.status_label}</p>

    <h2>내가 줄 상품</h2>
    <p><c:out value="${isTradeReceiver ? offer.target_title : offer.offered_title}"/> </p>

    <h2>내가 받을 상품</h2>
    <p><c:out value="${isTradeReceiver ? offer.offered_title : offer.target_title}"/> </p>

    <c:if test="${offer.to_status eq 'PENDING'}">
        <form action="trade-offers" method="post">
            <input type="hidden" value="${offer.to_id}" name="offerId">
            <c:choose>
                <c:when test="${isTradeReceiver}">
                    <button type="submit" name="action" value="accept" disabled>수락</button>
                    <button type="submit" name="action" value="reject" disabled>거절</button>
                </c:when>
                <c:otherwise>
                    <button type="submit" name="action" value="withdraw" disabled>수락</button>
                </c:otherwise>
            </c:choose>
        </form>
    </c:if>

    <a href="trade-offers">물물교환 제안함</a>
</section>