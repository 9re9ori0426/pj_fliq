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
    private Long a_start_price; // 경매상품의 시작가 보여주기
    private Long a_highest_bid; // 경매상품의 최고가 보여주기
}