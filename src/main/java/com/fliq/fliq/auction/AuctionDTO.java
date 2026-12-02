package com.fliq.fliq.auction;

import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;

@Data
@AllArgsConstructor
@NoArgsConstructor
public class AuctionDTO {
    // 상품 정보
    private long p_id;
    private long p_users_id;
    private String p_title;
    private String p_description;
    private String p_sale_status;
    private String pi_storage;
    private String c_name;

    // 경매 정보
    private long a_id;
    private long a_start_price;
    private String a_period_code;
    private String a_status;

    // 조회할 때 계산하는 값
    private long a_current_price;
    private int a_bid_count;
    private String a_open;
    private String a_end_at_text;
    private long a_left_seconds;

    // 낙찰 및 구매 정보
    private Long a_winner_id;
    private Long a_winning_price;
    private Long a_order_id;

    // 교환여부와 경매 시작날짜 넘기기
    private String p_trade_ok;
    private String a_start_at_text;

    // 최소 입찰금액 (현재 경매가격 + 1000원)
    public long getMinBid() {
        return a_current_price + 1000L;
    }
}
