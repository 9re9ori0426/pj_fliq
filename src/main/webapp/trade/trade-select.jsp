<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>

<section>
    <h1>교환 상품 선택</h1>
    <p>내가 받을 상품 : <c:out value="${targetProduct.p_title}"/></p>

    <c:choose>
        <c:when test="${empty myProducts}">
            <p>교환에 사용할 수 있는 상품이 없습니다.</p>
        </c:when>
        <c:otherwise>
            <form action="trade">
                <input type="hidden" name="targetProductId">
            </form>
        </c:otherwise>
    </c:choose>
</section>