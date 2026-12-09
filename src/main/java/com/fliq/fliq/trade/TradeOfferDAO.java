package com.fliq.fliq.trade;

import com.fliq.fliq.MyBatisDB;
import com.fliq.fliq.product.ProductDetailDTO;
import org.apache.ibatis.session.SqlSession;

import java.io.IOException;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

public class TradeOfferDAO {
    // 내 상품들 중에 교환 가능한 상품들 찾기
    public static List<ProductDetailDTO> findMyAvailableProducts(long userId) throws IOException {
        try (SqlSession ss = MyBatisDB.connect()) {
            return ss.selectList("tradeMapper.findMyTradableProducts", userId);
        }
    }

    // 교환 대상 상품 찾기
    public static ProductDetailDTO findTargetProduct(long productId, long userId) throws IOException {
        Map<String, Long> params = new HashMap<>();
        params.put("productId", productId);
        params.put("userId", userId);

        try (SqlSession ss = MyBatisDB.connect()) {
            return ss.selectOne("tradeMapper.findTargetProduct", params);
        }
    }

    // 내가 제안한 상품 찾기
    public static ProductDetailDTO findOfferedProduct(long productId, long userId) throws IOException {
        Map<String, Long> params = new HashMap<>();
        params.put("productId", productId);
        params.put("userId", userId);

        try (SqlSession ss = MyBatisDB.connect()) {
            return ss.selectOne("tradeMapper.findOfferedProduct", params);
        }
    }

    // 교환상품/제안상품 가져와서, 교환 객체 만들고, DB에 저장
    public static Long createPendingOffer(long senderId, long targetProductId, long offeredProductId) throws IOException {
        try (SqlSession ss = MyBatisDB.connect()) {
            Map<String, Long> params = new HashMap<>();
            params.put("userId", senderId);

            // 상대 교환 상품
            params.put("productId", targetProductId);
            ProductDetailDTO targetProduct = ss.selectOne("tradeMapper.findTargetProduct", params);
            if (targetProduct == null) {
                return null;
            }

            // 나의 제안 상품
            params.put("productId", offeredProductId);
            ProductDetailDTO offeredProduct = ss.selectOne("tradeMapper.findOfferedProduct", params);
            if (offeredProduct == null) {
                return null;
            }

            // 제안 객체 설정, sender : 제안자 / receiver : 등록자
            TradeOfferDTO offer = new TradeOfferDTO();
            offer.setTo_target_product_id(targetProductId);
            offer.setTo_offered_product_id(offeredProductId);
            offer.setTo_sender_id(senderId);
            offer.setTo_receiver_id(targetProduct.getP_users_id());

            // 이미 같은 신청이 있는지 확인
            int checkPending = ss.selectOne("tradeMapper.checkPendingOffer", offer);
            if (checkPending > 0) {
                return null;
            }

            // 1건일 경우에만 DB에 insert, 아니면 rollback
            int createPending = ss.insert("tradeMapper.createPendingOffer", offer);
            if (createPending != 1) {
                ss.rollback();
                return null;
            }

            // 커밋하고, 교환제안 id 반환
            ss.commit();
            return offer.getTo_id();
        }
    }

    // 받은 제안 조회
    public static List<TradeOfferDTO> findReceivedOffers(long userId) throws IOException {
        try (SqlSession ss = MyBatisDB.connect()) {
            return ss.selectList("tradeMapper.findReceivedOffers", userId);
        }
    }

    // 보낸 제안 조회
    public static List<TradeOfferDTO> findSentOffers(long userId) throws IOException {
        try (SqlSession ss = MyBatisDB.connect()) {
            return ss.selectList("tradeMapper.findSentOffers", userId);
        }
    }

    // 제안의 상세 조회
    public static TradeOfferDTO findOfferDetail(long offerId, long userId) throws IOException {
        Map<String, Long> params = new HashMap<>();
        params.put("offerId", offerId);
        params.put("userId", userId);

        try (SqlSession ss = MyBatisDB.connect()) {
            return ss.selectOne("tradeMapper.findOfferDetail", params);
        }
    }
}
