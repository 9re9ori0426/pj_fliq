package com.fliq.fliq.chat;

import com.fliq.fliq.signup.SignupDTO;

import javax.servlet.http.HttpSession;
import javax.websocket.*;
import javax.websocket.server.HandshakeRequest;
import javax.websocket.server.PathParam;
import javax.websocket.server.ServerEndpoint;
import javax.websocket.server.ServerEndpointConfig;
import java.io.IOException;
import java.util.Map;
import java.util.concurrent.ConcurrentHashMap;
// HttpSession은 누가 로그인했는지 확인할 때 쓰고, WebSocket의 Session은 어느 브라우저에 메시지를 보낼지 관리
// 지금 어느 브라우저가 어느 채팅방을 보고 있는지 기억했다가, 저장된 메시지가 생기면 그 방을 보고 있는 브라우저들에게 전달
// 1. 채팅방에 들어갈 때 : 연결 만듬
// 각 브라우저 -> WebSocket 연결 요청 -> ChatSocket이 로그인과 방 참여 여부 확인 -> 각 연결을 23번 방에 등록
// 2. user1이 메시지를 보낼 때 : 저장된 연결 사용
// user1의 브라우저 -> fetch() -> ChatMessageC.doPost() -> DAO가 DB에 저장하고 커밋
// -> ChatSocket.broadcast(23,json)으로 user1과 user2의 브라우저에 json 전달

// 이 클래스가 WebSOcket 연결을 처리한다고 알려주는 어노테이션
// 핸드셰이크
// 연결 주소 형태, 연결 시작할 때 사용할 클래스 지정해서 Tomcat에 알려줌
@ServerEndpoint(
        value = "/ws/chat/{roomId}",
        configurator = ChatSocket.LoginConfigurator.class
)

// 연결 확인, 등록, 메시지 전달
public class ChatSocket {
    // <WebSocket 연결, 방 번호> 보관
    // Session은 브라우저와 서버 사이에 열린 WebSocket 연결 하나, 탭 별로 따로 등록
    private static final Map<Session, Long> connectedRooms = new ConcurrentHashMap<>();

    // 기존 로그인 기능과 새 WebSocket 연결 이어줌
    // Tomcat이 연결을 준비할 때 실행하는 동작 정의
    public static class LoginConfigurator extends ServerEndpointConfig.Configurator {
        // 기존의 클래스 재정의, Tomcat이 연결을 준비할 때 호출
        // 연결을 시작한 브라우저의 로그인 세션 가져오기
        // config : 연결 준비 단계 설정 (로그인 세션), request : 브라우저가 보낸 연결 요청 (회원 정보), response : 그 요청에 대한 응답
        @Override
        public void modifyHandshake(ServerEndpointConfig config, HandshakeRequest request, HandshakeResponse response) {
            // 기존의 Http 로그인 세션 가져오기
            HttpSession httpSession = (HttpSession) request.getHttpSession();

            // 기존 세션 있을 때만 회원 정보 객체 얻고, loginUser라는 이름으로 담기
            if (httpSession != null) {
                Object user = httpSession.getAttribute("user");
                if (user instanceof SignupDTO) {
                    config.getUserProperties().put("loginUser", user);
                }
            }
        }
    }

    // WebSocket 연결 상태에 따라 Tomcat이 자동으로 호출
    // 채팅방을 열고 브라우저가 WebSocket으로 연결하면 실행
    // 세션, 설정, 채팅방 번호 받아서 실행
    @OnOpen
    public void onOpen(Session socket, EndpointConfig config, @PathParam("roomId") long roomId) throws IOException {
        // 아까 loginUser로 저장했던 로그인 정보를 user로 받음
        SignupDTO user = (SignupDTO) config.getUserProperties().get("loginUser");

        // 로그인 정보를 얻지 못했거나 참여자가 아닌 경우, 연결을 닫고 return
        if (user == null || !ChatRoomDAO.isParticipant(roomId, user.getU_id())) {
            socket.close(new CloseReason(
                    // 정책 위반 (종료 코드/이유)
                    CloseReason.CloseCodes.VIOLATED_POLICY,
                    "Chat room access denied"
            ));
            return;
        }

        // 이 연결과 채팅방 번호 저장
        connectedRooms.put(socket, roomId);
    }

    // 브라우저가 채팅방을 떠나 WebSocket 연결이 닫히면 실행
    // 저장된 연결 지우기
    @OnClose
    public void onClose(Session socket) {
        connectedRooms.remove(socket);
    }

//    @OnMessage
//    브라우저가 socket.send()로 서버에 보낼 때 실행하는 메소드
//    하지만 지금은 브라우저가 fetch()로 보내고 ChatMessageC.doPost()가 받아서 저장하므로 필요X

    // DB에 메시지 저장하고 커밋, ChatMessageC(컨트롤러)가 직접 호출
    // 방번호와 json 문자열 받음
    public static void broadcast(long roomId, String json) {
        // 현재 바라보는 브라우저 연결과 그 연결에 등록된 방번호에 동작
        // ex) broadcast(23,json) -> 23번방에 연결된 user1과 user2의 창에는 보내고 45번 방은 건너뛰기.
        // json이 도착한 브라우저에서는 chatRoom.js에 등록한 WebSocket message 이벤트가 실행되고 event.data에서 json을 읽어 말풍선을 추가.
        connectedRooms.forEach((socket, connectedRoomId) -> {
            // 그 브라우저가 보는 방과 방금 메시지가 저장된 방이 같은지 비교, 아직 열려있는지 확인
            if (connectedRoomId == roomId && socket.isOpen()) {
                // Async : 전송이 끝날 때까지 이 메소드에서 기다리지 않는 방식
                socket.getAsyncRemote().sendText(json);
            }
        });
    }
}