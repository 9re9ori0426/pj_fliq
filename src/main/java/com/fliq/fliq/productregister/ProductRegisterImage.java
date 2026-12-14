package com.fliq.fliq.productregister;

import com.cloudinary.Cloudinary;
import com.cloudinary.utils.ObjectUtils;

import javax.imageio.ImageIO;
import javax.imageio.ImageReader;
import javax.imageio.stream.ImageInputStream;
import java.awt.image.BufferedImage;
import java.io.File;
import java.io.IOException;
import java.nio.file.Files;
import java.util.Iterator;
import java.util.Map;

class ProductRegisterImage {

    static Map<?, ?> upload(File uploadedFile) throws IOException {
        BufferedImage image = read(uploadedFile);

        // 원본을 받은 임시 폴더에 업로드용 PNG를 만든다.
        File png = Files.createTempFile(
                uploadedFile.toPath().getParent(), "product-", ".png"
        ).toFile();

        try {
            if (!ImageIO.write(image, "png", png)) {
                throw new IOException("대표 이미지를 변환하지 못했습니다.");
            }

            // 업로드 결과에는 사진 주소(secure_url)와 식별자(public_id)가 들어 있다.
            return cloudinary().uploader().upload(
                    png, ObjectUtils.asMap("resource_type", "image")
            );
        } finally {
            // 업로드 성공 여부와 관계없이 변환용 파일을 지운다.
            delete(png);
        }
    }

    private static Cloudinary cloudinary() throws IOException {
        // IntelliJ의 톰캣 실행 설정에 등록한 인증 정보를 읽는다.
        String cloudinaryUrl = System.getenv("CLOUDINARY_URL");

        if (cloudinaryUrl == null || cloudinaryUrl.trim().isEmpty()) {
            throw new IOException("톰캣에 CLOUDINARY_URL 환경 변수를 설정해 주세요.");
        }

        return new Cloudinary(cloudinaryUrl);
    }

    static void deleteUploadedImage(String publicId) {
        try {
            // 상품 저장에 실패했을 때 이번에 업로드한 이미지 한 건을 정리한다.
            Map<?, ?> result = cloudinary().uploader()
                    .destroy(publicId, ObjectUtils.asMap("resource_type", "image"));

            String status = (String) result.get("result");
            if (!"ok".equals(status) && !"not found".equals(status)) {
                System.err.println("Cloudinary 이미지 정리 실패: " + publicId);
            }
        } catch (IOException | RuntimeException e) {
            // 정리 도중 오류가 나면 콘솔에 확인할 이미지 식별자를 남긴다.
            System.err.println("Cloudinary 이미지 정리 실패: " + publicId);
        }
    }

    private static BufferedImage read(File uploadedFile) throws IOException {
        // 파일 내용에서 이미지 형식과 해상도를 확인한다.
        try (ImageInputStream input = ImageIO.createImageInputStream(uploadedFile)) {
            if (input == null) {
                throw new IllegalArgumentException("대표 이미지 파일을 읽을 수 없습니다.");
            }

            Iterator<ImageReader> readers = ImageIO.getImageReaders(input);
            if (!readers.hasNext()) {
                throw new IllegalArgumentException("대표 이미지는 JPG 또는 PNG를 선택해 주세요.");
            }

            ImageReader reader = readers.next();
            try {
                reader.setInput(input);
                String format = reader.getFormatName();

                if (!"JPEG".equalsIgnoreCase(format) && !"PNG".equalsIgnoreCase(format)) {
                    throw new IllegalArgumentException("대표 이미지는 JPG 또는 PNG를 선택해 주세요.");
                }

                // 이미지를 메모리에 올리기 전에 가로×세로가 1,000만 픽셀 이내인지 확인한다.
                if ((long) reader.getWidth(0) * reader.getHeight(0) > 10000000L) {
                    throw new IllegalArgumentException("대표 이미지의 해상도가 너무 큽니다.");
                }

                return reader.read(0);
            } finally {
                reader.dispose();
            }
        }
    }

    static void clearUploads(File folder) {
        if (folder == null) {
            return;
        }

        File[] uploads = folder.listFiles();
        if (uploads != null) {
            for (File upload : uploads) {
                delete(upload);
            }
        }

        delete(folder);
    }

    static void delete(File file) {
        if (!file.delete()) {
            System.err.println("상품 이미지 파일 정리 실패: " + file.getName());
        }
    }
}