<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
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
            <h1 id="auth-title" class="fliq-auth__title">회원가입</h1>
            <%-- 가입에 실패했을 때 DAO가 보낸 메시지를 표시한다. --%>
            <c:if test="${not empty msg}">
                <p class="fliq-auth__message" role="alert"><c:out value="${msg}"/></p>
            </c:if>

            <form class="fliq-auth__form" action="${pageContext.request.contextPath}/sign-up" method="post">
                <label class="fliq-auth__field">
                    이메일
                    <input type="text" name="u_email" inputmode="email" autocomplete="email" placeholder="name@example.com">
                </label>

                <label class="fliq-auth__field">
                    닉네임
                    <input type="text" name="u_nickname" autocomplete="nickname" aria-describedby="auth-nickname-hint">
                    <small id="auth-nickname-hint" class="fliq-auth__hint">가입 후 로그인할 때 이 닉네임을 사용해요.</small>
                </label>

                <label class="fliq-auth__field">
                    비밀번호
                    <input type="password" name="u_password" autocomplete="new-password">
                </label>

                <button type="submit" class="fliq-button fliq-button--primary fliq-auth__submit">가입하기</button>
            </form>

            <p class="fliq-auth__footer">
                이미 계정이 있나요?
                <a href="${pageContext.request.contextPath}/login">로그인</a>
            </p>
        </section>
    </div>
</div>