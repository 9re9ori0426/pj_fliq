<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>

<div class="register-page">
    <section class="register-content">
        <section class="register-card">
            <h1>상품 등록</h1>

            <%-- 등록 결과와 오류 메시지를 폼 위에 보여준다. --%>
            <c:if test="${registerSuccess}">
                <p class="register-status register-success" role="status">
                    상품이 등록되었습니다.
                </p>
            </c:if>

            <c:if test="${not empty error}">
                <p class="register-status register-error" role="alert">
                    <c:out value="${error}" />
                </p>
            </c:if>

            <%-- 사진 파일과 상품 정보를 함께 보내는 등록 폼이다. --%>
            <form class="register-form"
                  action="${pageContext.request.contextPath}/product-register"
                  method="post" enctype="multipart/form-data">

                <div class="register-info">
                    <label class="register-field">
                        대표 이미지
                        <input type="file" id="product-image-file" name="file"
                               accept="image/jpeg,image/png">
                    </label>

                    <%-- 사진을 선택하면 JS에서 이 이미지의 미리보기를 표시한다. --%>
                    <img id="product-image-preview" class="register-image"
                         alt="선택한 상품 사진" hidden>

                    <label class="register-field">
                        상품명
                        <input type="text" name="title" maxlength="30" required
                               value="<c:out value='${param.title}'/>">
                    </label>

                    <label class="register-field">
                        상품 설명
                        <textarea name="description" maxlength="500"><c:out value="${param.description}"/></textarea>
                    </label>

                    <label class="register-field">
                        카테고리
                        <select name="categoryId" id="category" required>
                            <option value="">카테고리 선택</option>
                            <%-- 카테고리 이름을 보여주고, 선택한 번호를 서버에 보낸다. --%>
                            <c:forEach items="${categories}" var="ca">
                                <option value="${ca.c_id}"><c:out value="${ca.c_name}" /></option>
                            </c:forEach>
                        </select>
                    </label>
                </div>

                <div class="register-sale">
                    <fieldset class="register-choice">
                        <legend>거래 방식</legend>
                        <div class="register-options">
                            <label>
                                <input type="radio" name="productType" value="SALE" checked>
                                일반판매
                            </label>

                            <%-- 경매 등록 기능 연결 --%>
                            <label>
                                <input type="radio" name="productType" value="AUCTION">
                                경매
                            </label>
                        </div>
                    </fieldset>
                    <%-- 경매시작가와 경매기간을 사용자가 입력하게끔 일반상품일때는 보이지않음 --%>
                    <div id="registerAuctionFields" hidden>
                        <label class="register-field">
                            경매 시작가 (원)
                            <input type="number" name="auctionStartPrice"
                                   min="1000" max="999999999999" step="1" required disabled>
                        </label>
                        <label class="register-field">
                            경매 기간
                            <select name="auctionPeriodCode" required disabled>
                                <option value="">경매 기간 선택</option>
                                <option value="W1">1주</option>
                                <option value="W2">2주</option>
                                <option value="W3">3주</option>
                                <option value="M1">1달</option>
                            </select>
                        </label>
                    </div>
                    <div id="registerSaleFields">
                    <label class="register-field">
                        판매가 (원)
                        <input type="number" name="price" min="0" max="9999999999"
                               step="1" required value="<c:out value='${param.price}'/>">
                    </label>

                    <fieldset class="register-choice">
                        <legend>교환 여부</legend>
                        <div class="register-options">
                            <label>
                                <input type="radio" name="trade" value="Y" checked>
                                교환 허용
                            </label>
                            <label>
                                <input type="radio" name="trade" value="N">
                                교환 불가
                            </label>
                        </div>
                    </fieldset>
                    </div>
                </div>

                <div class="register-actions">
                    <a class="fliq-button" href="${pageContext.request.contextPath}/home">홈으로</a>
                    <button type="submit" class="fliq-button fliq-button--primary">상품 등록</button>
                </div>
            </form>
        </section>
    </section>
</div>

<%-- 현재 프로젝트의 상품 사진 미리보기 스크립트를 불러온다. --%>
<script src="${pageContext.request.contextPath}/product-reg/proudct-form.js"></script>