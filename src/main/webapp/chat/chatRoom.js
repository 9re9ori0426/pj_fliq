// 전송 주소와 입력값 읽을 form
const chatForm = document.querySelector(".chat-compose");
// 기존 메시지들이 들어있는 부분, 새 메시지도 여기에 추가
const chatHistory = document.querySelector(".chat-history");
// 입력칸, 비울 때 변수 필요
const textInput = chatForm.elements.namedItem("textBody");
// 이 form에서 type이 submit인 button, 요청이 진행 중일 때 버튼 비활성화할 때 씀
const sendButton = chatForm.querySelector('button[type="submit"]');

// 이 폼이 제출될 때 실행할 함수
chatForm.addEventListener("submit", async (event) => {
    event.preventDefault();

    const body = new URLSearchParams(new FormData(chatForm));
    sendButton.disabled = true;

    try {
        const response = await fetch(chatForm.action, {
            method: "POST",
            body
        });

        if (!response.ok || response.redirected) {
            return;
        }

        const message = await response.json();

        const chat = document.createElement("li");
        chat.className = "message-mine";

        const line = document.createElement("div");
        line.className = "message-line";

        const bubble = document.createElement("span");
        bubble.className = "message-bubble";
        bubble.textContent = message.cm_text_body;

        const time = document.createElement("time");
        time.className = "message-time";
        time.textContent = message.sent_at;

        line.append(bubble, time);
        chat.append(line);
        chatHistory.append(chat);

        document.querySelector(".chat-empty")?.remove();
        textInput.value = "";
        chatHistory.scrollTop = chatHistory.scrollHeight;
    }
    finally {
        sendButton.disabled = false;
    }
})
