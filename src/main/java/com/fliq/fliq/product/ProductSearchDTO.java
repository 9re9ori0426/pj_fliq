package com.fliq.fliq.product;

import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;

@Data
@AllArgsConstructor
@NoArgsConstructor
public class ProductSearchDTO {
    private long p_id;
    private String p_title;
    private String p_sale_type;
    private long p_sale_price;
    private String p_sale_status; // 내 상품에서 관리 메뉴를 표시할지 확인한다.
    private String pi_storage;
    private String a_end_at_text; // 화면호버시 경매 끝나는시간 표시를 위해 가져옴
    private Long a_highest_bid; // 경매상품의 최고가 보여주기
    private String a_status;
    // 조회 시점에 입찰할 수 있는 경매이면 Y를 담는다.
    private String a_open;
    private String p_trade_ok;    // 상품 등록 시 선택한 교환 허용 여부(Y/N)
    private Long a_start_price;   // 일반판매 상품에는 경매 시작가가 없어서 null을 받을 수 있게 한다.
    private int a_bid_count;      // 해당 경매에 등록된 입찰 건수
}
