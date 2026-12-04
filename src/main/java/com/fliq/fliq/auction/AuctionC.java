package com.fliq.fliq.auction;

import com.fliq.fliq.productregister.ProductRegisterDAO;

import com.fliq.fliq.signup.SignupDAO;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;

@WebServlet("/auction")
public class AuctionC extends HttpServlet {

    public void doGet(HttpServletRequest request, HttpServletResponse response) throws IOException, ServletException {
        AuctionDAO.ADAO.selectAuctionList(request);
        // 상품 등록 화면과 같은 카테고리 목록을 제공한다.
        ProductRegisterDAO.selectAllCategory(request);
        request.setAttribute("content", "/auction/auction.jsp");
        request.getRequestDispatcher("index.jsp").forward(request, response);
    }

    public void doPost(HttpServletRequest request, HttpServletResponse response) throws IOException, ServletException {

    }

}