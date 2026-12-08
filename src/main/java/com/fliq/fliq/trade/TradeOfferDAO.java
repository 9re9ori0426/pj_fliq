package com.fliq.fliq.trade;

import com.fliq.fliq.MyBatisDB;
import com.fliq.fliq.product.ProductDetailDTO;
import org.apache.ibatis.session.SqlSession;

import java.util.List;

public class TradeOfferDAO {
    public static ProductDetailDTO findSaleProduct(long productId) {
        try (SqlSession ss = MyBatisDB.connect()) {
            return ss.selectOne("productMapper.selectProductDetail", productId);
        }
        catch (Exception e) {
            e.printStackTrace();
            return null;
        }
    }

    public static List<ProductDetailDTO> findMyAvailableProducts(long userId) {
        try (SqlSession ss = MyBatisDB.connect()) {
            return ss.selectList("tradeMapper.findMyAvailableProducts", userId);
        }
        catch (Exception e) {
            e.printStackTrace();
            return null;
        }
    }
}
