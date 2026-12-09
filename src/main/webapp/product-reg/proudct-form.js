// JSP의 id로 사진 입력칸, 미리보기, 상태 문구를 찾는다.
const fileInput = document.getElementById('product-image-file');
const previewImage = document.getElementById('product-image-preview');
const photoStatus = document.getElementById('product-image-status');
let previewUrl = null;
let checkingPhoto = false;

function clearPhotoPreview() {
    if (previewUrl) {
        // 이전 사진에 연결한 브라우저 임시 주소를 해제한다.
        URL.revokeObjectURL(previewUrl);
        previewUrl = null;
    }

    previewImage.removeAttribute('src');
    previewImage.hidden = true;
    checkingPhoto = false;
    photoStatus.textContent = '';
    photoStatus.classList.remove('is-loading');

    // 사진을 다시 고르면 이전 사진 때문에 걸어 둔 제출 제한을 해제한다.
    fileInput.setCustomValidity('');
}

// 사진이 바뀌면 이전 미리보기를 지우고 새 사진을 브라우저에서 읽는다.
fileInput.addEventListener('change', async function () {
    clearPhotoPreview();

    const file = fileInput.files[0];
    if (!file) {
        return;
    }

    checkingPhoto = true;
    photoStatus.textContent = 'AI가 사진을 검증하고 있습니다…';
    photoStatus.classList.add('is-loading');

    // 브라우저의 임시 주소로 사진을 읽는다. 실제 업로드는 상품 등록 때 한다.
    const selectedUrl = URL.createObjectURL(file);
    previewUrl = selectedUrl;
    previewImage.src = selectedUrl;

    try {
        // 사진을 읽는 작업과 0.7초 타이머가 모두 끝나면 미리보기를 표시한다.
        await Promise.all([
            previewImage.decode(),
            new Promise(function (finish) {
                window.setTimeout(finish, 2000);
            })
        ]);

        // 기다리는 중에 새로 고른 사진의 상태를 이전 작업이 바꾸지 않게 한다.
        if (previewUrl !== selectedUrl) {
            return;
        }

        checkingPhoto = false;
        photoStatus.textContent = '';
        photoStatus.classList.remove('is-loading');
        previewImage.hidden = false;
    } catch {
        if (previewUrl !== selectedUrl) {
            return;
        }

        clearPhotoPreview();
        const message = '사진을 열 수 없어요. 다른 사진을 선택해 주세요.';
        photoStatus.textContent = message;

        // 사진에 오류가 있으면 브라우저가 해당 파일로 폼을 제출하지 않게 한다.
        fileInput.setCustomValidity(message);
    }
});

// 사진 확인 중에는 버튼이나 Enter로 폼이 전송되지 않게 한다.
fileInput.form.addEventListener('submit', function (event) {
    if (checkingPhoto) {
        event.preventDefault();
    }
});
fileInput.form.addEventListener('reset', clearPhotoPreview);

// 거래 방식에 따라 일반판매와 경매 입력 영역을 전환한다.
const saleFields = document.getElementById('registerSaleFields');
const auctionFields = document.getElementById('registerAuctionFields');

function syncRegisterFields() {
    const isAuction =
        document.querySelector('input[name="productType"]:checked').value === 'AUCTION';

    saleFields.hidden = isAuction;
    auctionFields.hidden = !isAuction;

    // 숨겨진 영역의 입력칸은 비활성화해서 필수 입력 검사와 폼 전송에서 제외한다.
    saleFields.querySelectorAll('input').forEach(input => input.disabled = isAuction);
    auctionFields.querySelectorAll('input, select').forEach(field => field.disabled = !isAuction);
}

document.querySelectorAll('input[name="productType"]').forEach(radio =>
    radio.addEventListener('change', syncRegisterFields)
);
syncRegisterFields();