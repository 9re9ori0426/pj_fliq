<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html lang="ko">
<head>
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>상품 수정 | FLIQ</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/home.css?ui=3">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/product-register-form.css?ui=3">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/fliq-theme.css">
</head>
<body>
<main class="register-content product-edit">
    <section class="register-card">
        <h1>상품 수정</h1>

        <%-- 저장 폼과 취소 버튼이 같은 내 상품 관리 주소를 사용한다. --%>
        <c:url var="manageUrl" value="/my-products"/>

        <form method="post" action="${manageUrl}">
            <%-- 수정할 상품 번호와 요청 확인값을 보낸다. --%>
            <input type="hidden" name="productId" value="${product.p_id}">
            <input type="hidden" name="token" value="${sessionScope.productManageToken}">
            <input type="hidden" name="action" value="update">

            <label class="register-field">
                상품명
                <input type="text" name="title" required maxlength="30"
                       value="<c:out value='${product.p_title}'/>">
            </label>

            <label class="register-field">
                상품 설명
                <textarea name="description" maxlength="500"><c:out value="${product.p_description}"/></textarea>
            </label>

            <label class="register-field">
                판매가 (원)
                <input type="number" name="price" required min="0" max="9999999999"
                       step="1" value="${product.p_sale_price}">
            </label>

            <button type="submit" class="fliq-button fliq-button--primary">저장</button>
            <a class="fliq-button" href="${manageUrl}">취소</a>
        </form>
    </section>
</main>
</body>
</html>