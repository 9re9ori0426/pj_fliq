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
}