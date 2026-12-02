<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>

<section class="fliq-product-list">
    <h2 class="fliq-section-title">구매 목록</h2>

    <c:if test="${empty orders}">
        <p>구매한 상품이 없습니다.</p>
    </c:if>

    <div class="fliq-product-grid fliq-product-grid--feed">
        <c:forEach var="order" items="${orders}">
            <article class="fliq-card">
                <div class="fliq-card__body">
                    <strong>구매 확정</strong>
                    <h3><c:out value="${order.p_title}"/></h3>
                    <p><fmt:formatNumber value="${order.o_total_amount}" pattern="#,##0"/>원</p>
                </div>
            </article>
        </c:forEach>
    </div>
</section>