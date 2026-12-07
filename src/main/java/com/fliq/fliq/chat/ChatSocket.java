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

@ServerEndpoint(
        value = "/ws/chat/{roomId}",
        configurator = ChatSocket.LoginConfigurator.class
)

public class ChatSocket {
    private static final Map<Session, Long> connectedRooms = new ConcurrentHashMap<>();

    public static class LoginConfigurator extends ServerEndpointConfig.Configurator {
        @Override
        public void modifyHandshake(ServerEndpointConfig config, HandshakeRequest request, HandshakeResponse response) {
            HttpSession httpSession = (HttpSession) request.getHttpSession();

            if (httpSession != null) {
                Object user = httpSession.getAttribute("user");
                if (user instanceof SignupDTO) {
                    config.getUserProperties().put("loginUser", user);
                }
            }
        }
    }

    @OnOpen
    public void onOpen(Session socket, EndpointConfig config, @PathParam("roomId") long roomId) throws IOException {
        SignupDTO user = (SignupDTO) config.getUserProperties().get("loginUser");

        if (user == null || !ChatRoomDAO.isParticipant(roomId, user.getU_id())) {
            socket.close(new CloseReason(
                    CloseReason.CloseCodes.VIOLATED_POLICY,
                    "Chat room access denied"
            ));
            return;
        }

        connectedRooms.put(socket, roomId);
    }

    @OnClose
    public void onClose(Session socket) {
        connectedRooms.remove(socket);
    }

    public static void broadcast(long roomId, String json) {
        connectedRooms.forEach((socket, connectedRoomId) -> {
            if (connectedRoomId == roomId && socket.isOpen()) {
                socket.getAsyncRemote().sendText(json);
            }
        });
    }
}