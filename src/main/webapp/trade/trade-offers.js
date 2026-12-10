// 버튼이랑 내용 변수
const receivedTab = document.getElementById("receivedTab");
const sentTab = document.getElementById("sentTab");
const receivedPanel = document.getElementById("receivedPanel");
const sentPanel = document.getElementById("sentPanel");

// 버튼이랑 내용 상태 바꾸기
function showOffers(showReceived) {
    // 내용 hidden 바꾸기
    receivedPanel.hidden = !showReceived;
    sentPanel.hidden = showReceived;

    // 클래스 이름 붙이기/떼기
    receivedTab.classList.toggle("fliq-button--primary", showReceived);
    sentTab.classList.toggle("fliq-button--primary", !showReceived);
    // 속성 상태 변경
    receivedTab.setAttribute("aria-pressed", String(showReceived));
    sentTab.setAttribute("aria-pressed", String(!showReceived));
}

// 클릭되면 보여주는 내용 바꾸기
receivedTab.addEventListener("click", () => showOffers(true));
sentTab.addEventListener("click", () => showOffers(false));