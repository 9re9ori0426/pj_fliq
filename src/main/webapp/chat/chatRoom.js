// 전송 주소와 입력값 읽을 form
const chatForm = document.querySelector(".chat-compose");
// 기존 메시지들이 들어있는 부분, 새 메시지도 여기에 추가
const chatHistory = document.querySelector(".chat-history");
// 입력칸, 비울 때 변수 필요
const textInput = chatForm.elements.namedItem("textBody");
// 이 form에서 type이 submit인 button, 요청이 진행 중일 때 버튼 비활성화할 때 씀
const sendButton = chatForm.querySelector('button[type="submit"]');

// 이 폼이 제출될 때 실행할 함수
// event는 브라우저가 함수에 넘겨주는 제출 이벤트 async가 있으면 함수 안에서 await으로 서버 응답을 기다릴 수 있음
chatForm.addEventListener("submit", async (event) => {
    // 브라우저의 기본 폼 제출 동작을 막아서 새 페이지로 이동하지 않음.
    event.preventDefault();

    // post 안에 들어갈 내용 채움.
    // form에 들어있는 name과 값을 모아서 읽음. (roomId = 23, textBody = "안녕하세요")
    // 모은 값을 일반 폼 같은 형식으로 바꿈. (roomId=23&textBody=안녕하세요) java에서는 getParameter로 받음.
    const body = new URLSearchParams(new FormData(chatForm));
    // 응답을 기다리는 동안 전송 버튼 비활성화. 같은 버튼 여러번 눌러 중복 전송 방지
    sendButton.disabled = true;

    try {
        // await으로 이 함수가 서버 응답 받을 때 까지 기다리고, form의 action에 적힌 곳으로 HTTP요청
        // POST 방식으로 폼 데이터를 요청 본문에 넣기. (body: body)
        // 응답 상태와 본문을 읽어서 저장. response는 HTTP 답장 전체
        const response = await fetch(chatForm.action, {
            method: "POST",
            body
        });

        // HTTP 응답 상태가 비정상이거나 요청중 다른 곳으로 이동한 경우, 리턴
        if (!response.ok || response.redirected) {
            return;
        }

        // 응답 본문의 json을 읽어서 js 객체로 바꾸기.
        // message는 답장 본문에서 꺼낸 메시지 데이터
        const message = await response.json();

        // 메시지 틀 만들기
        const chat = document.createElement("li");
        chat.className = "message-mine";

        const line = document.createElement("div");
        line.className = "message-line";

        const bubble = document.createElement("span");
        bubble.className = "message-bubble";
        // 글자로 채우기
        bubble.textContent = message.cm_text_body;

        const time = document.createElement("time");
        time.className = "message-time";
        // 시간 채워 넣기
        time.textContent = message.sent_at;
        // ChatMessageDTO

        // 각 요소를 조립하고 화면에 붙이기
        line.append(bubble, time);
        chat.append(line);
        chatHistory.append(chat);

        // 문구가 있을 때만 chat-empty 클래스 지우기
        document.querySelector(".chat-empty")?.remove();
        // 입력창 비우기
        textInput.value = "";
        // 대화 목록을 맨 아래로 스크롤 해서 방금 추가한 메시지가 보이게 함.
        // scrollTop: 현재 스크롤 위치, scrollHeight: 목록 내용 전체의 높이
        chatHistory.scrollTop = chatHistory.scrollHeight;
    }
    finally {
        // 전송 버튼 다시 활정화 (성공/오류)
        sendButton.disabled = false;
    }
})
