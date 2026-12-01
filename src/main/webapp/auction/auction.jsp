<%--
  Created by IntelliJ IDEA.
  User: sdedu01
  Date: 2026-11-25
  Time: 오후 3:20
  To change this template use File | Settings | File Templates.
--%>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>

<section class="fliq-product-list">
    <h2 class="fliq-section-title">경매 상품</h2>

    <%-- 경매상품이 하나도없다면 해당메시지가 띄워지는 if문 로직 --%>
    <c:if test="${empty auctions}">
        <p>등록된 경매 상품이 없습니다.</p>
    </c:if>

    <div class="fliq-product-grid fliq-product-grid--feed">
        <c:forEach var="item" items="${auctions}">
            <c:url var="detailUrl" value="/auction-detail">
                <c:param name="productId" value="${item.p_id}"/>
            </c:url>

            <a class="fliq-card" href="${detailUrl}">
                <div class="fliq-card__thumbnail">
                    <span class="auction-hover">
                        종료까지 <b class="auction-time" data-end-at="${item.a_end_at_text}"></b>
                    </span>
                    <c:choose>
                        <c:when test="${not empty item.pi_storage}">
                            <c:url var="photoUrl" value="/${item.pi_storage}"/>
                            <img class="fliq-card__image" loading="lazy"
                                 src="<c:out value='${photoUrl}'/>" alt="">
                        </c:when>
                        <c:otherwise><span>사진 없음</span></c:otherwise>
                    </c:choose>
                </div>

                <div class="fliq-card__body">
                    <h3 class="fliq-card__title"><c:out value="${item.p_title}"/></h3>
                    <p class="fliq-card__price">
                        시작가 <fmt:formatNumber value="${item.a_start_price}" pattern="#,##0"/>원
                    </p>
                </div>
            </a>
        </c:forEach>
    </div>
</section>
