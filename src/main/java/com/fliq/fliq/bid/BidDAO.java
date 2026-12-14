package com.fliq.fliq.bid;

import com.fliq.fliq.MyBatisDB;
import org.apache.ibatis.session.SqlSession;

import java.io.IOException;
import java.util.HashMap;
import java.util.Map;

public class BidDAO {

    public static final BidDAO BDAO = new BidDAO();

    private BidDAO() {
    }

    // 매퍼의 상태·시간·금액 검사를 통과한 입찰만 커밋한다.
    public boolean insertBid(long productId, long bidderId, long amount) throws IOException {
        Map<String, Long> param = new HashMap<>();
        param.put("productId", productId);
        param.put("bidderId", bidderId);
        param.put("amount", amount);

        try (SqlSession sqlS = MyBatisDB.connect()) {
            if (sqlS.insert("bidSql.insertBid", param) != 1) {
                return false;
            }

            sqlS.commit();
            return true;
        }
    }
}
