package com.fliq.fliq.trade;

import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;

@AllArgsConstructor
@NoArgsConstructor
@Data
public class TradeOfferDTO {
    // trade_offer 테이블
    private long to_id;
    private long to_target_product_id;   // 교환 물품 id
    private long to_offered_product_id;  // 제안 물품 id
    private long to_sender_id;      // 제안 유저 id
    private long to_receiver_id;    // 교환 유저 id
    private String to_status;   // 교환 제안 상태 [PENDING, ACCEPTED, REJECTED, WITHDRAWN, INVALID]
    private String to_created_at;   // 제안 제출 시각
    private String to_resolved_at;  // 수락/거절/철회/무효 반영 시각
    // 교환 상세 정보
    private String target_title;    // 교환 물품
    private String offered_title;   // 제안 물품
    private String sender_nickname;     // 제안자
    private String receiver_nickname;   // 교환자
    private String status_label;    // 교환 상태
    private String target_image;
    private String offered_image;
    private long target_price;
    private long offered_price;
}
