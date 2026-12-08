package com.fliq.fliq.trade;

import com.fliq.fliq.product.ProductDetailDTO;
import com.fliq.fliq.signup.SignupDTO;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;

@WebServlet({"/trade"})
public class TradeC extends HttpServlet {

    public void doGet(HttpServletRequest request, HttpServletResponse response) throws IOException, ServletException {
        HttpSession session = request.getSession(false);
        SignupDTO user = session == null ? null : (SignupDTO) session.getAttribute("user");
        if (user == null) {
            response.sendRedirect("login");
            return;
        }

        long targetProductId;
        Long offeredProductId;

        try {
            targetProductId = Long.parseLong(request.getParameter("targetProductId"));

            String offeredId = request.getParameter("offeredProductId");
            offeredProductId = offeredId == null ? null : Long.valueOf(offeredId);
        } catch (NumberFormatException e) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST, "상품 번호를 확인해주세요.");
            return;
        }

        ProductDetailDTO targetProduct = TradeOfferDAO.findSaleProduct(targetProductId);
        request.setAttribute("targetProduct", targetProduct);

        if (offeredProductId == null) {
            request.setAttribute("myProducts", TradeOfferDAO.findMyAvailableProducts(user.getU_id()));
            request.setAttribute("content", "/trade/trade-select.jsp");
        } else {
            ProductDetailDTO offeredProduct = TradeOfferDAO.findSaleProduct(offeredProductId);

            request.setAttribute("offeredProduct", offeredProduct);
            request.setAttribute("content", "/trade/trade-confirm.jsp");
        }

        request.getRequestDispatcher("index.jsp").forward(request, response);
    }

    public void doPost(HttpServletRequest request, HttpServletResponse response) throws IOException, ServletException {

    }

}