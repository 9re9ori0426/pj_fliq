package com.fliq.fliq.chat;

import com.fliq.fliq.signup.SignupDTO;
import com.google.gson.Gson;
import com.google.gson.LongSerializationPolicy;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;

@WebServlet("/chatMessage")
public class ChatMessageC extends HttpServlet {

    public void doGet(HttpServletRequest request, HttpServletResponse response) throws IOException, ServletException {
        // 세션 및 로그인 확인
        HttpSession ss = request.getSession(false);
        SignupDTO user = ss == null ? null : (SignupDTO) ss.getAttribute("user");
        if (user == null) {
            response.sendRedirect("login");
            return;
        }

        // 채팅창 화면으로 이동
        ChatRoomDAO.loadChatRoom(request, user.getU_id(), Long.parseLong(request.getParameter("roomId")));
        // 본문과 전용 스타일을 공통 레이아웃에 넘긴다.
        request.getRequestDispatcher("chat/chatMessages.jsp").forward(request, response);
    }

    public void doPost(HttpServletRequest request, HttpServletResponse response) throws IOException, ServletException {
        request.setCharacterEncoding("UTF-8");
        // 세션 및 로그인 확인
        HttpSession ss = request.getSession(false);
        SignupDTO user = ss == null ? null : (SignupDTO) ss.getAttribute("user");
        if (user == null) {
            response.sendRedirect("login");
            return;
        }

        // 메시지 전송 및 저장
        ChatMessageDAO.saveMessage(request, user.getU_id());
        // 저장된 메시지
        ChatMessageDTO savedMessage = (ChatMessageDTO) request.getAttribute("savedMessage");

        if (savedMessage == null) {
            response.setStatus(HttpServletResponse.SC_CONFLICT);
            return;
        }
        long roomId = Long.parseLong(request.getParameter("roomId"));

        String json = new Gson().newBuilder().setLongSerializationPolicy(LongSerializationPolicy.STRING)
                .create().toJson(savedMessage);

        ChatSocket.broadcast(roomId, json);

        response.setContentType("application/json");
        response.setCharacterEncoding("UTF-8");
        response.getWriter().write(json);
    }

}