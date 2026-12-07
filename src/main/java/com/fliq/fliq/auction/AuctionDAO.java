package com.fliq.fliq.auction;

import com.fliq.fliq.MyBatisDB;
import com.fliq.fliq.bid.BidDTO;
import org.apache.ibatis.session.SqlSession;

import javax.servlet.http.HttpServletRequest;
import java.io.IOException;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

public class AuctionDAO {

    public static final AuctionDAO ADAO = new AuctionDAO();

    private AuctionDAO() {
    }

    // 경매 목록 불러오기
    public void selectAuctionList(HttpServletRequest request) {

        try (SqlSession sqlS = MyBatisDB.connect()) {
            updateAuction(sqlS, null);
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
            updateAuction(sqlS, productId);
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

    public void closeExpiredAuctions() throws IOException {
        try (SqlSession sqlS = MyBatisDB.connect()) {
            updateAuction(sqlS, null);
        }
    }

    // 상품 번호가 없으면 전체, 있으면 해당 상품의 만료 경매만 마감한다.
    private void updateAuction(SqlSession sqlS, Long productId) {
        List<AuctionDTO> expiredAuctions = sqlS.selectList("auctionSql.findExpiredAuctions", productId);
        for (AuctionDTO auction : expiredAuctions) {
            try {
                Long winningBidId = sqlS.selectOne("auctionSql.findWinningBidId", auction.getA_id());
                Map<String, Object> params = new HashMap<>();
                params.put("auctionId", auction.getA_id());
                params.put("winningBidId", winningBidId);

                // 경매 결과와 상품 판매 상태를 함께 커밋한다.
                if (sqlS.update("auctionSql.markAuctionClosed", params) != 1) {
                    sqlS.rollback();
                    continue;
                }
                if (sqlS.update("auctionSql.markAuctionProductEnded", auction.getP_id()) != 1) {
                    throw new IllegalStateException("경매 상품을 종료 상태로 변경하지 못했습니다.");
                }
                sqlS.commit();
            } catch (RuntimeException e) {
                sqlS.rollback();
                if (productId != null) {
                    throw e;
                }
                e.printStackTrace();
            }
        }
    }

    // 입찰이 없는 경매의 취소와 상품 상태 삭제를 함께 저장한다.
    public boolean cancelAuction(long productId, long sellerId) throws IOException {
        Map<String, Long> params = new HashMap<>();
        params.put("productId", productId);
        params.put("sellerId", sellerId);

        try (SqlSession sqlS = MyBatisDB.connect()) {
            if (sqlS.update("auctionSql.cancelUnbidAuction", params) != 1
                    || sqlS.update("auctionSql.markAuctionProductDeleted", params) != 1) {
                sqlS.rollback();
                return false;
            }
            sqlS.commit();
            return true;
        }
    }
}
