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

        // 파라미터 교환상품 / 제안상품 id 받아오기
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

        long userId = user.getU_id();

        // 교환상품 가져오기
        ProductDetailDTO targetProduct = TradeOfferDAO.findTargetProduct(targetProductId, userId);
        if (targetProduct == null) {
            response.sendError(HttpServletResponse.SC_NOT_FOUND, "제안할 수 있는 상품이 없습니다.");
            return;
        }
        // 교환상품 넘기기
        request.setAttribute("targetProduct", targetProduct);

        // 파라미터에 제안상품이 없으면, 교환 가능한 물품 리스트 조회해서 컨텐츠 채우기
        if (offeredProductId == null) {
            request.setAttribute("tradableProducts", TradeOfferDAO.findMyAvailableProducts(userId));
            request.setAttribute("content", "/trade/trade-select.jsp");
        }
        // 파라미터에 제안 상품이 있으면, 조회해서 상품 정보 넘겨서 컨텐츠 채우기
        else {
            ProductDetailDTO offeredProduct = TradeOfferDAO.findOfferedProduct(offeredProductId, userId);

            if (offeredProduct == null) {
                response.sendError(HttpServletResponse.SC_NOT_FOUND, "선택할 수 있는 상품이 없습니다.");
                return;
            }
            request.setAttribute("offeredProduct", offeredProduct);
            request.setAttribute("content", "/trade/trade-confirm.jsp");
        }
        // 최종 목적지
        // 공통 레이아웃에서 교환 화면 전용 CSS를 불러온다.
        request.setAttribute("pageCss", "/css/trade.css");
        request.getRequestDispatcher("index.jsp").forward(request, response);
    }

    public void doPost(HttpServletRequest request, HttpServletResponse response) throws IOException, ServletException {
        HttpSession session = request.getSession(false);
        SignupDTO user = session == null ? null : (SignupDTO) session.getAttribute("user");
        if (user == null) {
            response.sendRedirect("login");
            return;
        }

        long targetProductId;
        long offeredProductId;

        // 교환상품id/제안상품id 불러오기
        try {
            targetProductId = Long.parseLong(request.getParameter("targetProductId"));
            offeredProductId = Long.parseLong(request.getParameter("offeredProductId"));
        } catch (NumberFormatException e) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST, "상품 번호가 잘못되었습니다.");
            return;
        }

        // 교환상품/제안상품 유효성 확인
        if (targetProductId <= 0 || offeredProductId <= 0 || targetProductId ==  offeredProductId) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST, "교환 상품이 잘못 선택되었습니다.");
            return;
        }

        // 제안자id/교환상품id/제안상품id로 교환 제안 생성
        Long offerId = TradeOfferDAO.createPendingOffer(user.getU_id(), targetProductId, offeredProductId);
        if (offerId == null) {
            response.sendError(HttpServletResponse.SC_CONFLICT, "교환 요청이 잘못되었습니다.");
            return;
        }

        response.sendRedirect("trade-offers?offerId=" + offerId);
    }
}