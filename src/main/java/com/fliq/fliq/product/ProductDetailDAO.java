package com.fliq.fliq.product;

import com.fliq.fliq.MyBatisDB;
import org.apache.ibatis.session.SqlSession;

import javax.servlet.http.HttpServletRequest;
import java.io.IOException;

public class ProductDetailDAO {

    public static final ProductDetailDAO LDAO = new ProductDetailDAO();

    private ProductDetailDAO() {
    }

    public void selectProductDetail(HttpServletRequest request, long productId)
            throws IOException {
        SqlSession ss = MyBatisDB.connect();

        try {
            ProductDetailDTO product =
                    ss.selectOne("productMapper.selectProductDetail", productId);

            request.setAttribute("product", product);
        } finally {
            ss.close();
        }
    }

    public ProductDetailDTO getMyEditableProduct(ProductDetailDTO key)
            throws IOException {
        try (SqlSession ss = MyBatisDB.connect()) {
            return ss.selectOne("productMapper.getMyEditableProduct", key);
        }
    }

    public boolean saveMyProduct(ProductDetailDTO product, boolean delete)
            throws IOException {
        String statement = "productMapper.updateMyProduct";

        if (delete) {
            statement = "productMapper.deleteMyProduct";
        }

        try (SqlSession ss = MyBatisDB.connect()) {
            // 상품 번호와 회원 번호가 일치해 한 행이 변경됐을 때만 저장한다.
            if (ss.update(statement, product) == 1) {
                if (delete) {
                    ss.update("tradeMapper.invalidatePendingOffers", product.getP_id());
                }

                ss.commit();
                return true;
            }
            return false;
        }
    }
}