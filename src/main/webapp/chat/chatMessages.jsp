<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html lang="ko">
<head>
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>채팅 · FLIQ</title>
    <script src="${pageContext.request.contextPath}/chat/chatRoom.js" defer></script>
    <link rel="stylesheet" href="<c:url value='/chat/chat-ui.css?ui=1'/>">
</head>
<body class="chat-page">
<main class="chat-shell chat-shell--conversation">
    <nav class="chat-nav" aria-label="채팅 화면 이동">
        <a class="chat-back" href="<c:url value='/chatRoom'/>">← 채팅방 목록</a>
    </nav>
    <section class="chat-product" aria-labelledby="chat-product-title">
        <c:choose>
            <c:when test="${not empty room.pi_storage}">
                <img src="<c:out value='${room.pi_storage}' />" alt="상품 대표 이미지">
            </c:when>
            <c:otherwise><span class="chat-thumb chat-thumb--empty">사진 없음</span></c:otherwise>
        </c:choose>

        <div class="chat-product__info">
            <h1 id="chat-product-title"><c:out value="${room.p_title}"/></h1>
            <p>
                <c:if test="${not empty room.display_price}">
                    ${room.price_label}
                    <fmt:formatNumber value="${room.display_price}" pattern="#,##0"/>원
                </c:if>
                ${room.p_sale_status}
            </p>
        </div>

        <c:set var="productPath" value="${room.p_sale_type eq 'AUCTION' ? 'auction-detail' : 'product-detail'}"/>
        <c:url var="productUrl" value="${productPath}">
            <c:param name="productId" value="${room.cr_product_id}"/>
        </c:url>
        <a class="chat-link" href="<c:out value='${productUrl}'/>">상품 보기</a>
    </section>

    <div class="chat-thread">

        <c:if test="${empty messages}">
            <p class="chat-empty">아직 메시지가 없습니다.</p>
        </c:if>

        <ul class="chat-history" aria-label="메시지 목록" tabindex="0" data-user-id="${sessionScope.user.u_id}"
            data-socket-path="${pageContext.request.contextPath}/ws/chat/${room.cr_id}">
            <c:forEach items="${messages}" var="message">
                <c:set value="${message.cm_sender_id eq sessionScope.user.u_id}" var="mine"/>

                <li class="${mine ? 'message-mine' : 'message-other'}" data-message-id="${message.cm_id}">
                    <c:if test="${not mine}">
                        <small class="message-nickname">${message.sender_nickname}</small>
                    </c:if>

                    <div class="message-line">
                        <span class="message-bubble"><c:out value="${message.cm_text_body}"/></span>
                        <time class="message-time">${message.sent_at}</time>
                    </div>
                </li>
            </c:forEach>
        </ul>
    </div>
    <form class="chat-compose" action="chatMessage" method="post">
        <input type="hidden" name="roomId" value="${room.cr_id}"/>
        <label class="chat-visually-hidden" for="chat-text">메시지</label>
        <input id="chat-text" type="text" name="textBody" placeholder="메시지를 입력하세요" required>
        <button type="submit">전송</button>
    </form>
</main>
</body>
</html>
