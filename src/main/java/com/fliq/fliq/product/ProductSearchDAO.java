package com.fliq.fliq.product;

import com.fliq.fliq.MyBatisDB;
import org.apache.ibatis.session.SqlSession;

import javax.servlet.http.HttpServletRequest;
import java.io.IOException;
import java.util.ArrayList;
import java.util.List;

public class ProductSearchDAO {

    public static final ProductSearchDAO PDAO = new ProductSearchDAO();
    private ProductSearchDAO() {
    }

    public void listProducts(HttpServletRequest request, boolean saleOnly) throws IOException {
        SqlSession ss = MyBatisDB.connect();

        try {
            // 선택한 분류 번호를 목록 매퍼에 넘긴다.
            String categoryId = request.getParameter("categoryId");
            List<ProductSearchDTO> products;

            // 일반판매 메뉴에서 들어오면 일반판매 상품만 조회한다.
            if (saleOnly) {
                products = ss.selectList("productMapper.getSaleProducts", categoryId);
            } else {
                products = ss.selectList("productMapper.getAllProducts", categoryId);
            }

            request.setAttribute("products", products);
        } finally {
            ss.close();
        }
    }

    public void listMyProducts(HttpServletRequest request, long sellerId) throws IOException {
        SqlSession ss = MyBatisDB.connect();

        try {
            // 컨트롤러가 넘긴 로그인 회원 번호로 그 회원의 상품을 조회한다.
            List<ProductSearchDTO> products =
                    ss.selectList("productMapper.getMyProducts", sellerId);

            // 기존 JSP가 ${products}로 조회 결과를 읽는다.
            request.setAttribute("products", products);
        } finally {
            ss.close();
        }
    }

    public void searchProducts(HttpServletRequest request) throws IOException {
        String keyword = request.getParameter("keyword");
        // 검색어 없이 검색한 경우 빈 목록 전달
        if (keyword == null) {
            keyword = "";
        }
        keyword = keyword.trim();

        List<ProductSearchDTO> products = new ArrayList<>();

        if (!keyword.isEmpty()) {
            // 검색어 앞뒤에 %를 붙여 상품명이나 설명의 중간에 있는 단어도 찾는다.
            String pattern = "%" + keyword + "%";
            SqlSession ss = MyBatisDB.connect();
            try {
                // 매퍼 ID는 namespace.selectId 형식이다. pattern은 SQL의 #{pattern}에 전달한다.
                products = ss.selectList("productMapper.searchProducts", pattern);
            } finally {
                // 조회 중 예외가 발생해도 세션은 닫는다.
                ss.close();
            }
        }

        // ProductSearchC가 검색 결과 JSP로 forward할 때 사용하는 요청 속성이다.
        request.setAttribute("keyword", keyword);
        request.setAttribute("products", products);
        // 현재 검색으로 조회한 상품 수를 결과 화면에 전달한다.
        request.setAttribute("resultCount", products.size());
    }
}