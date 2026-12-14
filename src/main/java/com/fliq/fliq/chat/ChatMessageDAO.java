package com.fliq.fliq.chat;

import com.fliq.fliq.MyBatisDB;
import org.apache.ibatis.session.SqlSession;

import javax.servlet.http.HttpServletRequest;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

public class ChatMessageDAO {
    // roomId로 채팅들을 읽고 messages에 실어서 loadChatRoom에서 받음
    public static void loadMessages(HttpServletRequest request, long roomId) {
        try (SqlSession ss = MyBatisDB.connect()) {
            // roomId로 메시지들 찾아서 조회
            List<ChatMessageDTO> messages = ss.selectList("chatMapper.findChatMessageByRoomId", roomId);

            request.setAttribute("messages", messages);
        }
        catch (Exception e) {
            e.printStackTrace();
        }
    }

    // 메시지 받은거 insert하고 조회해서 넘김
    public static void saveMessage(HttpServletRequest request, long senderId) {
        long roomId = Long.parseLong(request.getParameter("roomId"));
        String textBody = request.getParameter("textBody");
        Map<String, Object> params = new HashMap<>();
        params.put("roomId", roomId);
        params.put("senderId", senderId);
        params.put("textBody", textBody);

        try (SqlSession ss = MyBatisDB.connect()) {
            // 메시지 만들기
            if (ss.insert("chatMapper.makeMessage", params) != 1) {
                return;
            }
            // 만든 messageId로 메시지 정보 조회 및 저장
            ChatMessageDTO savedMessage = ss.selectOne("chatMapper.findChatMessageByMessageId", params.get("messageId"));
            ss.commit();
            request.setAttribute("savedMessage", savedMessage);
        }
        catch (Exception e) {
            e.printStackTrace();
        }
    }

    public static boolean isParticipant(long roomId, long userId) {
        Map<String, Long> params = new HashMap<>();
        params.put("roomId", roomId);
        params.put("userId", userId);

        try (SqlSession ss = MyBatisDB.connect()) {
            Long checkRoomId = ss.selectOne("chatMapper.checkParticipant", params);
            return checkRoomId != null;
        }
        catch (Exception e) {
            e.printStackTrace();
            return false;
        }
    }
}
