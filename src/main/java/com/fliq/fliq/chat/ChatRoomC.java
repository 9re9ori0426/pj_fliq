package com.fliq.fliq.chat;

import com.fliq.fliq.signup.SignupDTO;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;

@WebServlet("/chatRoom")
public class ChatRoomC extends HttpServlet {

    public void doGet(HttpServletRequest request, HttpServletResponse response) throws IOException, ServletException {
        // 세션 연결
        HttpSession ss = request.getSession(false);
        // 이전에 user로 정보 받아온거 있는지 확인하고 대입
        SignupDTO user = ss == null ? null : (SignupDTO) ss.getAttribute("user");

        // 로그인 안되어있으면 로그인 컨트롤러로 보냄
        if (user == null) {
            response.sendRedirect("login");
            return;
        }

        // userId로 사용자가 갖고 있는 채팅방들 불러오기
        ChatRoomDAO.findChatRooms(request, user.getU_id());
        // chatRooms.jsp에서 채팅방들 보여줌
        // 조회한 채팅방 목록을 공통 헤더와 푸터 사이에 표시한다.
        request.setAttribute("content", "/chat/chatRooms.jsp");
        request.setAttribute("pageCss", "/chat/chatRooms.css");
        request.getRequestDispatcher("/index.jsp").forward(request, response);
    }

    public void doPost(HttpServletRequest request, HttpServletResponse response) throws IOException, ServletException {
        request.setCharacterEncoding("UTF-8");

        // 세션 연결, user 가져오기
        HttpSession ss = request.getSession(false);
        SignupDTO user = ss == null ? null : (SignupDTO) ss.getAttribute("user");

        // 로그인 확인
        if (user == null) {
            response.sendRedirect("login");
            return;
        }

        // productId 받기
        long productId = Long.parseLong(request.getParameter("productId"));
        // 채팅방 없으면 만들고 있으면 거기로 연결
        ChatRoomDAO.findOrCreateChatRoom(request, productId, user.getU_id());

        Long roomId = (Long) request.getAttribute("roomId");
        if (roomId == null) {
            return;
        }
        response.sendRedirect("chatMessage?roomId=" + roomId);
    }

}