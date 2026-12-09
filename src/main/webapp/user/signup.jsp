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
            <h1 id="auth-title" class="fliq-auth__title">회원가입</h1>
            <%-- 가입에 실패했을 때 DAO가 보낸 메시지를 표시한다. --%>
            <c:if test="${not empty msg}">
                <p class="fliq-auth__message" role="alert"><c:out value="${msg}"/></p>
            </c:if>

            <form class="fliq-auth__form" action="${pageContext.request.contextPath}/sign-up" method="post">
                <label class="fliq-auth__field">
                    이메일
                    <input type="text" name="u_email" inputmode="email" autocomplete="email"
                           value="<c:out value='${param.u_email}'/>" placeholder="name@example.com"
                           aria-describedby="signup-email-error">
                    <small id="signup-email-error" class="fliq-auth__field-error"
                           aria-live="polite"><c:out value="${emailError}"/></small>
                </label>

                <label class="fliq-auth__field">
                    닉네임
                    <input type="text" name="u_nickname" autocomplete="nickname"
                           value="<c:out value='${param.u_nickname}'/>"
                           aria-describedby="auth-nickname-hint signup-nickname-error">
                    <small id="auth-nickname-hint" class="fliq-auth__hint">가입 후 로그인할 때 이 닉네임을 사용해요.</small>
                    <small id="signup-nickname-error" class="fliq-auth__field-error"
                           aria-live="polite"><c:out value="${nicknameError}"/></small>
                </label>

                <label class="fliq-auth__field">
                    비밀번호
                    <input id="signup-password" type="password" name="u_password"
                           autocomplete="new-password" aria-describedby="signup-password-length-error" required>
                    <small id="signup-password-length-error" class="fliq-auth__field-error" aria-live="polite"></small>
                </label>
                <label class="fliq-auth__field">
                    비밀번호 확인
                    <input id="signup-password-confirm" type="password" name="u_password_confirm"
                           autocomplete="new-password" aria-describedby="signup-password-error" required>
                    <small id="signup-password-error" class="fliq-auth__field-error"
                           aria-live="polite"><c:out value="${passwordError}"/></small>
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

<script>
    (() => {
        const password = document.getElementById("signup-password");
        const confirmation = document.getElementById("signup-password-confirm");
        const confirmationError = document.getElementById("signup-password-error");
        const form = confirmation.form;
        form.noValidate = true;

        const rules = [
            [form.elements.u_email, "signup-email-error", "이메일은 최소 8자 입력해 주세요."],
            [form.elements.u_nickname, "signup-nickname-error", "닉네임은 최소 8자 입력해 주세요."],
            [password, "signup-password-length-error", "비밀번호는 최소 8자 입력해 주세요."]
        ];

        form.addEventListener("submit", (event) => {
            const invalidFields = rules.filter(([field, errorId, message]) => {
                const value = field === password ? field.value : field.value.trim();
                const tooShort = Array.from(value).length < 8;
                document.getElementById(errorId).textContent = tooShort ? message : "";
                return tooShort;
            });

            const matches = password.value === confirmation.value;
            confirmationError.textContent = matches ? "" : "비밀번호가 일치하지 않습니다.";

            if (invalidFields.length || !matches) {
                event.preventDefault();
                const firstInvalid = invalidFields.length ? invalidFields[0][0] : confirmation;
                firstInvalid.focus();
            }
        });
    })();
</script>
