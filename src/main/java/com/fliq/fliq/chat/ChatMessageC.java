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
        request.setAttribute("content", "/chat/chatMessages.jsp");
        request.setAttribute("pageCss", "/chat/chat-ui.css?ui=2");
        request.getRequestDispatcher("/index.jsp").forward(request, response);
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
        // 저장된 메시지 불러오기
        ChatMessageDTO savedMessage = (ChatMessageDTO) request.getAttribute("savedMessage");

        // 메시지 불러오지 못했을 때 예외처리
        if (savedMessage == null) {
            response.setStatus(HttpServletResponse.SC_CONFLICT);
            return;
        }
        // 방번호 불러오기
        long roomId = Long.parseLong(request.getParameter("roomId"));

        // java 객체를 json으로 변환하는 Gson 객체 만듬
        // Gson의 변환 설정을 바꿀 수 있는 newBuilder
        // java의 long과 Long을 string으로 바꾸도록 설정
        // 그 설정을 적용한 객체 만들기
        // 저장한 메시지 객체를 json 문자열로 바꿔서 json 변수에 담기
        String json = new Gson().newBuilder().setLongSerializationPolicy(LongSerializationPolicy.STRING)
                .create().toJson(savedMessage);

        // 방번호에 연결된 브라우저들에게 json 문자열 보냄 -> 각 브라우저에서 WebSocket의 message 이벤트 실행
        ChatSocket.broadcast(roomId, json);

        // HTTP 응답 본문이 json 형식임을 명시
        // 응답을 인코딩
        // json 문자열을 fetch()가 기다리고 있는 HTTP 응답 본문에 쓰기 -> JS 에선 await response.json()으로 읽음
        response.setContentType("application/json");
        response.setCharacterEncoding("UTF-8");
        response.getWriter().write(json);
    }

}