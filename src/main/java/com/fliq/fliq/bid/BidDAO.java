package com.fliq.fliq.bid;

import com.fliq.fliq.MyBatisDB;
import org.apache.ibatis.session.SqlSession;

import java.io.IOException;
import java.util.HashMap;
import java.util.Map;
import com.fliq.fliq.signup.SignupDTO;
import javax.servlet.http.HttpServletRequest;

public class BidDAO {

    public static final BidDAO BDAO = new BidDAO();

    private BidDAO() {
    }

    // 입찰하기
    public long insertBid(HttpServletRequest request) throws IOException {
        long productId = Long.parseLong(request.getParameter("productId"));
        long amount = Long.parseLong(request.getParameter("amount"));
        SignupDTO user = (SignupDTO) request.getSession().getAttribute("user");

        Map<String, Long> param = new HashMap<>();
        param.put("productId", productId);
        param.put("bidderId", user.getU_id());
        param.put("amount", amount);

        try (SqlSession sqlS = MyBatisDB.connect()) {
            sqlS.insert("bidSql.insertBid", param);
            sqlS.commit();
        } catch (Exception e) {
            e.printStackTrace();
        }
        return productId;
    }
}