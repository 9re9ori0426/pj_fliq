package com.fliq.fliq.chat;

import com.fliq.fliq.signup.SignupDTO;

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
        HttpSession ss = request.getSession(false);

        // 로그인 확인
        SignupDTO user = ss == null ? null : (SignupDTO) ss.getAttribute("user");
        if (user == null) {
            response.sendRedirect(request.getContextPath() + "/login");
            return;
        }

        // 채팅창 화면으로 이동
        ChatRoomDAO.loadChatRoom(request, user.getU_id(), Long.parseLong(request.getParameter("roomId")));
        // 컨트롤러에서도 room 있는지 확인
        if (request.getAttribute("room") == null) {
            response.sendError(HttpServletResponse.SC_NOT_FOUND);
            return;
        }
        request.getRequestDispatcher("/chat/chatMessages.jsp").forward(request, response);
    }

    public void doPost(HttpServletRequest request, HttpServletResponse response) throws IOException, ServletException {

    }

}