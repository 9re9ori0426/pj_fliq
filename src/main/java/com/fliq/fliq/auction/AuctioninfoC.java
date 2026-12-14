package com.fliq.fliq.auction;

import com.fliq.fliq.signup.SignupDTO;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;
import java.util.UUID;

@WebServlet("/auction-detail")
public class AuctioninfoC extends HttpServlet {

    public void doGet(HttpServletRequest request, HttpServletResponse response) throws IOException, ServletException {
        AuctionDAO.ADAO.selectAuction(request);

        // 상세 화면의 경매 마감 요청을 확인할 세션 토큰을 준비한다.
        HttpSession session = request.getSession(false);
        if (session != null && session.getAttribute("user") != null
                && session.getAttribute("auctionCloseToken") == null) {
            session.setAttribute("auctionCloseToken", UUID.randomUUID().toString());
        }

        request.setAttribute("content", "/auction/auctiondetail.jsp");
        request.getRequestDispatcher("index.jsp").forward(request, response);
    }

    // 상세 화면의 경매 마감 버튼 요청을 처리한다.
    public void doPost(HttpServletRequest request, HttpServletResponse response) throws IOException, ServletException {
        HttpSession session = request.getSession(false);
        SignupDTO user = session == null ? null : (SignupDTO) session.getAttribute("user");
        if (user == null) {
            response.sendRedirect(request.getContextPath() + "/login");
            return;
        }

        String token = (String) session.getAttribute("auctionCloseToken");
        if (token == null || !token.equals(request.getParameter("auctionCloseToken"))) {
            response.sendError(HttpServletResponse.SC_FORBIDDEN);
            return;
        }

        long productId;
        try {
            productId = Long.parseLong(request.getParameter("productId"));
        } catch (NumberFormatException e) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST);
            return;
        }

        if (productId <= 0) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST);
            return;
        }

        if (AuctionDAO.ADAO.closeAuctionEarly(productId, user.getU_id())) {
            response.sendRedirect(request.getContextPath() + "/home");
            return;
        }

        request.setAttribute("auctionCloseError", "진행 중이며 유효 입찰이 있는 본인 경매만 마감할 수 있습니다.");
        doGet(request, response);
    }

}
