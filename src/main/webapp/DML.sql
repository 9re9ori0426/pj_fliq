-- DML : INSERT, UPDATE, DELETE

-- USERS 테이블 Sample Data
insert into USERS
values (USERS_SEQ.nextval, 'user1@fliq.com', 'user1password', 'user1');
update users
set U_PASSWORD = 'user1pw'
where U_NICKNAME = 'user1';
update USERS
set U_NICKNAME = 'dw1'
where U_NICKNAME = 'user1';
update USERS
set U_PASSWORD = 'dw1pw'
where U_NICKNAME = 'dw1';
update USERS set U_NICKNAME = 'dw' where U_EMAIL = 'user1@fliq.com';
update USERS set U_PASSWORD = 'dwpw' where U_NICKNAME = 'dw';
insert into USERS
values (USERS_SEQ.nextval, 'user2@fliq.com', 'user2password', 'user2');
update USERS
set U_PASSWORD = 'user2pw'
where U_NICKNAME = 'user2';
update USERS
set U_NICKNAME = 'dw2'
where U_NICKNAME = 'user2';
update USERS
set U_PASSWORD = 'dw2pw'
where U_NICKNAME = 'dw2';
update USERS set U_NICKNAME = 'ds', U_PASSWORD = 'dspw' where U_EMAIL = 'user2@fliq.com';
insert into USERS
values (USERS_SEQ.nextval, 'user3@fliq.com', 'user3password', 'user3');
update USERS
set U_PASSWORD = 'user3pw'
where U_NICKNAME = 'user3';
update USERS
set U_NICKNAME = 'dw3'
where U_NICKNAME = 'user3';
update USERS
set U_PASSWORD = 'dw3pw'
where U_NICKNAME = 'dw3';

-- CATEGORY 테이블 Sample Data
insert into CATEGORY
values (CATEGORY_SEQ.nextval, 'category1');
insert into CATEGORY
values (CATEGORY_SEQ.nextval, 'category2');
insert into CATEGORY
values (CATEGORY_SEQ.nextval, 'category3');

-- 경매페이지 확인용 상품(경매태그)더미데이터
INSERT INTO product (p_id, p_users_id, p_category_id, p_sale_type,
                     p_title, p_description, p_sale_price)
SELECT product_seq.NEXTVAL,
       u.u_id,
       c.c_id,
       'AUCTION',
       '오타니 친필싸인카드',
       '테스트용 더미데이터',
       0
FROM users u
         CROSS JOIN category c
WHERE u.u_email = 'email'
  AND c.c_name = '스타굿즈';

-- 경매 연결확인용 위상품과 연결된 경매 더미데이터
INSERT INTO auction (a_id, a_product_id, a_start_price,
                     a_period_code, a_start_at, a_end_at)
VALUES (auction_seq.NEXTVAL, -- 새 경매 번호
        61, -- 오타니 사인카드의 상품 번호
        10000, -- 시작가 10,000원
        'M1',
        SYSTIMESTAMP,
        SYSTIMESTAMP + INTERVAL '1' MONTH);

-- chat sample data
insert into PRODUCT (P_ID, P_USERS_ID, P_CATEGORY_ID, P_SALE_TYPE, P_TITLE, P_SALE_PRICE)
select PRODUCT_SEQ.nextval, u.u_id, c.c_id, 'SALE', 'user1_sale', 1111
from users u
         cross join category c
where u.U_EMAIL = 'user1@fliq.com'
  and c.C_NAME = '여성의류';
insert into PRODUCT (P_ID, P_USERS_ID, P_CATEGORY_ID, P_SALE_TYPE, P_TITLE, P_SALE_PRICE)
select PRODUCT_SEQ.nextval, u.u_id, c.c_id, 'SALE', 'user2_sale', 1111
from users u
         cross join category c
where u.U_EMAIL = 'user2@fliq.com'
  and c.C_NAME = '여성의류';

-- CHAT_ROOM 테이블 sample data
insert into CHAT_ROOM (cr_id, CR_PRODUCT_ID, CR_SELLER_ID, CR_BUYER_ID)
values (CHAT_ROOM_SEQ.nextval, 142, 21, 22);

-- CHAT_MESSAGE 테이블 sample data
insert into CHAT_MESSAGE (cm_id, CM_CHAT_ROOM_ID, CM_SENDER_ID, CM_TEXT_BODY)
values (CHAT_MESSAGE_SEQ.nextval, 23, 21, '아직 판매하시나요?');

-- product categroy data add
INSERT into category (c_id, c_name)
values (category_seq.NEXTVAL, '신발');
INSERT into category (c_id, c_name)
values (category_seq.NEXTVAL, '가방/잡화');
INSERT into category (c_id, c_name)
values (category_seq.NEXTVAL, '가구/인테리어');
INSERT into category (c_id, c_name)
values (category_seq.NEXTVAL, '스포츠/레저');
INSERT into category (c_id, c_name)
values (category_seq.NEXTVAL, '도서/음반');
INSERT into category (c_id, c_name)
values (category_seq.NEXTVAL, '기타');

-- Trade sample data
insert into PRODUCT (P_ID, P_USERS_ID, P_CATEGORY_ID, P_SALE_TYPE, P_TITLE, P_SALE_PRICE, P_TRADE_OK)
select PRODUCT_SEQ.nextval,
       u.u_id,
       c.c_id,
       'SALE',
       'user1_trade',
       1111,
       'Y'
from users u
         cross join category c
where u.U_NICKNAME = 'user1'
  and c.C_NAME = '기타';
insert into PRODUCT (P_ID, P_USERS_ID, P_CATEGORY_ID, P_SALE_TYPE, P_TITLE, P_SALE_PRICE, P_TRADE_OK)
select PRODUCT_SEQ.nextval,
       u.u_id,
       c.c_id,
       'SALE',
       'user2_trade',
       2222,
       'Y'
from users u
         cross join category c
where u.U_NICKNAME = 'user2'
  and c.C_NAME = '기타';
