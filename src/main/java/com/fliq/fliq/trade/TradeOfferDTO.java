package com.fliq.fliq.trade;

import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;

@AllArgsConstructor
@NoArgsConstructor
@Data
public class TradeOfferDTO {
    private long to_id;
    private long to_target_product_id;   // 교환대상 물품
    private long to_offered_product_id;  // 교환제안 물품
    private long to_sender_id;      // 교환제안 유저
    private long to_receiver_id;    // 교환대상 유저
    private String to_status;   // 교환 제안 상태 [PENDING, ACCEPTED, REJECTED, WITHDRAWN, INVALID]
    private String to_created_at;   // 제안 제출 시각
    private String to_resolved_at;  // 수락/거절/철회/무효 반영 시각
}
