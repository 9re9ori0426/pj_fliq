<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>

<section>
    <h1>교환 신청 확인</h1>

    <h2>내가 줄 상품</h2>
    <p><c:out value="${offeredProduct.p_title}"/> </p>

    <h2>내가 받을 상품</h2>
    <p><c:out value="${targetProduct.p_title}"/> </p>

    <a href="trade?targetProductId=${targetProduct.p_id}">다시 선택</a>
    <a href="">교환 신청</a>
</section>