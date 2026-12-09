<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>

<section>
    <h1>교환 상품 선택</h1>

    <c:choose>
        <c:when test="${empty tradableProducts}">
            <p>교환에 사용할 수 있는 상품이 없습니다.</p>
        </c:when>
        <c:otherwise>
            <form action="trade">
                <input type="hidden" value="${targetProduct.p_id}" name="targetProductId">

                <ul>
                    <c:forEach items="${tradableProducts}" var="item">
                        <li>
                            <c:choose>
                                <c:when test="${empty item.pi_storage}">
                                    <span>사진 없음</span>
                                </c:when>
                                <c:otherwise>
                                    <img src="${item.pi_storage}" alt="">
                                </c:otherwise>
                            </c:choose>

                            <div>
                                <strong><c:out value="${item.p_title}"/> </strong>
                                <span><fmt:formatNumber value="${item.p_sale_price}" pattern="#,##0"/>원 </span>
                            </div>

                            <button type="submit" value="${item.p_id}" name="offeredProductId">선택하기</button>
                        </li>
                    </c:forEach>
                </ul>
            </form>
        </c:otherwise>
    </c:choose>
</section>