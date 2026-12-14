const doomButton = document.getElementById('doom-open');
const doomDialog = document.getElementById('doom-dialog');
const doomPlayer = document.getElementById('doom-player');
const doomLink = document.getElementById('doom-link');

doomButton.addEventListener('click', () => {
doomDialog.showModal();

// 푸터 버튼을 눌렀을 때 게임 화면을 불러온다.
doomPlayer.src = doomLink.href;
});

doomDialog.addEventListener('close', () => {
// 창을 닫으면 게임 화면을 비워 소리도 멈춘다.
doomPlayer.removeAttribute('src');
doomButton.focus();
});