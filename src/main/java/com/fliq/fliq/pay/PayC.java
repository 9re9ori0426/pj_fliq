package com.fliq.fliq.pay;

import com.fliq.fliq.product.OrderDAO;
import com.fliq.fliq.product.OrderDTO;
import com.fliq.fliq.signup.SignupDTO;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;
import java.util.UUID;

@WebServlet("/pay")
public class PayC extends HttpServlet {
    public void doGet(HttpServletRequest request, HttpServletResponse response)
            throws IOException, ServletException {
        HttpSession session = request.getSession(false);
        SignupDTO user = session == null ? null : (SignupDTO) session.getAttribute("user");
        if (user == null) {
            response.sendRedirect(request.getContextPath() + "/login");
            return;
        }

        String productId = request.getParameter("productId");
        if (productId == null || !productId.matches("[1-9][0-9]{0,17}")) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST, "상품 번호를 확인해 주세요.");
            return;
        }

        // 로그인한 회원이 구매할 수 있는 상품과 확정 금액을 조회해주는 로직
        OrderDTO checkout = OrderDAO.findPurchasable(Long.parseLong(productId), user.getU_id());
        if (checkout == null) {
            response.sendError(HttpServletResponse.SC_NOT_FOUND, "구매 가능한 상품을 찾지 못했습니다.");
            return;
        }

        // 기존 구매 확정 요청에 사용할 확인값을 발급해주는 로직
        if (session.getAttribute("purchaseToken") == null) {
            session.setAttribute("purchaseToken", UUID.randomUUID().toString());
        }

        request.setAttribute("checkout", checkout);
        request.setAttribute("content", "/pay/pay.jsp");
        request.setAttribute("pageCss", "/css/pay.css");
        request.getRequestDispatcher("/index.jsp").forward(request, response);
    }
}
