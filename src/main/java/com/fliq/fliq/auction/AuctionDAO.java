package com.fliq.fliq.auction;

import com.fliq.fliq.MyBatisDB;
import com.fliq.fliq.bid.BidDTO;
import org.apache.ibatis.session.SqlSession;

import javax.servlet.http.HttpServletRequest;
import java.util.List;

public class AuctionDAO {

    public static final AuctionDAO ADAO = new AuctionDAO();

    private AuctionDAO() {
    }

    // 경매 목록 불러오기
    public void selectAuctionList(HttpServletRequest request) {

        try (SqlSession sqlS = MyBatisDB.connect()) {
            // 경매 탭에서도 선택한 카테고리 번호를 적용한다.
            String categoryId = request.getParameter("categoryId");
            List<AuctionDTO> auctions =
                    sqlS.selectList("auctionSql.selectAuctionList", categoryId);

            request.setAttribute("auctions", auctions);

        } catch (Exception e) {
            e.printStackTrace();
            request.setAttribute("msg", "경매 목록을 불러오지 못했습니다.");
        }
    }

    // 누른 상품의 상세페이지 보여주기
    public void selectAuction(HttpServletRequest request) {

        long productId;

        try {
            // int에 담기 너무 큰숫자라 long으로 담는다
            productId = Long.parseLong(request.getParameter("productId"));
        } catch (NumberFormatException e) {
            request.setAttribute("msg", "상품 번호를 확인해 주세요.");
            return;
        }

        try (SqlSession sqlS = MyBatisDB.connect()) {
            AuctionDTO auction =
                    sqlS.selectOne("auctionSql.selectAuction", productId);

            // 해당경매항목이 비어있을경우
            if (auction == null) {
                request.setAttribute("msg", "해당 경매 상품을 찾을 수 없습니다.");
                return;
            }

            request.setAttribute("auction", auction);
            List<BidDTO> bids = sqlS.selectList("auctionSql.selectBidHistory", auction.getA_id());
            request.setAttribute("bids", bids);
            // 오류가 생겼을경우
        } catch (Exception e) {
            e.printStackTrace();
            request.setAttribute("msg", "경매 상세를 불러오지 못했습니다.");
        }
    }

    public void updateAuction(HttpServletRequest request) {

    }
}