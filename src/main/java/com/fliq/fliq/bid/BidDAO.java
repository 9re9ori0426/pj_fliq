package com.fliq.fliq.bid;

import com.fliq.fliq.MyBatisDB;
import com.fliq.fliq.auction.AuctionDTO;
import org.apache.ibatis.session.SqlSession;

import java.io.IOException;
import java.util.HashMap;
import java.util.Locale;
import java.util.Map;

public class BidDAO {

    public static final BidDAO BDAO = new BidDAO();

    private BidDAO() {
    }
    // 입찰하기
    public void insertBid(long productId, long bidderId, long amount) throws IOException {
        try (SqlSession sqlS = MyBatisDB.connect()) {
            try {
                Long auctionId = sqlS.selectOne("auctionSql.lockAuction", productId);

                AuctionDTO auction = null;
                if (auctionId != null) {
                    auction = sqlS.selectOne("auctionSql.selectAuction", productId);
                }

                // 다른 사람이 먼저 입찰했을 수 있으므로 잠금을 얻은 뒤 다시 확인합니다.

                Map<String, Long> param = new HashMap<>();
                param.put("auctionId", auctionId);
                param.put("bidderId", bidderId);
                param.put("amount", amount);

                if (sqlS.insert("auctionSql.insertBid", param) != 1) {
                    throw new IllegalArgumentException("입찰 접수가 마감되었습니다.");
                }

                // auction에는 방금 INSERT하기 직전의 입찰 수가 들어 있습니다.
                if (auction.getA_bid_count() == 0) {
                    sqlS.update("auctionSql.invalidatePendingOffers", productId);
                }

                sqlS.commit();
            } catch (RuntimeException e) {
                e.printStackTrace();
            }
        }
    }
}