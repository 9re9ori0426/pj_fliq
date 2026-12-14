document.querySelectorAll(".auction-time").forEach(function (clock) {
    const end = Date.parse(clock.dataset.endAt);
    if (!Number.isFinite(end)) return;
    // 경매의 남은 마감일로부터(end at) 남은시간을 일, 시, 분, 초 로 표시해주는 로직
    function tick() {
        const left = Math.ceil((end - Date.now()) / 1000);
        // 시간이 0이되면 마감이 뜨게끔
        if (left <= 0) {
            clock.textContent = "마감";
            return;
        }
        // 남은시간을 표시해주는 로직
        const days = Math.floor(left / 86400);
        const hours = Math.floor(left / 3600) % 24;
        const minutes = Math.floor(left / 60) % 60;
        const seconds = left % 60;

        clock.textContent = days + "일 " + hours + "시간 " +
            minutes + "분 " + seconds + "초";

        setTimeout(tick, 1000);
    }

    tick();
});