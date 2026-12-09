<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html lang="ko">
<head>
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>채팅방 목록</title>
    <link rel="stylesheet" href="<c:url value='/chat/chat-ui.css?ui=1'/>">
</head>
<body class="chat-page">
<main class="chat-shell chat-shell--rooms">
    <nav class="chat-nav" aria-label="채팅 화면 이동">
        <a class="chat-back" href="<c:url value='/home'/>">← FLIQ 홈</a>
    </nav>

    <c:if test="${empty rooms}">
        <div class="chat-list-empty"><p>참여 중인 채팅방이 없습니다.</p>
            <a class="chat-link" href="<c:url value='/home'/>">상품 둘러보기</a>
        </div>
    </c:if>

    <ul class="chat-room-list">
        <c:forEach var="room" items="${rooms}">
            <c:url var="roomUrl" value="/chatMessage">
                <c:param name="roomId" value="${room.cr_id}"/>
            </c:url>
            <li>
                <a class="chat-room-card" href="<c:out value='${roomUrl}'/>">
                    <c:choose>
                        <c:when test="${not empty room.pi_storage}">
                            <img class="chat-thumb" src="<c:out value='${room.pi_storage}'/>" alt="">
                        </c:when>
                        <c:otherwise><span class="chat-thumb chat-thumb--empty">사진 없음</span></c:otherwise>
                    </c:choose>
                    <span class="chat-room-card__info">
                        <strong><c:out value="${room.p_title}"/></strong>
                        <span class="chat-room-card__price">
                            <c:choose>
                                <c:when test="${not empty room.display_price}">
                                    <c:out value="${room.price_label}"/>
                                    <fmt:formatNumber value="${room.display_price}" pattern="#,###"/>원
                                </c:when>
                                <c:otherwise>가격 정보 없음</c:otherwise>
                            </c:choose>
                        </span>
                        <span class="chat-room-card__status">
                            <c:choose>
                                <c:when test="${room.p_sale_status eq 'AVAILABLE'}">판매 중</c:when>
                                <c:when test="${room.p_sale_status eq 'RESERVED'}">예약 중</c:when>
                                <c:when test="${room.p_sale_status eq 'SOLD'}">판매 완료</c:when>
                                <c:when test="${room.p_sale_status eq 'TRADED'}">교환 완료</c:when>
                                <c:when test="${room.p_sale_status eq 'ENDED'}">거래 종료</c:when>
                                <c:when test="${room.p_sale_status eq 'DELETED'}">삭제됨</c:when>
                                <c:otherwise><c:out value="${room.p_sale_status}"/></c:otherwise>
                            </c:choose>
                        </span>
                    </span>
                    <div class="chat-room-card__actions">
                        <span class="chat-room-card__nickname">
                            <c:out value="${room.opponent_nickname}"/>
                        </span>
                        <span class="chat-room-card__open">대화 열기 <span aria-hidden="true">→</span></span>
                    </div>
                </a>
            </li>
        </c:forEach>
    </ul>
</main>
</body>
</html>