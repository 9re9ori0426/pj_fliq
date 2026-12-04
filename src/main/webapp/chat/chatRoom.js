const chatForm = document.querySelector(".chat-compose");
const chatHistory = document.querySelector(".chat-history");
const textBody = chatForm.elements.namedItem("textBody");
const sendButton = chatForm.querySelector('button');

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

        const item = document.createElement("li");
        item.className = "message-mine";

        const line = document.createElement("div");
        line.className = "message-line";

        const bubble = document.createElement("span");
        bubble.className = "message-bubble";
        bubble.textContent = message.cm_text_body;

        const time = document.createElement("time");
        time.className = "message-time";
        time.textContent = message.sent_at;

        line.append(bubble, time);
        item.append(line);
        chatHistory.append(item);

        document.querySelector(".chat-empty")?.remove();
        textBody.value = "";
        chatHistory.scrolltop = chatHistory.scrollHeight;
    }
    finally {
        sendButton.disabled = false;
    }
})