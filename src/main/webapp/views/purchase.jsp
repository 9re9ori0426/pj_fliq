<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<html>
<head>
    <title>구매확인</title>
</head>
<body>
<h1>구매하기</h1>
<p><c:out value="${product.p_title}"/></p>
<p><fmt:formatNumber value="${product.p_sale_price}" pattern="#,##0"/>원</p>
<p>구매 방식 : 테스트 결제</p>

<form method="post" action="<c:url value='/product-purchase'/>">
    <%--   확인 화면에서 본 상품과 가격을 구매 요청에 전달 --%>
    <input type="hidden" name="productId" value="${product.p_id}"/>
    <input type="hidden" name="price" value="${product.p_sale_price}"/>
    <input type="hidden" name="token" value="${sessionScope.purchaseToken}"/>
        <button type="submit">구매 완료</button>
</form>

</body>
</html>
