package com.fliq.fliq.product;

import com.fliq.fliq.signup.SignupDTO;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;
import java.util.UUID;

@WebServlet("/product-purchase")
public class ProductPurchaseC extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("user") == null) {
            response.sendRedirect(request.getContextPath() + "/login");
            return;
        }

        SignupDTO user = (SignupDTO) session.getAttribute("user");
        long productId;
        try {
            productId = Long.parseLong(request.getParameter("productId"));
            if (productId <= 0) {
                throw new NumberFormatException();
            }
        } catch (NumberFormatException e) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST);
            return;
        }

        ProductDetailDAO.LDAO.selectProductDetail(request, productId);
        ProductDetailDTO product = (ProductDetailDTO) request.getAttribute("product");

        if (product == null) {
            response.sendError(HttpServletResponse.SC_NOT_FOUND);
            return;
        }

        if (product.getP_users_id() == user.getU_id()
                || !"AVAILABLE".equals(product.getP_sale_status())) {
            response.sendError(HttpServletResponse.SC_CONFLICT,
                    "현재 구매할 수 없는 상품입니다.");
            return;
        }

        // 기존 상품 관리와 같은 방식으로 구매 폼의 요청 확인값을 저장한다.
        if (session.getAttribute("purchaseToken") == null) {
            session.setAttribute("purchaseToken", UUID.randomUUID().toString());
        }

        // 구매 확인 본문과 전용 스타일을 공통 레이아웃에 넘긴다.
        request.setAttribute("content", "/views/purchase.jsp");
        request.setAttribute("pageCss", "/css/product-detail.css?ui=3");
        request.getRequestDispatcher("/index.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws IOException {
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("user") == null) {
            response.sendRedirect(request.getContextPath() + "/login");
            return;
        }

        String token = (String) session.getAttribute("purchaseToken");
        if (token == null || !token.equals(request.getParameter("token"))) {
            response.sendError(HttpServletResponse.SC_FORBIDDEN);
            return;
        }

        SignupDTO user = (SignupDTO) session.getAttribute("user");
        OrderDTO order = new OrderDTO();

        // 구매자 번호는 로그인 세션에서 가져온다.
        order.setO_buyer_id(user.getU_id());

        try {
            long productId = Long.parseLong(request.getParameter("productId"));
            long price = Long.parseLong(request.getParameter("price"));
            if (productId <= 0 || price < 0) {
                throw new NumberFormatException();
            }

            order.setO_product_id(productId);
            order.setO_total_amount(price);
        } catch (NumberFormatException e) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST);
            return;
        }

        if (!OrderDAO.purchase(order)) {
            response.sendError(HttpServletResponse.SC_CONFLICT,
                    "상품 상태 또는 가격이 바뀌었습니다. 상세 페이지를 다시 확인해 주세요.");
            return;
        }

        response.sendRedirect(request.getContextPath() + "/my-products?tab=purchases");
    }
}