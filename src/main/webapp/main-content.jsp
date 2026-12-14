<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>

<main class="fliq-main">
    <%-- 홈 기본 화면에 소개 배너를 표시한다. --%>
    <c:if test="${empty keyword and empty content and not saleOnly and not requestScope.myProducts}">
        <section class="fliq-hero" aria-labelledby="hero-title">
            <h1 id="hero-title">사고 · 입찰하고 · 바꾸다</h1>
            <p>일반판매, 경매, 교환 상품을 둘러보세요.</p>
        </section>
    </c:if>

    <%-- 판매방식 탭 경매, 입찰, 나의 상품페이지에서 숨기기  --%>
        <c:if test="${not requestScope.myProducts and (empty content or content eq '/auction/auction.jsp')}">
        <nav class="fliq-filters" aria-label="판매 방식">
            <a id="filter-all" class="fliq-button"
               href="<c:url value='/home'/>#product-list"
               aria-current="${empty content and not saleOnly and empty keyword and not requestScope.myProducts}">
                전체
            </a>
            <a id="filter-sale" class="fliq-button fliq-filter-sale"
               href="<c:url value='/sell'/>#product-list"
               aria-current="${saleOnly eq true}">
                일반판매
            </a>
            <a id="filter-auction" class="fliq-button fliq-filter-auction"
               href="<c:url value='/auction'/>"
               aria-current="${content eq '/auction/auction.jsp'}">
                경매
            </a>
        </nav>

        <c:if test="${not empty requestScope.categories}">
            <%-- 카테고리를 선택해도 현재 판매 방식 탭으로 요청을 보낸다. --%>
            <c:choose>
                <c:when test="${content eq '/auction/auction.jsp'}">
                    <c:set var="categoryPath" value="/auction"/>
                </c:when>
                <c:when test="${saleOnly}">
                    <c:set var="categoryPath" value="/sell"/>
                </c:when>
                <c:otherwise>
                    <c:set var="categoryPath" value="/home"/>
                </c:otherwise>
            </c:choose>

            <nav class="fliq-categories" aria-label="상품 카테고리">
                <a class="fliq-category"
                   href="<c:url value='${categoryPath}'/>"
                   aria-current="${empty param.categoryId}">
                    전체 카테고리
                </a>

                <c:forEach var="category" items="${requestScope.categories}">
                    <%-- 주소에서 받은 값과 비교할 수 있게 카테고리 번호를 문자열로 담는다. --%>
                    <c:set var="categoryNumber"><c:out value="${category.c_id}"/></c:set>

                    <c:url var="categoryUrl" value="${categoryPath}">
                        <c:param name="categoryId" value="${category.c_id}"/>
                    </c:url>

                    <a class="fliq-category"
                       href="${categoryUrl}"
                       aria-current="${param.categoryId eq categoryNumber}">
                            <%-- 대표 사진의 파일명은 DB의 카테고리 번호와 맞춘다. --%>
                        <span class="fliq-category__photo" aria-hidden="true">
    <%-- 조회한 이미지 주소가 있을 때만 카테고리 사진을 표시한다. --%>
                <c:if test="${not empty category.ci_storage}">
            <img src="<c:out value='${category.ci_storage}'/>"
                 alt="" width="64" height="64" style="object-fit: contain;">
                </c:if>
                        </span>
                        <span><c:out value="${category.c_name}"/></span>
                    </a>
                </c:forEach>
            </nav>
        </c:if>
    </c:if>

    <c:if test="${requestScope.myProducts}">
        <nav class="fliq-filters" aria-label="내 상품 관리">
            <a class="fliq-button" href="<c:url value='/my-products'/>"
               aria-current="${not requestScope.purchaseList}">등록 상품</a>
            <a class="fliq-button" href="<c:url value='/my-products?tab=purchases'/>"
               aria-current="${requestScope.purchaseList}">구매 목록</a>
        </nav>
    </c:if>

    <%-- 요청에 해당하는 JSP를 공통 본문에 불러온다. --%>
    <c:choose>
        <c:when test="${requestScope.purchaseList}">
            <jsp:include page="/views/my-purchase.jsp"/>
        </c:when>
        <c:when test="${not empty content}">
            <jsp:include page="${content}"/>
        </c:when>
        <c:otherwise>
            <jsp:include page="/views/product-feed.jsp"/>
        </c:otherwise>
    </c:choose>
</main>