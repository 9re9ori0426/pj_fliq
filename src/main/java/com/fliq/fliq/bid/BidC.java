package com.fliq.fliq.bid;

import com.fliq.fliq.auction.AuctionDAO;
import com.fliq.fliq.signup.SignupDAO;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;

@WebServlet("/bid")
public class BidC extends HttpServlet {

    public void doGet(HttpServletRequest request, HttpServletResponse response) throws IOException, ServletException {
        // 로그인 체크로직 (로그인해야 입찰할수있게)
        if (SignupDAO.loginCheck(request)) {
            // 입찰화면에서 경매상품상태조회
            AuctionDAO.ADAO.selectAuction(request);
            request.setAttribute("content", "/bid/bid.jsp");
            request.getRequestDispatcher("/index.jsp").forward(request, response);
        } else {
            // 본문과 전용 스타일을 공통 레이아웃에 넘긴다.
            request.setAttribute("content", "/user/login.jsp");
            request.setAttribute("pageCss", "/css/auth.css");
            request.getRequestDispatcher("/index.jsp").forward(request, response);
        }
    }

    public void doPost(HttpServletRequest request, HttpServletResponse response)
            throws IOException, ServletException {

        long productId = BidDAO.BDAO.insertBid(request);
        response.sendRedirect(request.getContextPath()
                + "/auction-detail?productId=" + productId);
    }

}