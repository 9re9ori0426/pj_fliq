<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html lang="ko">
<head>
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>FLIQ</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/home.css?ui=3">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/product-list.css?ui=4">
    <%-- 페이지별 레이아웃을 읽은 뒤 FLIQ 공통 색상과 버튼 스타일을 적용한다. --%>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/fliq-theme.css">
</head>
<body>
<div class="fliq-page">
    <header class="fliq-header">
        <a id="home" class="fliq-logo" href="home" aria-label="FLIQ 홈">FLIQ</a>

        <form class="fliq-search" action="product-search">
            <label class="fliq-visually-hidden" for="keyword">상품명 또는 설명 검색</label>

                        <%-- 검색 결과에서도 입력한 검색어를 보여 준다. --%>
            <input id="keyword" type="text" name="keyword"
                   placeholder="상품명 또는 설명 검색"
                   value="<c:out value='${keyword}'/>">

            <button id="search" class="fliq-button fliq-button--primary">검색</button>
        </form>

        <nav class="fliq-account" aria-label="회원 메뉴">
            <c:choose>
                <c:when test="${not empty sessionScope.user}">
                    <span><c:out value="${sessionScope.user.u_nickname}"/>님</span>
                    <a class="fliq-button" href="chatRoom">채팅방</a>
                    <a class="fliq-button fliq-button--primary" href="product-register">상품 등록</a>
                    <a class="fliq-button" href="${pageContext.request.contextPath}/my-products">
                        내 상품 관리
                    </a>

                    <%-- 로그인 컨트롤러에 로그아웃 요청을 보낸다. --%>
                    <form action="login" method="post">
                        <button class="fliq-button" name="action" value="logout">로그아웃</button>
                    </form>
                </c:when>
                <c:otherwise>
                    <a id="login" class="fliq-button" href="login">로그인</a>
                    <a id="signup" class="fliq-button" href="sign-up">회원가입</a>
                </c:otherwise>
            </c:choose>
        </nav>
    </header>

    <main class="fliq-main">
        <%-- 홈에서만 소개 배너 영역을 그린다. --%>
        <c:if test="${empty keyword and empty content and not saleOnly and not requestScope.myProducts}">
            <section class="fliq-hero" aria-labelledby="hero-title">
                <h1 id="hero-title">사고 · 입찰하고 · 바꾸다</h1>
                <p>일반판매, 경매, 교환 상품을 둘러보세요.</p>
            </section>
        </c:if>
            <%-- 전체, 일반판매, 경매를 auction과 bid에서는 숨김처리(이버튼이 필요가없음) --%>
            <c:if test="${empty content or content eq 'auction/auction.jsp'}">
        <nav class="fliq-filters" aria-label="판매 방식">
            <a id="filter-all" class="fliq-button" href="home#product-list"
               aria-current="${empty content and not saleOnly and empty keyword and not requestScope.myProducts}">
                전체
            </a>
            <a id="filter-sale" class="fliq-button fliq-filter-sale" href="sell#product-list"
               aria-current="${saleOnly eq true}">일반판매</a>
            <a id="filter-auction" class="fliq-button fliq-filter-auction" href="auction"
               aria-current="${not empty content}">경매</a>
        </nav>
            </c:if>
            <c:if test="${requestScope.myProducts}">
                <nav class="fliq-filters" aria-label="내 상품 관리">
                    <a class="fliq-button" href="<c:url value='/my-products'/>"
                       aria-current="${not requestScope.purchaseList}">등록 상품</a>
                    <a class="fliq-button" href="<c:url value='/my-products?tab=purchases'/>"
                       aria-current="${requestScope.purchaseList}">구매 목록</a>
                </nav>
            </c:if>

            <c:choose>
                <%-- 내 상품 관리에서 구매 목록 탭을 선택하면 구매 내역을 표시한다. --%>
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
    <footer class="fliq-footer">
        <div class="fliq-footer__inner">
            <section class="fliq-footer__brand" aria-label="FLIQ 소개">
                <a class="fliq-footer__logo" href="<c:url value='/home'/>">FLIQ</a>
                <p>중고 상품을 사고, 팔고, 교환하는 곳</p>
            </section>

            <nav class="fliq-footer__group" aria-labelledby="footer-market-title">
                <h2 id="footer-market-title">상품 둘러보기</h2>
                <ul>
                    <li><a href="<c:url value='/home'/>#product-list">전체 상품</a></li>
                    <li><a href="<c:url value='/sell'/>#product-list">일반판매</a></li>
                    <li><a href="<c:url value='/auction'/>">경매</a></li>
                </ul>
            </nav>

            <nav class="fliq-footer__group" aria-labelledby="footer-account-title">
                <h2 id="footer-account-title">내 거래</h2>
                <ul>
                    <li><a href="<c:url value='/my-products'/>">등록 상품 관리</a></li>
                    <li><a href="<c:url value='/my-products?tab=purchases'/>">구매 목록</a></li>
                </ul>
            </nav>
        </div>

        <div class="fliq-footer__bottom">
            <small>© FLIQ</small>
            <button type="button" id="doom-open" class="fliq-footer__secret"
                    aria-label="DOOM 게임 열기" aria-haspopup="dialog"
                    aria-controls="doom-dialog">···</button>
        </div>
    </footer>
</div>

<%-- 상품 카드가 만들어진 뒤 등장 효과를 연결한다. --%>
<script defer src="${pageContext.request.contextPath}/js/product-card-motion.js?ui=2"></script>
<%-- 경매 카운트다운 유저에게 보여주는 로직 --%>
<script defer src="${pageContext.request.contextPath}/js/auction-countdown.js"></script>
<dialog id="doom-dialog" class="doom-dialog" aria-labelledby="doom-title">
    <div class="doom-dialog__bar">
        <h2 id="doom-title">DOOM</h2>

        <form method="dialog">
            <button type="submit" autofocus>닫기</button>
        </form>
    </div>

    <iframe id="doom-player" class="doom-dialog__player"
            title="DOOM 게임 화면"
            sandbox="allow-scripts allow-same-origin allow-pointer-lock"
            referrerpolicy="no-referrer" allowfullscreen></iframe>

    <p class="doom-dialog__help">
        게임 화면에서 Play Solo를 누르세요.
        <a id="doom-link" href="https://silentspacemarine.com/"
           target="_blank" rel="noopener noreferrer">새 탭에서 열기</a>
    </p>
</dialog>

<script defer src="${pageContext.request.contextPath}/js/doom-easter-egg.js"></script>
</body>
</html>