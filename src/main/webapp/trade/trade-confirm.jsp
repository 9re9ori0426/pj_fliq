<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>

<%-- 다시 선택할 때도 처음 고른 상대 상품 번호를 유지한다. --%>
<c:url var="selectTradeUrl" value="/trade">
    <c:param name="targetProductId" value="${targetProduct.p_id}"/>
</c:url>

<section class="trade-page" aria-labelledby="trade-title">
    <ol class="trade-steps" aria-label="교환 제안 단계">
        <li class="trade-steps__complete"><span>1</span> 상품 선택</li>
        <li aria-current="step"><span>2</span> 제안 확인</li>
    </ol>
    <header class="trade-heading">
        <h1 id="trade-title">보낼 교환 제안을 확인하세요</h1>
        <p>내가 줄 상품과 받을 상품이 맞는지 확인한 뒤 제안을 보내세요.</p>
    </header>

    <div class="trade-comparison">
        <%-- 두 칸에 같은 카드 구조를 쓰고, 내 상품과 상대 상품의 순서를 유지한다. --%>
        <c:forEach var="position" begin="0" end="1">
            <c:set var="product" value="${position eq 0 ? offeredProduct : targetProduct}"/>
            <article class="trade-panel trade-item ${position eq 1 ? 'trade-item--receive' : ''}">
                <h2 class="trade-label">${position eq 0 ? '내가 줄 상품' : '내가 받을 상품'}</h2>
                <div class="trade-photo">
                    <c:choose>
                        <c:when test="${empty product.pi_storage}">
                            <span>사진 없음</span>
                        </c:when>
                        <c:otherwise>
                            <img src="<c:out value='${product.pi_storage}'/>" alt="" loading="lazy">
                        </c:otherwise>
                    </c:choose>
                </div>
                <h3><c:out value="${product.p_title}"/></h3>
                <p class="trade-muted">등록가 <fmt:formatNumber value="${product.p_sale_price}" pattern="#,##0"/>원</p>
            </article>
        </c:forEach>
        <span class="trade-swap" aria-hidden="true">⇄</span>
    </div>

    <div class="trade-actions">
        <a class="fliq-button" href="<c:out value='${selectTradeUrl}'/>">상품 다시 선택</a>
        <form action="<c:url value='/trade'/>" method="post">
            <input type="hidden" value="${targetProduct.p_id}" name="targetProductId">
            <input type="hidden" value="${offeredProduct.p_id}" name="offeredProductId">
            <button class="fliq-button fliq-button--primary" type="submit">교환 제안 보내기</button>
        </form>
    </div>
</section>