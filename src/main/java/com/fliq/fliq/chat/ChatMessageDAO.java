package com.fliq.fliq.chat;

import com.fliq.fliq.MyBatisDB;
import org.apache.ibatis.session.SqlSession;

import javax.servlet.http.HttpServletRequest;
import java.util.List;

public class ChatMessageDAO {
    // roomId로 채팅들을 읽고 messages에 실어서 loadChatRoom에서 받음
    public static void loadMessages(HttpServletRequest request, long roomId) {
        try (SqlSession ss = MyBatisDB.connect()) {
            List<ChatMessageDTO> messages = ss.selectList("chatMapper.findChatMessage", roomId);

            request.setAttribute("messages", messages);
        }
        catch (Exception e) {
            e.printStackTrace();
        }
    }
}
