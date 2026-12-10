<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>

<section class="trade-page" aria-labelledby="trade-title">
    <ol class="trade-steps" aria-label="교환 제안 단계">
        <li aria-current="step"><span>1</span> 상품 선택</li>
        <li><span>2</span> 제안 확인</li>
    </ol>
    <header class="trade-heading">
        <h1 id="trade-title">교환에 사용할 내 상품을 선택하세요</h1>
        <p>받고 싶은 상품을 확인한 뒤, 내 상품 중 하나를 골라 주세요.</p>
    </header>

    <aside class="trade-target" aria-label="받고 싶은 상품">
        <div class="trade-thumb">
            <c:choose>
                <c:when test="${empty targetProduct.pi_storage}">
                    <span>사진 없음</span>
                </c:when>
                <c:otherwise>
                    <img src="<c:out value='${targetProduct.pi_storage}'/>" alt="" loading="lazy">
                </c:otherwise>
            </c:choose>
        </div>
        <div class="trade-target__body">
            <span class="trade-label">받고 싶은 상품</span>
            <strong><c:out value="${targetProduct.p_title}"/></strong>
            <span class="trade-muted">등록가 <fmt:formatNumber value="${targetProduct.p_sale_price}" pattern="#,##0"/>원</span>
        </div>
    </aside>

    <section class="trade-panel" aria-labelledby="trade-products-title">
        <h2 id="trade-products-title">교환 가능한 내 상품</h2>
        <c:choose>
            <c:when test="${empty tradableProducts}">
                <div class="trade-empty">
                    <strong>교환에 사용할 수 있는 상품이 없습니다.</strong>
                    <p>교환을 허용한 판매 중 상품을 준비한 뒤 다시 시도해 주세요.</p>
                    <a class="fliq-button fliq-button--primary" href="<c:url value='/my-products'/>">내 상품 관리</a>
                </div>
            </c:when>
            <c:otherwise>
                <form action="<c:url value='/trade'/>" method="get">
                        <%-- 기존 서블릿에 받고 싶은 상품 번호와 선택한 내 상품 번호를 보낸다. --%>
                    <input type="hidden" value="${targetProduct.p_id}" name="targetProductId">
                    <ul class="trade-product-grid">
                        <c:forEach items="${tradableProducts}" var="item">
                            <li class="trade-product">
                                <div class="trade-photo">
                                    <c:choose>
                                        <c:when test="${empty item.pi_storage}">
                                            <span>사진 없음</span>
                                        </c:when>
                                        <c:otherwise>
                                            <img src="<c:out value='${item.pi_storage}'/>" alt="" loading="lazy">
                                        </c:otherwise>
                                    </c:choose>
                                </div>
                                <div class="trade-product__body">
                                    <h3><c:out value="${item.p_title}"/></h3>
                                    <p class="trade-muted">등록가 <fmt:formatNumber value="${item.p_sale_price}" pattern="#,##0"/>원</p>
                                    <button class="fliq-button fliq-button--primary" type="submit"
                                            value="${item.p_id}" name="offeredProductId"
                                            aria-label="<c:out value='${item.p_title}'/> 선택">이 상품 선택</button>
                                </div>
                            </li>
                        </c:forEach>
                    </ul>
                </form>
            </c:otherwise>
        </c:choose>
    </section>
</section>