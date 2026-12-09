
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
            <h1 id="auth-title" class="fliq-auth__title">로그인</h1>


            <%-- 로그인 실패 메시지는 같은 요청으로 전달받아 표시한다. --%>
            <c:if test="${not empty msg}">
                <p class="fliq-auth__message" role="alert"><c:out value="${msg}"/></p>
            </c:if>

            <form class="fliq-auth__form" action="login" method="post">
                <label class="fliq-auth__field">
                    닉네임
                    <input type="text" name="u_nickname" autocomplete="username" placeholde r="가입한 닉네임">
                </label>

                <label class="fliq-auth__field">
                    비밀번호
                    <input type="password" name="u_password" autocomplete="current-password" placeholder="비밀번호 입력">
                </label>

                <button type="submit" class="fliq-button fliq-button--primary fliq-auth__submit">로그인</button>
            </form>

            <div class="fliq-auth__footer">
                <span>아직 계정이 없나요? <a href="<c:url value='/sign-up'/>">회원가입</a></span>
                <span>아이디를 잊어버리셨나요? <a href="<c:url value='/find-id'/>">아이디 찾기</a></span>
            </div>
        </section>
    </div>
</div>
