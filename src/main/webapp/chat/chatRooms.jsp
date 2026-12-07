<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html lang="ko">
<head>
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Chat Room</title>
    <link rel="stylesheet" href="chat/chatRooms.css">
</head>
<body>
<h1>${user.u_nickname}'s Chat Rooms</h1>
<hr>

<c:if test="${empty rooms}">
    <p>참여 중인 채팅방이 없습니다.</p>
</c:if>

<ul>
    <c:forEach var="room" items="${rooms}">
        <li>
            <c:choose>
                <c:when test="${not empty room.pi_storage}">
                    <img src="<c:out value='${room.pi_storage}'/>" alt="상품 대표 이미지">
                </c:when>
                <c:otherwise>사진 없음</c:otherwise>
            </c:choose>
            <br>

            <strong><c:out value="${room.p_title}"/></strong>
            <br>

            <c:choose>
                <c:when test="${not empty room.display_price}">
                    <c:out value="${room.price_label}"/> :
                    <fmt:formatNumber value="${room.display_price}" pattern="#,###"/>원 <br>
                </c:when>
                <c:otherwise>가격 정보 없음</c:otherwise>
            </c:choose>

            <span>판매 상태 : ${room.p_sale_status}</span><br>
            <span>채팅방 ${room.cr_id}번</span><br>
            <button onclick="location.href='chatMessage?roomId=${room.cr_id}'">대화 열기</button>
        </li>
    </c:forEach>
</ul>
</body>
