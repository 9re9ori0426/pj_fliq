<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>

<link rel="stylesheet" href="${pageContext.request.contextPath}/css/auction.css">
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/listing-detail.css?ui=1">

<section class="auction-detail">
    <c:choose>
        <%-- 경매상품이없을때 띄우는 로직 --%>
        <c:when test="${empty auction}">
            <p>경매 상품을 찾을 수 없습니다.</p>
        </c:when>

        <c:otherwise>
            <form action="auction">
                <button>돌아가기</button>
            </form>
            <%-- 클릭한 그 상품 한건을 표시해주게끔 띄워주기 --%>
            <h1><c:out value="${auction.p_title}"/></h1>
            <p class="auction-meta"><c:out value="${auction.c_name}"/></p>

            <div class="auction-panel">
                    <%-- 왼쪽에 대표 이미지와 상품 설명을 배치 --%>
                <div>
                    <div class="auction-photo">
                        <c:choose>
                            <c:when test="${not empty auction.pi_storage}">
                                <c:choose>
                                    <%-- 분기를 나눠서 기본이미지가 뜨게하거나 해당상품 이미지가 뜨게하기 --%>
                                    <c:when test="${fn:startsWith(auction.pi_storage, 'https://')
                                                    or fn:startsWith(auction.pi_storage, 'http://')
                                                    or fn:startsWith(auction.pi_storage, '/')}">
                                        <c:url var="auctionPhotoUrl" value="${auction.pi_storage}"/>
                                    </c:when>
                                    <c:otherwise>
                                        <c:url var="auctionPhotoUrl" value="/${auction.pi_storage}"/>
                                    </c:otherwise>
                                </c:choose>
                                <img src="<c:out value='${auctionPhotoUrl}'/>" alt="대표 이미지">
                            </c:when>
                            <c:otherwise><span>대표 이미지 없음</span></c:otherwise>
                        </c:choose>
                    </div>
                </div>

                    <%-- 오른쪽에 경매 정보와 입찰 폼을 배치 --%>
                <div class="auction-bid-panel">
                    <div class="auction-badges">
                        <span class="auction-badge">경매</span>
                            <%-- 입찰 가능 상태에만 진행 중 표시를 붙인다. --%>
                        <span class="auction-badge ${auction.a_open eq 'Y' ? 'auction-badge--live' : ''}">
                            <c:choose>
                                <c:when test="${auction.a_status eq 'WON'}">낙찰</c:when>
                                <c:when test="${auction.a_status eq 'NO_BIDS'}">입찰 없음</c:when>
                                <c:when test="${auction.a_status eq 'CANCELLED'}">취소</c:when>
                                <c:when test="${auction.a_open eq 'Y'}">입찰 가능</c:when>
                                <c:otherwise>마감</c:otherwise>
                            </c:choose>
                        </span>
                        <c:if test="${auction.p_trade_ok eq 'Y'}">
                            <span class="auction-badge auction-badge--trade">교환 허용</span>
                        </c:if>
                    </div>

                    <p class="auction-price">
                            <%-- 현재가 설명과 금액을 각각 표시한다. --%>
                        <span class="auction-price__label">
                                ${auction.a_bid_count gt 0 ? '현재 최고가' : '현재가'}
                        </span>
                        <strong class="auction-price__value">
                            <fmt:formatNumber value="${auction.a_current_price}" pattern="#,##0"/>원
                        </strong>
                    </p>

                    <p class="auction-meta">
                        시작가 <fmt:formatNumber value="${auction.a_start_price}" pattern="#,##0"/>원
                        · 유효 입찰 ${auction.a_bid_count}건
                    </p>

                    <div class="auction-times">
                        <c:if test="${auction.a_open eq 'Y'}">
                            <span class="auction-end">
                                종료까지
                                <span class="auction-time" data-end-at="${auction.a_end_at_text}"></span>
                            </span>
                        </c:if>
                        <span>
                            종료 <c:out value="${fn:replace(fn:substring(auction.a_end_at_text, 0, 19), 'T', ' ')}"/> KST
                        </span>
                    </div>

                        <%-- 이미 xml에서 한국시간으로 변환된 시간을 그대로 출력 --%>
                    <p class="auction-meta auction-start-time">
                        시작 시각 <c:out value="${auction.a_start_at_text}"/> KST
                    </p>

                    <section class="listing-details__text" aria-labelledby="auction-description-title">
                        <h2 id="auction-description-title">상품 설명</h2>
                        <c:choose>
                            <c:when test="${not empty auction.p_description}">
                                <p class="auction-description"><c:out value="${auction.p_description}"/></p>
                            </c:when>
                            <c:otherwise>
                                <p>등록된 설명이 없습니다.</p>
                            </c:otherwise>
                        </c:choose>
                    </section>

                        <%-- 로그인한 회원이 이 경매를 올린 사람인지 확인 --%>
                    <c:set var="isAuctionSeller"
                           value="${not empty sessionScope.user
                                    and auction.p_users_id eq sessionScope.user.u_id}"/>
                        <%-- 진행 중인 경매에서만 판매자 외 사용자에게 입찰 폼을 보여준다. --%>
                    <c:set var="showAuctionActions"
                           value="${auction.a_open eq 'Y' and not isAuctionSeller}"/>
                    <c:if test="${showAuctionActions}">
                        <form id="bidForm" method="get" action="<c:url value='/bid'/>">
                            <input type="hidden" name="productId" value="${auction.p_id}">
                            <label for="bidAmount">입찰 금액</label>

                            <div class="auction-bid-row">
                                <input id="bidAmount" name="amount" type="text" inputmode="numeric"
                                       placeholder="금액 입력 (원)" data-min-bid="${auction.minBid}"
                                       aria-describedby="bidHint bidMessage">
                                <button type="submit">입찰 확인</button>
                            </div>
                            <p id="bidHint">
                                최소 <fmt:formatNumber value="${auction.minBid}" pattern="#,##0"/>원
                                · 1,000원의 배수 제한 없음
                            </p>
                            <p id="bidMessage" role="alert"></p>
                        </form>
                    </c:if>
                    <%-- 유효 입찰이 있는 진행 중 경매의 판매자에게 이 화면에서 바로 마감할 버튼을 보여준다. --%>
                    <c:if test="${isAuctionSeller and auction.a_open eq 'Y' and auction.a_bid_count gt 0}">
                        <form method="post" action="<c:url value='/auction-detail'/>"
                              onsubmit="return confirm('정말 마감하시겠습니까?');">
                            <input type="hidden" name="productId" value="${auction.p_id}">
                            <input type="hidden" name="auctionCloseToken"
                                   value="<c:out value='${sessionScope.auctionCloseToken}'/>">
                            <button type="submit" class="fliq-button fliq-button--primary">경매 마감</button>
                        </form>
                    </c:if>
                    <c:if test="${not empty auctionCloseError}">
                        <p role="alert"><c:out value="${auctionCloseError}"/></p>
                    </c:if>
                        <%--  로그인 되어있고 내 물건 아니고 구매가능이고 경매가 열려있을 때  --%>
                    <c:if test="${not empty sessionScope.user and sessionScope.user.u_id ne auction.p_users_id
                                  and auction.p_sale_status eq 'AVAILABLE' and auction.a_open eq 'Y'}">
                        <%--  productId 가지고 채팅방 이동  --%>
                        <form action="chatRoom" method="post">
                            <button class="fliq-button" value="${auction.p_id}" name="productId">채팅하기</button>
                        </form>
                    </c:if>

                    <c:if test="${auction.p_trade_ok eq 'Y'}">
                        <p class="auction-trade-note">첫 입찰 이후 교환 제안 불가</p>
                    </c:if>
                </div>
            </div>

            <%-- 원 단위 정수가 아니거나 최소 입찰금액보다 낮으면
                 JS에서 폼 전송을 막고 경고 메시지를 표시하는 로직 --%>
            <c:if test="${showAuctionActions}">
                <script>
                    const bidForm = document.getElementById("bidForm");
                    const input = document.getElementById("bidAmount");
                    const message = document.getElementById("bidMessage");


                    const minBid = Number(input.dataset.minBid);

                    bidForm.addEventListener("submit", function (event) {
                        //유저가 쉼표빼고입력해도 문제없이 넘겨주게해주는로직
                        const text = input.value.replace(/,/g, "").trim();
                        const amount = Number(text);
                        // 숫자들 사이에 문자가있어도 결론적으로 유저가 잘못입력해도 숫자만 넘어가게 예외처리
                        const isValidWonAmount = /^[0-9]+$/.test(text) && Number.isSafeInteger(amount);
                        // 경고 메시지를 통해 user에게 최소입찰금액이 얼만지 알려주게해주는로직
                        if (!isValidWonAmount || amount < minBid) {
                            event.preventDefault();
                            message.textContent =
                                // 경고문구에 쉼표를 붙여주는기능 ex. 최소 입찰금액은 10,000원입니다!
                                "최소 입찰금액은 " + minBid.toLocaleString("ko-KR") + "원입니다!";
                            return;
                        }

                        // 유효한 금액이면 쉼표없이 바로 bid로 보냄
                        input.value = String(amount);
                    });
                </script>
            </c:if>
        </c:otherwise>
    </c:choose>
</section>