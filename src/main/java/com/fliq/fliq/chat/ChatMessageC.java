package com.fliq.fliq.chat;

import com.fliq.fliq.signup.SignupDTO;
import com.google.gson.Gson;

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
        request.setAttribute("content", "/chat/chatMessages.jsp");
        request.setAttribute("pageCss", "/chat/chatMessages.css");
        request.getRequestDispatcher("/index.jsp").forward(request, response);
    }

    public void doPost(HttpServletRequest request, HttpServletResponse response) throws IOException, ServletException {
        // 세션 및 로그인 확인
        HttpSession ss = request.getSession(false);
        SignupDTO user = ss == null ? null : (SignupDTO) ss.getAttribute("user");
        if (user == null) {
            response.sendRedirect("login");
            return;
        }

        // roomId랑 textBody를 받아옴
        long roomId = Long.parseLong(request.getParameter("roomId"));
        String textBody = request.getParameter("textBody");

        // 메시지 전송 및 저장
        ChatMessageDAO.saveMessage(request, roomId, user.getU_id(), textBody);
        // 저장된 메시지
        ChatMessageDTO savedMessage = (ChatMessageDTO) request.getAttribute("savedMessage");

        // json으로 변환
        response.setContentType("application/json");
        request.setCharacterEncoding("UTF-8");
        new Gson().toJson(savedMessage, response.getWriter());
    }

}