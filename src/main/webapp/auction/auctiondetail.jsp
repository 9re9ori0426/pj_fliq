<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>

<link rel="stylesheet" href="css/auction.css">
<c:choose>
<%--  경매상품이없을때 띄우는 로직  --%>
    <c:when test="${empty auction}">
        <p>경매 상품을 찾을 수 없습니다.</p>
    </c:when>
    <c:otherwise>
        <%-- 클릭한 그 상품 한건을 표시해주게끔 띄워주기 --%>
        <h2 class="fliq-section-title"><c:out value="${auction.p_title}"/></h2>
        <p><c:out value="${auction.p_description}"/></p>
        <p>시작가 <fmt:formatNumber value="${auction.a_start_price}" pattern="#,##0"/>원</p>
        <p>현재가 <fmt:formatNumber value="${auction.a_current_price}" pattern="#,##0"/>원</p>
        <p>유효 입찰 ${auction.a_bid_count}건</p>

        <%-- user가 입력한 입찰금액을 우선 js에 넘겨서 판단 --%>
        <label for="bidAmount">입찰 금액</label>
        <input id="bidAmount" type="text" inputmode="numeric"
               data-current-price="${auction.a_current_price}">원
        <button id="bidButton" type="button">입찰 확인</button>
        <p id="bidMessage" role="status"></p>

        <%-- 최소 입찰금액이 현재경매금액 +1000원이상이 아니라면
        jsp자체에서 user가 입력한금액을 못넘기게 막아주는로직 --%>
        <script>
            const input = document.getElementById("bidAmount");
            const message = document.getElementById("bidMessage");

            document.getElementById("bidButton").addEventListener("click", function () {
                // 최소 입찰금액 +1000원
                const minBid = Number(input.dataset.currentPrice) + 1000;
                // 1,000원 이런식으로 원단위에 쉼표 붙여주기
                const amount = Number(input.value.replace(/,/g, "").trim());
                // 경고 메시지를 통해 user에게 최소입찰금액이 얼만지 알려주게해주는로직
                if (!Number.isInteger(amount) || amount < minBid) {
                    message.textContent =
                        "최소 입찰금액은 " + minBid.toLocaleString("ko-KR") + "원입니다!";
                    return;
                }

                message.textContent = "입찰 가능한 금액입니다.";
            });
        </script>
    </c:otherwise>
</c:choose>