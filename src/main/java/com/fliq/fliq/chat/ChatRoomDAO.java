package com.fliq.fliq.chat;

import com.fliq.fliq.MyBatisDB;
import org.apache.ibatis.session.SqlSession;

import javax.servlet.http.HttpServletRequest;
import java.util.*;

public class ChatRoomDAO {
    // userId로 채팅방들의 정보를 찾고 rooms로 넘겨서 ChatRoomC에서 받음
    public static void findChatRooms(HttpServletRequest request, long userId) {
        try (SqlSession ss = MyBatisDB.connect()) {
            // map으로 파라미터 값 받기
            Map<String, Long> param = new HashMap<>();
            param.put("userId", userId);

            // userId만으로 채팅방들 찾아오기
            List<ChatRoomDTO> rooms = ss.selectList("chatMapper.findChatRoom", param);

            request.setAttribute("rooms", rooms);
        } catch (Exception e) {
            e.printStackTrace();
        }
    }

    // userId랑 roomId를 받고 특정 채팅방을 찾아서 채팅들을 읽고 chatMessageC로 보냄
    public static void loadChatRoom(HttpServletRequest request, long userId, long roomId) {
        // map으로 userId랑 roomId 파라미터 받기
        Map<String, Long> params = new HashMap<>();
        params.put("userId", userId);
        params.put("roomId", roomId);

        try (SqlSession ss = MyBatisDB.connect()) {
            // userId랑 roomId로 채팅방 하나 불러오기
            ChatRoomDTO room = ss.selectOne("chatMapper.findChatRoom", params);

            // 방이 없으면 채팅 조회로 안 넘어가게
            if (room == null) {
                return;
            }

            request.setAttribute("room", room);
            // 메시지들 조회
            ChatMessageDAO.loadMessages(request, roomId);
        }
        catch (Exception e) {
            e.printStackTrace();
        }
    }

    // 이미 같은 제품에 채팅방이 있는지 확인, 있으면 기존 채팅방으로 없으면 새 채팅방 만들어서 연결
    public static void findOrCreateChatRoom(HttpServletRequest request, long buyerId) {
        long productId = Long.parseLong(request.getParameter("productId"));
        Map<String, Long> params = new HashMap<>();
        params.put("productId", productId);
        params.put("buyerId", buyerId);

        try (SqlSession ss = MyBatisDB.connect()) {
            // 판매자 아이디 찾기
            Long sellerId = ss.selectOne("chatMapper.findSeller", productId);

            // 판매자가 없거나 내 상품일 때
            if (sellerId == null || sellerId == buyerId) {
                return;
            }

            // 이미 채팅방 있는지 검색
            Long roomId = ss.selectOne("chatMapper.findExistingRoom", params);
            // 없으면 생성
            if (roomId == null) {
                if (ss.insert("chatMapper.makeRoom", params) != 1) {
                    return;
                }
                ss.commit();
                roomId = params.get("roomId");
            }
            request.setAttribute("roomId", roomId);
        }
        catch (Exception e) {
            e.printStackTrace();
        }
    }

    // ChatSocket이 쓰기 쉬운 boolean으로 반환
    // HttpServletRequest는 HTTP 요청 !=  HandshakeRequest는 WebSocket 요청, 따라서 다른 request 임으로 setAttribute로 넘겨줄 수 없음.
    // 해당 채팅방의 참여자인지 검증
    public static boolean isParticipant(long roomId, long userId) {
        Map<String, Long> params = new HashMap<>();
        params.put("roomId", roomId);
        params.put("userId", userId);

        try (SqlSession ss = MyBatisDB.connect()) {
            // 참여자인지 확인하고 맞으면 roomId 반환
            Long thisRoomId = ss.selectOne("chatMapper.findParticipantRoomId", params);
            return (thisRoomId != null);
        } catch (Exception e) {
            e.printStackTrace();
            return false;
        }
    }
}

