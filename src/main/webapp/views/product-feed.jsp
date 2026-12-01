<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>

<section id="product-list" class="fliq-product-list" aria-labelledby="product-list-title">
    <h2 id="product-list-title" class="fliq-section-title">
        <c:choose>
            <c:when test="${requestScope.myProducts}">내 상품 관리</c:when>
            <c:when test="${not empty keyword}">
                ‘<c:out value="${keyword}"/>’ 검색 결과 <c:out value="${resultCount}"/>건
            </c:when>
            <c:when test="${saleOnly}">일반판매 상품</c:when>
            <c:otherwise>최근 등록 상품</c:otherwise>
        </c:choose>
    </h2>

    <div class="fliq-product-grid fliq-product-grid--feed">
        <c:forEach var="product" items="${products}">
            <article class="fliq-card">
                    <%-- 내 상품 관리에서 판매 중인 일반판매 상품에만 메뉴를 표시한다. --%>
                <c:if test="${requestScope.myProducts and product.p_sale_type eq 'SALE'
                              and product.p_sale_status eq 'AVAILABLE'}">
                    <c:url var="editUrl" value="/my-products">
                        <c:param name="productId" value="${product.p_id}"/>
                    </c:url>
                    <c:url var="manageUrl" value="/my-products"/>

                    <%-- 세로 점을 누르면 브라우저가 메뉴를 펼친다. --%>
                    <details class="product-menu">
                        <summary aria-label="상품 관리 메뉴">⋮</summary>
                        <div class="product-menu__items">
                            <a href="${editUrl}">상품 수정</a>
                            <form method="post" action="${manageUrl}">
                                <input type="hidden" name="productId" value="${product.p_id}">
                                <input type="hidden" name="token" value="${sessionScope.productManageToken}">

                                    <%-- 확인 창에서 취소하면 삭제 폼을 보내지 않는다. --%>
                                <button type="submit" name="action" value="delete"
                                        onclick="return confirm('이 상품을 삭제할까요?');">삭제</button>
                            </form>
                        </div>
                    </details>
                </c:if>

                <div class="fliq-card__thumbnail">
                    <%-- 경매태그일경우에만 hover시 화면 어두워지게끔 if문으로 분기를 나눔 --%>
                    <c:if test="${product.p_sale_type eq 'AUCTION' and not empty product.a_end_at_text}">
                        <span class="auction-hover">
                            종료까지 <b class="auction-time" data-end-at="${product.a_end_at_text}"></b>
                        </span>
                    </c:if>
                    <c:choose>
                        <c:when test="${not empty product.pi_storage}">
                            <%-- 이전 사진 경로에는 웹앱 경로를 붙인다. --%>
                            <c:choose>
                                <c:when test="${fn:startsWith(product.pi_storage, 'https://')}">
                                    <c:set var="productImageUrl" value="${product.pi_storage}"/>
                                </c:when>
                                <c:otherwise>
                                    <c:url var="productImageUrl" value="/${product.pi_storage}"/>
                                </c:otherwise>
                            </c:choose>

                            <img class="fliq-card__image" loading="lazy"
                                 src="<c:out value='${productImageUrl}'/>"
                                 alt="<c:out value='${product.p_title}'/>">
                        </c:when>
                        <c:otherwise><span>사진 없음</span></c:otherwise>
                    </c:choose>
                </div>

                <div class="fliq-card__body">
                    <h3 class="fliq-card__title">
                        <c:if test="${product.p_sale_type eq 'SALE'}">
                            <c:url var="detailUrl" value="/product-detail">
                                <c:param name="productId" value="${product.p_id}"/>
                            </c:url>

                            <a class="fliq-card__detail-link" href="${detailUrl}">
                                <c:out value="${product.p_title}"/>
                            </a>
                        </c:if>
                        <%-- 경매상품 클릭하면 경매로 넘어가지게 if문으로 분기처리 --%>
                        <c:if test="${product.p_sale_type eq 'AUCTION'}">
                            <%-- 해당상품의 id를 넘겨서 클릭시 그 해당상품의 detail페이지로 이동 --%>
                            <c:url var="auctionDetailUrl" value="/auction-detail">
                                <c:param name="productId" value="${product.p_id}"/>
                            </c:url>

                            <a class="fliq-card__detail-link" href="${auctionDetailUrl}">
                                <c:out value="${product.p_title}"/>
                            </a>
                        </c:if>
                    </h3>

                    <c:choose>
                        <c:when test="${product.p_sale_type eq 'SALE'}">
                            <p class="fliq-card__price">
                                <fmt:formatNumber value="${product.p_sale_price}" pattern="#,##0"/>원
                            </p>
                        </c:when>
                        <c:otherwise><p class="fliq-card__type">경매</p></c:otherwise>
                    </c:choose>
                </div>
            </article>
        </c:forEach>

        <c:if test="${empty products}">
            <p class="fliq-product-list__empty">
                <c:choose>
                    <c:when test="${requestScope.myProducts}">아직 등록한 상품이 없습니다.</c:when>
                    <c:when test="${not empty keyword}">검색 결과가 없습니다.</c:when>
                    <c:when test="${saleOnly}">등록된 일반판매 상품이 없습니다.</c:when>
                    <c:otherwise>등록된 상품이 없습니다.</c:otherwise>
                </c:choose>
            </p>
        </c:if>
    </div>
</section>
