package com.fliq.fliq.chat;

import com.fliq.fliq.MyBatisDB;
import org.apache.ibatis.session.SqlSession;

import javax.servlet.http.HttpServletRequest;
import java.util.*;

public class ChatRoomDAO {
    // userId로 채팅방들의 정보를 찾고 rooms로 넘겨서 ChatRoomC에서 받음
    public static void findChatRooms(HttpServletRequest request, long userId) {
        try (SqlSession ss = MyBatisDB.connect()) {
            Map<String, Long> param = new HashMap<>();
            param.put("userId", userId);

            List<ChatRoomDTO> rooms = ss.selectList("chatMapper.findChatRoom", param);

            request.setAttribute("rooms", rooms);
        } catch (Exception e) {
            e.printStackTrace();
        }
    }

    // userId랑 roomId를 받고 특정 채팅방을 찾아서 채팅들을 읽고 chatMessageC로 보냄
    public static void loadChatRoom(HttpServletRequest request, long userId, long roomId) {
        Map<String, Long> params = new HashMap<>();
        params.put("userId", userId);
        params.put("roomId", roomId);

        try (SqlSession ss = MyBatisDB.connect()) {
            ChatRoomDTO room = ss.selectOne("chatMapper.findChatRoom", params);

            // 방이 없으면 채팅 조회로 안 넘어가게
            if (room == null) {
                return;
            }

            request.setAttribute("room", room);
            ChatMessageDAO.loadMessages(request, roomId);
        }
        catch (Exception e) {
            e.printStackTrace();
        }
    }

<<<<<<< HEAD
=======

>>>>>>> 47a1d51fbb461f82bb22f92827856525941486fd
}

