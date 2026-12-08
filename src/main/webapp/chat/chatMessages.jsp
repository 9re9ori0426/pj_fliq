<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<html>
<head>
    <title> - Chat Messages - </title>
    <script src="${pageContext.request.contextPath}/chat/chatRoom.js" defer></script>
    <link rel="stylesheet" href="chat/chatMessages.css">
</head>
<body>
<%-- 상품 정보 표시 --%>
<div class="chat-product">
    <c:choose>
        <c:when test="${not empty room.pi_storage}">
            <img src="<c:out value='${room.pi_storage}' />" alt="상품 대표 이미지">
        </c:when>
        <c:otherwise>사진 없음</c:otherwise>
    </c:choose>

    <h1><c:out value="${room.p_title}"/></h1>

    <p>
        <c:if test="${not empty room.display_price}">
            ${room.price_label}
            <fmt:formatNumber value="${room.display_price}" pattern="#,##0"/>원
        </c:if>
        ${room.p_sale_status}
    </p>

    <c:set var="productPath" value="${room.p_sale_type eq 'AUCTION' ? 'auction-detail' : 'product-detail'}"/>
    <c:url var="productUrl" value="${productPath}">
        <c:param name="productId" value="${room.cr_product_id}"/>
    </c:url>
    <button onclick="location.href='${productUrl}'">상품 보기</button>
    <button onclick="location.href='chatRoom'">채팅방 목록</button>
</div>

<%-- 메시지 없을 때만 표시 --%>
<c:if test="${empty messages}">
    <p class="chat-empty">아직 메시지가 없습니다.</p>
</c:if>

<%-- 채팅 기록 표시 --%>
<%-- dataset userId랑 socketPath 넘김 --%>
<ul class="chat-history" data-user-id="${sessionScope.user.u_id}"
    data-socket-path="${pageContext.request.contextPath}/ws/chat/${room.cr_id}">
    <c:forEach items="${messages}" var="message">
        <c:set value="${message.cm_sender_id eq sessionScope.user.u_id}" var="mine"/>

        <%-- dataset 메시지 id 넘김 --%>
        <li class="${mine ? 'message-mine' : 'message-other'}" data-message-id="${message.cm_id}">
            <c:if test="${not mine}">
                <small class="message-nickname">${message.sender_nickname}</small>
            </c:if>

            <div class="message-line">
                <span class="message-bubble">
                    <c:out value="${message.cm_text_body}"/>
                </span>
                <time class="message-time">${message.sent_at}</time>
            </div>
        </li>
    </c:forEach>
</ul>
<%-- 메시지 입력 및 전송 --%>
<form class="chat-compose" action="chatMessage" method="post">
    <input type="hidden" name="roomId" value="${room.cr_id}"/>
    <label>메시지</label>
    <input type="text" name="textBody" required>
    <button type="submit">전송</button>
</form>
</body>