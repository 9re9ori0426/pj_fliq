<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<link rel="stylesheet" href="<c:url value='/css/auth.css'/>">
<div class="fliq-auth">
    <div class="fliq-auth__shell">
        <aside class="fliq-auth__intro" aria-label="FLIQ 소개">
            <div class="fliq-auth__photo" aria-hidden="true"></div>
            <div class="fliq-auth__intro-copy">
                <strong>사고 · 입찰하고 · 바꾸다</strong>
                <p>일반판매와 경매 매물을 한곳에서 살펴보세요.</p>
            </div>
        </aside>

        <section class="fliq-auth__card" aria-labelledby="auth-title">
            <h1 id="auth-title" class="fliq-auth__title">아이디 찾기</h1>
            <c:if test="${not empty msg}">
                <p class="fliq-auth__message" role="alert"><c:out value="${msg}"/></p>
            </c:if>

            <form class="fliq-auth__form" action="<c:url value='/find-id'/>" method="post">
                <label class="fliq-auth__field">
                    가입 이메일
                    <input type="text" name="u_email" autocomplete="email"
                           placeholder="가입할 때 사용한 이메일" value="<c:out value='${param.u_email}'/>">
                </label>
                <button type="submit" class="fliq-button fliq-button--primary fliq-auth__submit">
                    아이디 찾기
                </button>
            </form>

            <c:if test="${not empty foundId}">
                <p class="fliq-auth__footer fliq-auth__footer--find-result">
                    <span>회원님의 닉네임은 <c:out value="${foundId}"/>입니다.</span>
                    <a href="<c:url value='/login'/>">로그인하기</a>
                </p>
            </c:if>
        </section>
    </div>
</div>
