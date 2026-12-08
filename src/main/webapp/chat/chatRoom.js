// 제출 이벤트를 등록하고 form 데이터를 읽음
const chatForm = document.querySelector(".chat-compose");
// 기존 메시지들이 들어있는 부분, 새 메시지도 여기에 추가
const chatHistory = document.querySelector(".chat-history");
chatHistory.scrollTop = chatHistory.scrollHeight;
// 입력칸, 비울 때 변수 필요
const textInput = chatForm.elements.namedItem("textBody");
// 이 form에서 type이 submit인 button, 요청이 진행 중일 때 버튼 비활성화할 때 씀
const sendButton = chatForm.querySelector('button[type="submit"]');
// data-user-id에서 현재 로그인한 회원 번호를 가져옴
const myUserId = chatHistory.dataset.userId;

// message-mine, message-other에 있는 data-message-id 요소를 모두 찾음
// 각 li에서 번호만 꺼내 배열로 만듬 -> item
// 번호들을 Set에 넣음
const shownMessageIds = new Set(
    Array.from(chatHistory.querySelectorAll("[data-message-id]"),
        (item) => item.dataset.messageId)
);

// 경로에 현재 페이지의 서버 주소와 포트를 붙임 (경로, 현재 페이지 주소)
const socketUrl = new URL(chatHistory.dataset.socketPath, window.location.href);
// 연결에 맞는 프로토콜 선택
socketUrl.protocol = window.location.protocol === "https:" ? "wss:" : "ws:";
// WebSocket이 실제로 서버에 연결 요청, Tomcat의 ChatSocket 연결을 다루는 브라우저 객체
const socket = new WebSocket(socketUrl);
// 파일을 불러올 때 실행, 메시지를 보낼 때마다 새 연결X, 같은 페이지를 보고 있는 동안 열린 연결로 메시지 받음

// json에서 읽은 메시지 객체로 내 메시지와 상대 메시지 그리기
function appendMessage(message) {
    // 메시지 번호 비교해서 이미 화면에 있는 메시지인지 확인
    const messageId = String(message.cm_id);
    if (shownMessageIds.has(messageId)) {
        return;
    }

    // 내가 보낸 메시지인지 확인 true/false
    const mine = String(message.cm_sender_id) === myUserId;
    // 새로운 메시지 담을 <li> 만들기
    const item = document.createElement("li");
    // 새로운 메시지에도 클래스 이름이랑 dataset 대입
    item.className = mine ? "message-mine" : "message-other";
    item.dataset.messageId = messageId;

    // 상대가 보낸 메시지일 경우
    if (!mine) {
        // <small>을 만들어서, 클래스 이름 붙이고, 닉네임 넣고, <li>안에 제일 먼저 넣음
        const nickname = document.createElement("small");
        nickname.className = "message-nickname";
        nickname.textContent = message.sender_nickname;
        item.append(nickname);
    }

    // 말풍선과 시간
    const line = document.createElement("div");
    line.className = "message-line";

    // 말풍선
    const bubble = document.createElement("span");
    bubble.className = "message-bubble";
    bubble.textContent = message.cm_text_body;

    // 시간
    const time = document.createElement("time");
    time.className = "message-time";
    time.textContent = message.sent_at;

    // 말풍선과 시간을 한줄에 묶음
    line.append(bubble, time);
    // <li>에 그 줄을 넣음
    item.append(line);
    // 채팅 목록 맨 뒤에 뭍임(보여줌)
    chatHistory.append(item);
    // 방금 보여준 메시지 번호 기록
    shownMessageIds.add(messageId);

    // chat-empty 문구가 있을 때만 지우기
    document.querySelector(".chat-empty")?.remove();
    // 대화 목록을 맨 아래로 내려서 방금 추가한 메시지가 보이게
    chatHistory.scrollTop = chatHistory.scrollHeight;
}

// WebSocket 연결로 메시지가 도착하면 실행할 함수
// event.data : WebSocket으로 서버에서 받은 채팅 메시지의 json 문자열
// 서버의 sendTest(json)이 도착하면 브라우저가 이 함수 실행, 받은 json 문자열을 event.data로 넘겨줌
socket.addEventListener("message", (event) => {
    appendMessage(JSON.parse(event.data));
})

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

        // POST의 응답 본문을 js 객체로 읽음.
        appendMessage(await response.json());
        // 입력창 비우기
        textInput.value = "";
    }
    finally {
        // 전송 버튼 다시 활정화 (성공/오류)
        sendButton.disabled = false;
    }
})
