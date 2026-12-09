<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>

<section>
    <h1>교환 신청 확인</h1>

    <h2>내가 줄 상품</h2>
    <c:choose>
        <c:when test="${empty offeredProduct.pi_storage}">
            <span>사진 없음</span>
        </c:when>
        <c:otherwise>
            <img src="${offeredProduct.pi_storage}" alt="">
        </c:otherwise>
    </c:choose>
    <p><c:out value="${offeredProduct.p_title}"/> </p>
    <span><fmt:formatNumber value="${offeredProduct.p_sale_price}" pattern="#,##0"/>원 </span>

    <h2>내가 받을 상품</h2>
    <c:choose>
        <c:when test="${empty targetProduct.pi_storage}">
            <span>사진 없음</span>
        </c:when>
        <c:otherwise>
            <img src="${targetProduct.pi_storage}" alt="">
        </c:otherwise>
    </c:choose>
    <p><c:out value="${targetProduct.p_title}"/> </p>
    <span><fmt:formatNumber value="${targetProduct.p_sale_price}" pattern="#,##0"/>원 </span>
    <br>
    <button onclick="location.href='trade?targetProductId=${targetProduct.p_id}'">다시 선택</button>
    <form action="trade" method="post">
        <input type="hidden" value="${targetProduct.p_id}" name="targetProductId">
        <input type="hidden" value="${offeredProduct.p_id}" name="offeredProductId">
        <button type="submit">교환 신청</button>
    </form>
</section>