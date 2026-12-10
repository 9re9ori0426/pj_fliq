package com.fliq.fliq.trade;

import com.fliq.fliq.signup.SignupDTO;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;

@WebServlet({"/trade-offers"})
public class TradeOffersC extends HttpServlet {

    public void doGet(HttpServletRequest request, HttpServletResponse response) throws IOException, ServletException {
        HttpSession session = request.getSession(false);
        SignupDTO user = session ==  null ? null : (SignupDTO) session.getAttribute("user");
        if (user == null) {
            response.sendRedirect("login");
            return;
        }

        long userId = user.getU_id();
        String offerIdParam = request.getParameter("offerId");

        // 파라미터에 제안번호 없으면, 받은/보낸 제안 목록 보여주기
        if (offerIdParam == null) {
            request.setAttribute("receivedOffers", TradeOfferDAO.findReceivedOffers(userId));
            request.setAttribute("sentOffers", TradeOfferDAO.findSentOffers(userId));
            request.setAttribute("content", "/trade/trade-offers.jsp");
        }
        // 파라미터에 제안번호 있으면, 제안 상세 보기
        else {
            long offerId;
            try {
                offerId = Long.parseLong(offerIdParam);
            }
            catch (NumberFormatException e) {
                response.sendError(HttpServletResponse.SC_BAD_REQUEST, "제안 번호를 확인하세요.");
                return;
            }

            // 제안 상세 객체
            TradeOfferDTO offer = TradeOfferDAO.findOfferDetail(offerId, userId);
            if (offer == null) {
                response.sendError(HttpServletResponse.SC_NOT_FOUND, "교환 제안을 찾을 수 없습니다.");
                return;
            }

            // 제안 상세 객체 / 당사자 여부 보냄
            request.setAttribute("offer", offer);
            request.setAttribute("isTradeReceiver", offer.getTo_receiver_id() == userId);
            request.setAttribute("content", "/trade/trade-offer-detail.jsp");
        }

        // 공통 레이아웃에서 교환 화면 전용 CSS를 불러온다.
        request.setAttribute("pageCss", "/css/trade.css");
        request.getRequestDispatcher("index.jsp").forward(request, response);
    }

    public void doPost(HttpServletRequest request, HttpServletResponse response) throws IOException, ServletException {
        HttpSession session = request.getSession(false);
        SignupDTO user = session ==  null ? null : (SignupDTO) session.getAttribute("user");
        if (user == null) {
            response.sendRedirect("login");
            return;
        }

        long offerId;
        try {
            offerId = Long.parseLong(request.getParameter("offerId"));
        }
        catch (NumberFormatException e) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST, "제안 번호를 확인해주세요.");
            return;
        }

        String action = request.getParameter("action");
        String nextStatus;

        if ("accept".equals(action)) {
            nextStatus = "ACCEPTED";
        }
        else if ("reject".equals(action)) {
            nextStatus = "REJECTED";
        }
        else if ("withdraw".equals(action)) {
            nextStatus = "WITHDRAWN";
        }
        else {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST, "지원하지 않는 요청입니다.");
            return;
        }

        if (!TradeOfferDAO.resolveOffer(offerId, user.getU_id(), nextStatus)) {
            response.sendError(HttpServletResponse.SC_CONFLICT, "이 제안을 처리할 수 없습니다.");
            return;
        }

        response.sendRedirect("trade-offers?offerId=" + offerId);
    }

}