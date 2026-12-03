<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<html>
<head>
    <title> - Chat Messages - </title>
    <link rel="stylesheet" href="chat/chatMessages.css">
    <%-- 페이지별 레이아웃을 읽은 뒤 FLIQ 공통 색상과 버튼 스타일을 적용한다. --%>
    <link rel="stylesheet" href="/css/fliq-theme.css">
</head>
<body>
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

    <button onclick="location.href='product-detail?productId=${room.cr_product_id}'">상품 보기</button>
    <button onclick="location.href='chatRoom'">채팅방 목록</button>
</div>

<c:if test="${empty messages}">
    <p>아직 메시지가 없습니다.</p>
</c:if>

<ul class="chat-history">
    <c:forEach items="${messages}" var="message">
        <c:set value="${message.cm_sender_id eq sessionScope.user.u_id}" var="mine"/>

        <li class="${mine ? 'message-mine' : 'message-other'}">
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

<label for="chatText">메시지</label>
<input type="text" id="chatText">
<button>전송</button>
</body>
</html>
