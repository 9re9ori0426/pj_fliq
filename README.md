# FLIQ

**일반판매, 경매, 물물교환을 지원하는 중고거래 웹 서비스**

![FLIQ 홈 배너](src/main/webapp/images/market-hero.png)

FLIQ는 중고 물건의 적정 가격을 정하기 어렵거나, 내가 가진 물건으로 거래하고 싶었던 경험에서 출발한 3인 팀 프로젝트입니다. 가격을 정해 판매하거나 입찰을 받아 거래할 수 있고, 교환을 허용한 상품에는 내 물건을 제안할 수 있습니다. 판매자와 구매 희망자는 상품별 1:1 채팅에서 거래 조건을 조율합니다.

[주요 기능](#주요-기능) · [구현 구조](#구현-구조) · [로컬 실행](#로컬-실행) · [시연 순서](#시연-순서) · [팀원 및 역할](#팀원-및-역할)

## 주요 기능

| 기능 | 이용 흐름 |
| --- | --- |
| 회원·상품 관리 | 회원가입과 로그인 후 일반판매 또는 경매 상품을 등록합니다. 대표 이미지는 한 장 첨부할 수 있으며, 내 상품 관리에서 판매 중인 일반판매 상품을 수정하거나 삭제할 수 있습니다. |
| 상품 탐색 | 상품명이나 설명으로 검색합니다. 전체·일반판매·경매 탭과 카테고리로 상품을 탐색합니다. |
| 일반판매 | 상품 상세에서 등록 가격을 확인하고 모의 결제를 확정합니다. 구매 목록에서 완료 주문과 상세 내용을 확인할 수 있습니다. |
| 경매 | 시작가와 기간(1·2·3주 또는 1개월)을 설정합니다. 입찰자는 현재가, 남은 시간, 입찰 내역을 확인하고 금액을 제출합니다. 마감 시 낙찰·유찰을 확정하며, 낙찰자는 구매 목록에서 낙찰가로 모의 결제를 진행합니다. |
| 물물교환 | 교환을 허용한 상대의 일반판매 상품에 내 일반판매 상품 한 개를 제안합니다. 받은 제안은 수락·거절할 수 있고 보낸 제안은 철회할 수 있습니다. 수락하면 두 상품이 교환 완료로 바뀝니다. |
| 1:1 채팅 | 상품과 구매 희망자 조합마다 판매자와의 채팅방을 재사용합니다. 목록에는 상품과 상대 닉네임을 표시합니다. 거래가 끝난 상품의 기존 대화는 읽기 전용으로 열립니다. |

## 기술 스택

| 영역 | 기술 |
| --- | --- |
| 서버·화면 | Java, Servlet 4.0, JSP, JSTL, HTML, CSS, JavaScript |
| 실행·빌드 | Apache Tomcat 9, Maven Wrapper, WAR |
| 데이터 | Oracle Database, MyBatis 3.5.18, Oracle JDBC |
| 채팅·이미지 | Java WebSocket API 1.1, Cloudinary |
| 개발·협업 | IntelliJ IDEA, Git, GitHub |

## 구현 구조

Servlet이 요청과 로그인 세션을 처리하고, DAO가 MyBatis 매퍼를 통해 Oracle을 조회·갱신합니다. 서버가 조회한 데이터는 JSP에서 렌더링합니다. 대표 이미지 등록 시에는 Cloudinary가 반환한 HTTPS URL을 DB에 저장합니다.

| 경로 | 역할 |
| --- | --- |
| [`src/main/java/com/fliq/fliq`](src/main/java/com/fliq/fliq) | 회원, 상품, 주문, 경매, 교환, 채팅의 Servlet·DAO·DTO |
| [`src/main/resources`](src/main/resources) | MyBatis 매퍼 XML |
| [`src/main/webapp`](src/main/webapp) | JSP, CSS, JavaScript와 Oracle 초기화 SQL |

- **주문** — 서버가 구매 가능 여부와 판매가 또는 낙찰가를 다시 확인합니다. 완료 주문 저장과 상품의 판매 완료 처리를 한 트랜잭션에서 수행합니다. [OrderDAO.java](src/main/java/com/fliq/fliq/product/OrderDAO.java) · [OrderMapper.xml](src/main/resources/OrderMapper.xml)
- **경매** — 첫 입찰은 시작가에 1,000원을 더한 금액부터, 이후 입찰은 최고가에 1,000원을 더한 금액부터 받습니다. 경매 목록과 상세를 조회할 때 만료된 경매의 결과를 반영합니다. 유효 입찰이 있는 진행 중 경매는 판매자가 조기 마감할 수 있으며, 입찰이 없는 진행 중 경매는 내 상품 관리에서 취소할 수 있습니다. [BidMapper.xml](src/main/resources/BidMapper.xml) · [AuctionDAO.java](src/main/java/com/fliq/fliq/auction/AuctionDAO.java)
- **교환** — 수락 시 상품 소유권과 거래 가능 상태를 다시 확인합니다. 두 상품을 교환 완료로 바꾸고, 두 상품에 걸린 다른 대기 제안을 무효로 처리합니다. [TradeOfferDAO.java](src/main/java/com/fliq/fliq/trade/TradeOfferDAO.java) · [TradeMapper.xml](src/main/resources/TradeMapper.xml)
- **채팅** — 브라우저는 HTTP로 텍스트를 전송합니다. 서버가 메시지를 Oracle에 저장한 뒤, 해당 방에 연결된 브라우저에 WebSocket으로 전달합니다. 이력은 방 참여자가 다시 조회할 수 있습니다. [ChatMessageC.java](src/main/java/com/fliq/fliq/chat/ChatMessageC.java) · [ChatSocket.java](src/main/java/com/fliq/fliq/chat/ChatSocket.java)

### 데이터 모델

`PRODUCT`를 중심으로 등록자·카테고리, 대표 이미지, 경매, 주문, 교환 제안, 채팅방을 연결합니다. 경매는 `a_winning_bid_id`로 낙찰 입찰을 참조하고, 주문에는 완료 시점의 금액을 저장합니다. `TRADE_DEAL`은 설계 단계에서 정의한 양측 수령 확인용 테이블입니다. [DDL.sql](src/main/webapp/DDL.sql)

```mermaid
erDiagram
    USERS ||..o{ PRODUCT : "등록"
    CATEGORY ||..o{ PRODUCT : "분류"
    CATEGORY ||--o| CATEGORY_IMAGE : "카테고리 이미지"
    PRODUCT ||--o| PRODUCT_IMAGE : "대표 이미지"
    PRODUCT ||..o| AUCTION : "경매"
    AUCTION ||..o{ BID : "입찰"
    PRODUCT ||..o| ORDERS : "완료 주문"
    PRODUCT ||..o{ TRADE_OFFER : "대상 상품 또는 제공 상품"
    TRADE_OFFER ||..o| TRADE_DEAL : "수령 확인 설계"
    PRODUCT ||..o{ CHAT_ROOM : "상품별 채팅방"
    CHAT_ROOM ||..o{ CHAT_MESSAGE : "대화 이력"
```

## 로컬 실행

JDK 20에서 WAR를 빌드하고 Tomcat 9에 배포합니다. Maven 컴파일 대상은 Java 8이며 DB 스키마는 Oracle 19c 기준입니다. Cloudinary 설정은 대표 이미지를 첨부해 등록할 때 필요합니다.

### 1. 소스 내려받기

```sh
git clone https://github.com/9re9ori0426/pj_fliq.git
cd pj_fliq
```

### 2. Oracle 스키마 준비

빈 스키마에서 [DDL.sql](src/main/webapp/DDL.sql)을 실행합니다. `fk_auc_win_bid`를 추가하는 `ALTER TABLE auction` 문장은 `BID`를 참조하므로 `CREATE TABLE bid` 다음에 실행합니다.

상품 등록에 필요한 카테고리를 한 개 이상 추가합니다. 회원과 상품은 서버 실행 후 화면에서 만들 수 있습니다. [DML.sql](src/main/webapp/DML.sql)에는 기존 시연 DB의 ID에 의존하는 예시가 포함되어 있으므로 새 스키마에서는 필요한 구문을 골라 사용합니다.

```sql
INSERT INTO category (c_id, c_name) VALUES (category_seq.NEXTVAL, '디지털');
COMMIT;
```

### 3. MyBatis와 이미지 설정

`src/main/resources/config.xml`을 만들고 Oracle 서비스 이름, 스키마 계정, 비밀번호를 실행 환경에 맞춰 입력합니다.

```xml
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE configuration PUBLIC "-//mybatis.org//DTD Config 3.0//EN"
    "https://mybatis.org/dtd/mybatis-3-config.dtd">
<configuration>
    <environments default="development">
        <environment id="development">
            <transactionManager type="JDBC"/>
            <dataSource type="POOLED">
                <property name="driver" value="oracle.jdbc.OracleDriver"/>
                <property name="url" value="jdbc:oracle:thin:@//localhost:1521/ORCLPDB1"/>
                <property name="username" value="FLIQ_DB_USER"/>
                <property name="password" value="FLIQ_DB_PASSWORD"/>
            </dataSource>
        </environment>
    </environments>
    <mappers>
        <mapper resource="AuctionMapper.xml"/>
        <mapper resource="BidMapper.xml"/>
        <mapper resource="ChatMapper.xml"/>
        <mapper resource="Mapper.xml"/>
        <mapper resource="OrderMapper.xml"/>
        <mapper resource="ProductMapper.xml"/>
        <mapper resource="TradeMapper.xml"/>
    </mappers>
</configuration>
```

- Oracle Wallet을 사용하는 환경에서는 연결 URL에 TNS 별칭과 Wallet 경로를 지정합니다. 예시 형식은 `jdbc:oracle:thin:@TNS_ALIAS?TNS_ADMIN=/path/to/wallet`입니다.
- 이미지 업로드를 시연하려면 Tomcat 프로세스의 `CLOUDINARY_URL`에 본인 계정의 `cloudinary://API_KEY:API_SECRET@CLOUD_NAME` 값을 설정합니다. DB 접속 정보와 연동 키는 로컬에서 관리합니다.

### 4. 빌드·배포

Windows PowerShell에서는 Maven Wrapper를 다음과 같이 실행합니다.

```powershell
.\mvnw.cmd package
```

macOS와 Linux에서는 `sh ./mvnw package`를 실행합니다. 생성된 `target/FLIQ-1.0-SNAPSHOT.war`를 Tomcat의 `webapps/`에 배포하고 Tomcat을 실행합니다. 기본 포트와 WAR 이름을 사용하면 [FLIQ 홈](http://localhost:8080/FLIQ-1.0-SNAPSHOT/home)에서 접속할 수 있습니다.

## 시연 순서

일반 창과 시크릿 창에서 테스트 계정 두 개로 각각 로그인합니다. 구매와 교환에 사용할 상품은 따로 등록합니다.

1. **일반판매** — 판매자 계정에서 상품을 등록합니다. 다른 계정으로 검색해 상세를 열고 **구매하기 → 결제 화면으로 → 결제하기**를 진행합니다. **내 상품 관리 → 구매 목록**에서 완료 주문을 엽니다.
2. **경매** — 판매자 계정에서 경매를 등록합니다. 다른 계정으로 상세 화면의 최소 입찰가를 확인하고 입찰합니다. 판매자가 **경매 마감**을 누르면 낙찰자의 **구매 목록**에서 모의 결제를 진행할 수 있습니다.
3. **물물교환** — 두 계정에 일반판매 상품을 하나씩 등록하고, 받을 상품에 교환을 허용합니다. 상대 계정이 자기 상품을 골라 제안을 보내면 등록자가 **물물교환 → 받은 제안**에서 수락합니다.
4. **채팅** — 거래 가능한 상품에서 **채팅하기**를 누르고 판매자는 **채팅방** 메뉴에서 같은 대화를 엽니다. 두 창에서 메시지를 주고받고 새로고침 후에도 이력이 표시되는지 확인합니다.

## 팀원 및 역할

| 팀원 | 담당 |
| --- | --- |
| 김주원 | 회원가입·로그인, 경매 입찰·마감·취소, 모의 결제 |
| 박현근 | 상품 등록·검색·카테고리, 일반판매 상품 수정·삭제, 구매 목록과 화면 UI/UX |
| 임대원 (팀장) | Oracle 스키마 설계, 물물교환 제안 및 상태 처리, 1:1 실시간 채팅, 기능 통합 |

## 후속 과제

현재 주문 흐름은 로컬 시연용 모의 결제입니다. 초기 설계에서 정의한 양측 수령 확인과 경매 상품의 교환 참여는 교환의 확장 범위입니다. 발표 자료에서는 결제사 연동과 승인·취소·환불, 계정·거래 데이터 보호, 운영 환경 배포·모니터링·DB 복구를 후속 과제로 정리했습니다.
