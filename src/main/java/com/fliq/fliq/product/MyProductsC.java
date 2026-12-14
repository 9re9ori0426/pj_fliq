package com.fliq.fliq.product;

// 관리 화면에서 경매 마감과 삭제를 경매 DAO에 맡긴다.
import com.fliq.fliq.auction.AuctionDAO;
import com.fliq.fliq.signup.SignupDTO;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;
import java.util.UUID;

@WebServlet("/my-products")
public class MyProductsC extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("user") == null) {
            response.sendRedirect(request.getContextPath() + "/login");
            return;
        }
        SignupDTO user = (SignupDTO) session.getAttribute("user");
        String orderIdText = request.getParameter("orderId");
        if (orderIdText != null) {
            long orderId;
            try {
                orderId = Long.parseLong(orderIdText);
            }catch(NumberFormatException e){
                response.sendError(HttpServletResponse.SC_BAD_REQUEST);
                return;
            }
            if (orderId <= 0) {
                response.sendError(HttpServletResponse.SC_BAD_REQUEST);
                return;
            }
            // 구매자 번호는 로그인 세션에서 가져온다
            OrderDTO order = OrderDAO.findMYPurchaseDetail(orderId, user.getU_id());
            if (order == null) {
                response.sendError(HttpServletResponse.SC_NOT_FOUND);
                return;
            }
            request.setAttribute("order", order);
            // 구매 목록에서 선택한 주문의 상세 본문을 표시한다.
            request.setAttribute("content", "/views/my-purchase-detail.jsp");
            request.setAttribute("pageCss", "/css/product-detail.css");
            request.getRequestDispatcher("/index.jsp").forward(request, response);
            // 상세 응답을 보낸 뒤 목록과 수정 분기로 넘어가지 않는다.
            return;
        }

        // 수정·삭제 폼에서 보낼 무작위 확인값을 세션에 저장한다.
        if (session.getAttribute("productManageToken") == null) {
            session.setAttribute("productManageToken", UUID.randomUUID().toString());
        }

        if (request.getParameter("productId") == null) {
            request.setAttribute("myProducts", true);

            // 탭에 따라 로그인 회원의 구매 목록 또는 등록 상품 조회
            // 등록·구매 목록을 읽기 전에 만료 경매를 마감해 종료 상태와 낙찰 결과를 반영한다.
            AuctionDAO.ADAO.closeExpiredAuctions();
            if ("purchases".equals(request.getParameter("tab"))) {
                request.setAttribute("purchaseList", true);
                request.setAttribute("orders",OrderDAO.findMyPurchase(user.getU_id()));

            } else {
                ProductSearchDAO.PDAO.listMyProducts(request, user.getU_id());
            }
            request.getRequestDispatcher("/index.jsp").forward(request, response);
            return;
        }

        ProductDetailDTO key = new ProductDetailDTO();
        try {
            key.setP_id(readProductId(request));
        } catch (NumberFormatException e) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST);
            return;
        }
        key.setP_users_id(user.getU_id());

        ProductDetailDTO product = ProductDetailDAO.LDAO.getMyEditableProduct(key);

        if (product == null) {
            response.sendError(HttpServletResponse.SC_NOT_FOUND);
            return;
        }

        request.setAttribute("product", product);
        // 본문과 전용 스타일을 공통 레이아웃에 넘긴다.
        request.setAttribute("content", "/views/product-edit.jsp");
        request.setAttribute("pageCss", "/css/product-register-form.css?ui=3");
        request.getRequestDispatcher("/index.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");

        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("user") == null) {
            response.sendRedirect(request.getContextPath() + "/login");
            return;
        }
        SignupDTO user = (SignupDTO) session.getAttribute("user");

        // 세션의 확인값과 일치하는 수정·삭제 요청만 처리한다.
        String token = (String) session.getAttribute("productManageToken");
        if (token == null || !token.equals(request.getParameter("token"))) {
            response.sendError(HttpServletResponse.SC_FORBIDDEN);
            return;
        }

        String action = request.getParameter("action");
        // 경매는 삭제만 가능해야되서 수정용 제목·가격 입력 검사를 건너뜀
        boolean auctionDelete = "deleteAuction".equals(action);
        boolean delete = auctionDelete || "delete".equals(action);

        if (!delete && !"update".equals(action)) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST);
            return;
        }

        ProductDetailDTO product = new ProductDetailDTO();
        product.setP_users_id(user.getU_id());

        try {
            product.setP_id(readProductId(request));

            // 상품명·설명·가격은 수정 요청에서 읽는다.
            if (!delete) {
                String title = request.getParameter("title");
                String description = request.getParameter("description");
                long price = Long.parseLong(request.getParameter("price"));

                if (title == null || title.trim().isEmpty() || title.trim().length() > 30
                        || (description != null && description.length() > 500)
                        || price < 0 || price > 9999999999L) {
                    response.sendError(HttpServletResponse.SC_BAD_REQUEST,
                            "상품 입력값을 확인해 주세요.");
                    return;
                }

                product.setP_title(title.trim());
                product.setP_description(description);
                product.setP_sale_price(price);
            }
        } catch (NumberFormatException e) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST,
                    "상품 번호 또는 가격을 확인해 주세요.");
            return;
        }

        // 삭제된상품을 자기자신의 마이페이지에선 보여줄수있게해주는 로직
        boolean saved = auctionDelete
                ? AuctionDAO.ADAO.cancelAuction(product.getP_id(), user.getU_id())
                : ProductDetailDAO.LDAO.saveMyProduct(product, delete);
        // 경매 삭제에 실패하면 진행 상태와 입찰 건수 조건을 안내한다.
        if (!saved) {
            response.sendError(
                    auctionDelete ? HttpServletResponse.SC_CONFLICT : HttpServletResponse.SC_NOT_FOUND,
                    auctionDelete ? "진행 중이며 입찰이 없는 내 경매 상품만 삭제할 수 있습니다."
                            : "관리할 수 있는 상품을 찾지 못했습니다.");
            return;
        }

        // 저장이 끝나면 목록을 새로 조회한다.
        response.sendRedirect(request.getContextPath() + "/my-products");
    }

    private long readProductId(HttpServletRequest request) {
        long id = Long.parseLong(request.getParameter("productId"));

        if (id <= 0) {
            throw new NumberFormatException();
        }

        return id;
    }
}
