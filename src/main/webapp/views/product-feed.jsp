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
                    <%-- 내 상품 관리에서 판매 중인 일반 상품의 기존 관리 메뉴를 표시한다. --%>
                <c:set var="canManageSale" value="${requestScope.myProducts
                        and product.p_sale_type eq 'SALE' and product.p_sale_status eq 'AVAILABLE'}"/>
                    <%-- 내 경매가 진행 중이고 입찰 기록이 없을 때 삭제 메뉴를 표시한다. --%>
                <c:set var="canDeleteAuction" value="${requestScope.myProducts
                        and product.p_sale_type eq 'AUCTION' and product.a_open eq 'Y'
                        and product.a_bid_count eq 0}"/>
                    <%-- 일반 상품 관리와 경매 삭제가 같은 점 세 개 메뉴를 사용한다. --%>
                <c:if test="${canManageSale or canDeleteAuction}">
                    <c:url var="manageUrl" value="/my-products"/>

                    <%-- 세로 점을 누르면 브라우저가 메뉴를 펼친다. --%>
                    <details class="product-menu">
                        <summary aria-label="상품 관리 메뉴">⋮</summary>
                        <div class="product-menu__items">
                                <%-- 상품 수정 링크는 기존 일반판매 상품 관리에 사용한다. --%>
                            <c:if test="${canManageSale}">
                                <c:url var="editUrl" value="/my-products">
                                    <c:param name="productId" value="${product.p_id}"/>
                                </c:url>
                                <a href="${editUrl}">상품 수정</a>
                            </c:if>
                            <form method="post" action="${manageUrl}">
                                <input type="hidden" name="productId" value="${product.p_id}">
                                <input type="hidden" name="token" value="${sessionScope.productManageToken}">

                                    <%-- 확인 창에서 취소하면 삭제 폼을 보내지 않는다. --%>
                                    <%-- 같은 삭제 폼에서 상품 종류에 맞는 삭제 요청을 보낸다. --%>
                                <button type="submit" name="action"
                                        value="${canDeleteAuction ? 'deleteAuction' : 'delete'}"
                                        onclick="return confirm('이 상품을 삭제할까요?');">삭제
                                </button>
                            </form>
                        </div>
                    </details>
                </c:if>

                <div class="fliq-card__thumbnail">
                        <%-- 입찰 가능한 경매 카드에 남은 시간을 표시한다. --%>
                    <c:if test="${product.a_open eq 'Y' and not empty product.a_end_at_text}">
                        <span class="auction-hover">
                            남은 시간
                            <b class="auction-time" data-end-at="${product.a_end_at_text}"></b>
                        </span>
                    </c:if>

                    <c:choose>
                        <c:when test="${not empty product.pi_storage}">
                            <%-- Cloudinary 사진은 DB에 저장된 HTTPS 주소를 그대로 사용한다. --%>
                            <c:choose>
                                <c:when test="${fn:startsWith(product.pi_storage, 'https://')}">
                                    <c:set var="productImageUrl" value="${product.pi_storage}"/>
                                </c:when>
                                <c:otherwise>
                                    <%-- 프로젝트 안에 저장한 사진은 앱 경로를 붙여 찾는다. --%>
                                    <c:url var="productImageUrl" value="/${product.pi_storage}"/>
                                </c:otherwise>
                            </c:choose>

                            <img class="fliq-card__image"
                                 loading="lazy"
                                 src="<c:out value='${productImageUrl}'/>"
                                 alt="<c:out value='${product.p_title}'/>">
                        </c:when>
                        <c:otherwise>
                            <span>사진 없음</span>
                        </c:otherwise>
                    </c:choose>

                </div>

                <div class="fliq-card__body">
                    <div class="fliq-card__labels">
                        <c:choose>
                            <c:when test="${product.p_sale_type eq 'SALE'}">
                                <span class="product-label">일반판매</span>
                            </c:when>
                            <c:when test="${product.p_sale_type eq 'AUCTION'}">
                                <span class="product-label product-label--auction">경매</span>
                            </c:when>
                        </c:choose>

                            <%-- 판매자가 교환을 허용한 일반판매 상품에만 표시한다. --%>
                        <c:if test="${product.p_sale_type eq 'SALE' and product.p_trade_ok eq 'Y'}">
                            <span class="product-label product-label--trade">교환 허용</span>
                        </c:if>
                    </div>
                    <h3 class="fliq-card__title">
                            <%-- 삭제 이력에는 상품명을 표시하고, 상세 조회가 가능한 상품은 종류별 화면에 연결한다. --%>
                        <c:choose>
                            <c:when test="${product.p_sale_status eq 'DELETED'}">
                                <c:out value="${product.p_title}"/>
                            </c:when>
                            <c:otherwise>
                                <c:url var="detailUrl"
                                       value="${product.p_sale_type eq 'AUCTION' ? '/auction-detail' : '/product-detail'}">
                                    <c:param name="productId" value="${product.p_id}"/>
                                </c:url>
                                <a class="fliq-card__detail-link" href="${detailUrl}">
                                    <c:out value="${product.p_title}"/>
                                </a>
                            </c:otherwise>
                        </c:choose>
                    </h3>

                    <div class="fliq-card__summary">
                        <c:choose>
                            <c:when test="${product.p_sale_type eq 'SALE'}">
                                <p class="fliq-card__price">
                                    <fmt:formatNumber value="${product.p_sale_price}" pattern="#,##0"/>원
                                </p>

                                <span class="fliq-card__status">
                                    <c:choose>
                                        <c:when test="${product.p_sale_status eq 'AVAILABLE'}">판매중</c:when>
                                        <c:when test="${product.p_sale_status eq 'RESERVED'}">예약중</c:when>
                                        <c:when test="${product.p_sale_status eq 'SOLD'}">판매완료</c:when>
                                        <c:when test="${product.p_sale_status eq 'TRADED'}">교환완료</c:when>
                                        <c:when test="${product.p_sale_status eq 'ENDED'}">판매종료</c:when>
                                        <%-- 내 상품 관리에 포함된 일반판매 삭제 이력을 구분한다. --%>
                                        <c:when test="${product.p_sale_status eq 'DELETED'}">삭제</c:when>
                                    </c:choose>
                                </span>
                            </c:when>

                            <%-- 시작가가 조회된 경매에 가격과 입찰 정보를 표시한다. --%>
                            <c:when test="${product.p_sale_type eq 'AUCTION' and not empty product.a_start_price}">
                                <p class="fliq-card__price">
                                    ${not empty product.a_highest_bid ? '현재 최고가' : '시작가'}
                                    <fmt:formatNumber
                                            value="${not empty product.a_highest_bid ? product.a_highest_bid : product.a_start_price}"
                                            pattern="#,##0"/>원
                                </p>

                                <span class="fliq-card__status">
                                    <%-- 삭제·낙찰·무입찰 등 경매 결과와 현재 입찰 가능한 상태를 구분한다. --%>
                                    <c:choose>
                                        <c:when test="${product.p_sale_status eq 'DELETED'}">삭제</c:when>
                                        <c:when test="${product.a_status eq 'WON'}">낙찰</c:when>
                                        <c:when test="${product.a_status eq 'NO_BIDS'}">입찰 없음</c:when>
                                        <c:when test="${product.a_status eq 'CANCELLED'}">취소</c:when>
                                        <c:when test="${product.a_status eq 'TRADE_CLOSED'}">교환 종료</c:when>
                                        <c:when test="${product.a_open eq 'Y'}">
                                            입찰 가능 · 입찰 <c:out value="${product.a_bid_count}"/>건
                                        </c:when>
                                        <c:otherwise>마감</c:otherwise>
                                    </c:choose>
                                </span>
                            </c:when>
                        </c:choose>
                    </div>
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
