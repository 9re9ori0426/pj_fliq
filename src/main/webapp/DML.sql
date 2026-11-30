-- DML : SELECT, INSERT, UPDATE, DELETE

-- USERS 테이블 Sample Data
select * from users;
insert into USERS values (USERS_SEQ.nextval, 'user1@fliq.com', 'user1password', 'user1');
insert into USERS values (USERS_SEQ.nextval, 'user2@fliq.com', 'user2password', 'user2');
insert into USERS values (USERS_SEQ.nextval, 'user3@fliq.com', 'user3password', 'user3');

-- CATEGORY 테이블 Sample Data
insert into CATEGORY values (CATEGORY_SEQ.nextval, 'category1');
insert into CATEGORY values (CATEGORY_SEQ.nextval, 'category2');
insert into CATEGORY values (CATEGORY_SEQ.nextval, 'category3');

-- PRODUCT 테이블 Sample Data
insert into PRODUCT (P_ID, P_USERS_ID, P_CATEGORY_ID, P_SALE_TYPE, P_TITLE, P_SALE_PRICE)
select PRODUCT_SEQ.nextval, u.u_id, c.c_id, 'SALE', 'product6', 1111
from users u cross join category c
where u.U_EMAIL = 'user1@fliq.com' and c.C_NAME = 'category1';
update product set P_TITLE = 'user1_product' where P_USERS_ID = 21;
insert into PRODUCT (P_ID, P_USERS_ID, P_CATEGORY_ID, P_SALE_TYPE, P_TITLE, P_SALE_PRICE)
select PRODUCT_SEQ.nextval, u.u_id, c.c_id, 'SALE', 'product7', 2222
from users u cross join category c
where u.U_EMAIL = 'user2@fliq.com' and c.C_NAME = 'category2';
update product set P_TITLE = 'user2_product' where P_USERS_ID = 22;
insert into PRODUCT (P_ID, P_USERS_ID, P_CATEGORY_ID, P_SALE_TYPE, P_TITLE, P_SALE_PRICE)
select PRODUCT_SEQ.nextval, u.u_id, c.c_id, 'SALE', 'product8', 33
from users u cross join category c
where u.U_EMAIL = 'user3@fliq.com' and c.C_NAME = 'category3';

-- CHAT_ROOM 테이블 sample data
insert into CHAT_ROOM (cr_id, CR_PRODUCT_ID, CR_SELLER_ID, CR_BUYER_ID)
values (CHAT_ROOM_SEQ.nextval, 23, 21, 22);

-- CHAT_MESSAGE 테이블 sample data
insert into CHAT_MESSAGE (cm_id, CM_CHAT_ROOM_ID, CM_SENDER_ID, CM_TEXT_BODY)
values (CHAT_ROOM_SEQ.nextval, 1, 21, '아직 판매하시나요?');

<<<<<<< HEAD
SELECT p.p_id, p.p_title, p.p_users_id, u.u_email, u.u_nickname
FROM product p
-- 상품에 저장된 판매자 번호로 회원 정보를 조회한다.
         JOIN users u ON u.u_id = p.p_users_id
WHERE p.p_title = 'hg1 판매자 연동 확인'
ORDER BY p.p_id DESC;

-- 경매페이지 확인용 상품(경매태그)더미데이터
INSERT INTO product (
    p_id, p_users_id, p_category_id, p_sale_type,
    p_title, p_description, p_sale_price
)
SELECT product_seq.NEXTVAL, u.u_id, c.c_id, 'AUCTION',
       '오타니 친필싸인카드', '테스트용 더미데이터', 0
FROM users u
         CROSS JOIN category c
WHERE u.u_email = 'email'
  AND c.c_name = '스타굿즈';

-- 경매 연결확인용 위상품과 연결된 경매 더미데이터
INSERT INTO auction (
    a_id, a_product_id, a_start_price,
    a_period_code, a_start_at, a_end_at
) VALUES (
             auction_seq.NEXTVAL,              -- 새 경매 번호
             61,                               -- 오타니 사인카드의 상품 번호
             10000,                            -- 시작가 10,000원
             'M1',
             SYSTIMESTAMP,
             SYSTIMESTAMP + INTERVAL '1' MONTH
         );
=======
-- SELECT p.p_id, p.p_title, p.p_users_id, u.u_email, u.u_nickname
-- FROM product p
-- -- 상품에 저장된 판매자 번호로 회원 정보를 조회한다.
--          JOIN users u ON u.u_id = p.p_users_id
-- WHERE p.p_title = 'hg1 판매자 연동 확인'
-- ORDER BY p.p_id DESC;
>>>>>>> ad2c5cafe660aa9a2e0d73367f634be899e83338
