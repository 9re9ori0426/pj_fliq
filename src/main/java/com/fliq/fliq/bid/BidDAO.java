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
            Map<String, Long> param = new HashMap<>();
            param.put("productId", productId);
            param.put("bidderId", bidderId);
            param.put("amount", amount);

            sqlS.insert("bidSql.insertBid", param);
            sqlS.commit();
            } catch (Exception e) {
                e.printStackTrace();
            }
        }
    }