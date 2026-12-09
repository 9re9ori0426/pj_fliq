package com.fliq.fliq.product;

import com.fliq.fliq.MyBatisDB;
import org.apache.ibatis.session.SqlSession;

import javax.servlet.http.HttpServletRequest;
import java.io.IOException;
import java.util.List;

public class OrderDAO {
    public static boolean purchase(OrderDTO order) throws IOException {
        // 상품 변경과 주문 저장에 같은 DB세션을 사용
        try (SqlSession ss = MyBatisDB.connect()) {
            if (ss.update("orderMapper.markProductSold", order) != 1) {
                return false;
            }
            if (ss.insert("orderMapper.insertPurchaseOrder",order) != 1) {
                ss.rollback();
                return false;
            }
                ss.update("tradeMapper.invalidatePendingOffers", order.getO_product_id());
                // 두작업이 모두 성공 했을떄 저장이 확정
                ss.commit();
            return true;
        }
    }

    // 결제 화면에 표시할 구매 가능 상품과 확정 금액을 조회해주는 로직
    public static OrderDTO findPurchasable(long productId, long buyerId) throws IOException {
        OrderDTO key = new OrderDTO();
        key.setO_product_id(productId);
        key.setO_buyer_id(buyerId);

        try (SqlSession ss = MyBatisDB.connect()) {
            return ss.selectOne("orderMapper.findPurchasable", key);
        }
    }

    public static List<OrderDTO> findMyPurchase(long buyerId) throws IOException {
        // 조회가 끝나거나 예외가 나면 세션을 닫는다.
        try (SqlSession ss = MyBatisDB.connect()) {
            return ss.selectList("orderMapper.findMyPurchases", buyerId);
        }
    }
    public static OrderDTO findMYPurchaseDetail(long orderId,long buyerId) throws IOException {
        OrderDTO key =new OrderDTO();

        key.setO_id(orderId);
        key.setO_buyer_id(buyerId);
        try(SqlSession ss = MyBatisDB.connect()) {
            return ss.selectOne("orderMapper.findMyPurchaseDetail", key);

        }
    }
}
