package com.fliq.fliq.product;

import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;

@AllArgsConstructor
@NoArgsConstructor
@Data
public class OrderDTO {
   private long o_id;
   private long o_product_id;
   private long o_buyer_id;
   private long o_total_amount;
   private String p_title;
   private String p_description;
   private String pi_storage;
   private String purchase_date;
   // 구매 목록에서 완료 주문과 낙찰 항목을 구분한다.
   private String entry_type;
   private Long trade_offer_id;
}
