<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>

<section class="purchase-history" aria-labelledby="purchase-history-title">
    <h2 id="purchase-history-title">구매 목록</h2>

    <c:choose>
        <c:when test="${empty orders}">
            <p class="purchase-history__empty">구매한 상품이 없습니다.</p>
        </c:when>
        <c:otherwise>
            <div class="purchase-history__list">
                <c:forEach var="order" items="${orders}">
                    <%-- 낙찰 항목을 결제 화면으로, 완료 주문을 주문 상세로 연결해주는 로직 --%>
                    <c:set var="auctionWin" value="${order.entry_type eq 'WIN'}"/>
                    <c:choose>
                        <c:when test="${auctionWin}">
                            <c:url var="detailUrl" value="/pay">
                                <c:param name="productId" value="${order.o_product_id}"/>
                            </c:url>
                        </c:when>
                        <c:otherwise>
                            <c:url var="detailUrl" value="/my-products">
                                <c:param name="tab" value="purchases"/>
                                <c:param name="orderId" value="${order.o_id}"/>
                            </c:url>
                        </c:otherwise>
                    </c:choose>

                    <article class="purchase-row">
                        <header class="purchase-row__header">
                            <div>
                                <%-- 목록에 낙찰일 또는 구매일을 표시한다. --%>
                                <strong><c:out value="${order.purchase_date}"/> ${auctionWin ? '낙찰' : '구매'}</strong>
                                <%-- 주문 번호는 완료 주문에만 표시한다. --%>
                                <c:if test="${not auctionWin}">
                                    <div class="purchase-row__number">
                                        주문 번호 <c:out value="${order.o_id}"/>
                                    </div>
                                </c:if>
                            </div>
                            <%-- 거래 단계에 맞춰 낙찰 또는 구매 확정을 표시한다. --%>
                            <span class="purchase-row__status">${auctionWin ? '낙찰' : '구매 확정'}</span>
                        </header>

                        <div class="purchase-row__body">
                            <div class="purchase-row__photo">
                                <c:choose>
                                    <c:when test="${empty order.pi_storage}">
                                        <span>사진 없음</span>
                                    </c:when>
                                    <c:otherwise>
                                        <%-- 외부 사진 주소는 그대로 쓰고, 앱의 사진 경로에는 컨텍스트 경로를 붙인다. --%>
                                        <c:choose>
                                            <c:when test="${fn:startsWith(order.pi_storage, 'https://')}">
                                                <c:set var="photoUrl" value="${order.pi_storage}"/>
                                            </c:when>
                                            <c:otherwise>
                                                <c:url var="photoUrl" value="/${order.pi_storage}"/>
                                            </c:otherwise>
                                        </c:choose>
                                        <img src="<c:out value='${photoUrl}'/>" alt="" loading="lazy">
                                    </c:otherwise>
                                </c:choose>
                            </div>

                            <div class="purchase-row__info">
                                <h3><c:out value="${order.p_title}"/></h3>
                                <p class="purchase-row__amount">
                                    <fmt:formatNumber value="${order.o_total_amount}"
                                                      pattern="#,##0"/>원
                                </p>
                            </div>

                            <%-- 낙찰 항목에 결제하기를, 완료 주문에 주문 상세 보기를 표시해주는 로직 --%>
                            <footer class="purchase-row__footer">
                                <a class="purchase-row__link" href="${detailUrl}">
                                    ${auctionWin ? '결제하기' : '주문 상세 보기'} <span aria-hidden="true">›</span>
                                </a>
                            </footer>
                        </div>
                    </article>
                </c:forEach>
            </div>
        </c:otherwise>
    </c:choose>
</section>
