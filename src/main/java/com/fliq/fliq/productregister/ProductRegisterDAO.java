package com.fliq.fliq.productregister;

import com.fliq.fliq.MyBatisDB;
import com.oreilly.servlet.MultipartRequest;
import com.oreilly.servlet.multipart.DefaultFileRenamePolicy;
import org.apache.ibatis.session.SqlSession;

import javax.servlet.http.HttpServletRequest;
import java.io.File;
import java.nio.file.Files;
import java.util.Map;

public class ProductRegisterDAO {

    public static boolean addProduct(HttpServletRequest request, long sellerId) {
        SqlSession ss = null;
        File uploadDir = null;
        String uploadedPublicId = null;
        boolean commitStarted = false;

        try {
            // 폼에서 받은 사진을 업로드하기 전까지 임시 폴더에 보관한다.
            uploadDir = Files.createTempDirectory("fliq-product-").toFile();

            // 사진과 상품 정보가 함께 들어오는 요청을 읽는다. 요청 전체는 5MB까지 받는다.
            MultipartRequest mr = new MultipartRequest(
                    request, uploadDir.getAbsolutePath(),
                    5 * 1024 * 1024, "UTF-8", new DefaultFileRenamePolicy()
            );

            String title = mr.getParameter("title");
            String description = mr.getParameter("description");

            if (title == null || title.trim().isEmpty() || title.trim().length() > 30) {
                request.setAttribute("error", "상품명을 1~30자로 입력해 주세요.");
                return false;
            }
            title = title.trim();

            if (description != null && description.trim().isEmpty()) {
                description = null;
            }
            if (description != null && description.length() > 500) {
                request.setAttribute("error", "설명은 500자까지 입력할 수 있습니다.");
                return false;
            }

            long categoryId = Long.parseLong(mr.getParameter("categoryId"));
            boolean auction = "AUCTION".equals(mr.getParameter("productType"));
            String productType = auction ? "AUCTION" : "SALE";
            String tradeOk = auction ? "N" : mr.getParameter("trade");

            long price = auction ? 0L : Long.parseLong(mr.getParameter("price"));
            long auctionStartPrice = auction
                    ? Long.parseLong(mr.getParameter("auctionStartPrice")) : 0L;
            String auctionPeriodCode = mr.getParameter("auctionPeriodCode");
            if (categoryId <= 0 || price < 0 || price > 9999999999L) {
                request.setAttribute("error", "카테고리 번호와 판매가 범위를 확인해 주세요.");
                return false;
            }

            ss = MyBatisDB.connect();

            // 사진을 첨부했을 때만 Cloudinary에 업로드한다.
            File uploadedFile = mr.getFile("file");
            String imagePath = null;

            if (uploadedFile != null) {
                Map<?, ?> result = ProductRegisterImage.upload(uploadedFile);

                // public_id는 실패 시 정리용이고 secure_url은 DB에 저장할 사진 주소다.
                uploadedPublicId = (String) result.get("public_id");
                imagePath = (String) result.get("secure_url");

                // HTTPS 주소가 Oracle의 pi_storage 컬럼에 들어갈 수 있는지 확인한다.
                if (imagePath == null || !imagePath.startsWith("https://")
                        || imagePath.length() > 255) {
                    request.setAttribute("error", "대표 이미지 주소를 저장할 수 없습니다.");
                    return false;
                }
            }

            ProductRegisterDTO product = new ProductRegisterDTO();
            product.setP_users_id(sellerId);
            product.setP_category_id(categoryId);
            product.setP_sale_type(productType);
            product.setP_trade_ok(tradeOk);
            product.setP_title(title);
            product.setP_description(description);
            product.setP_sale_price(price);
            product.setPi_storage(imagePath);
            product.setA_start_price(auctionStartPrice); // 경매의 시작가격과
            product.setA_period_code(auctionPeriodCode); // 경매의 날짜 실어주기

            if (ss.insert("productMapper.insertProduct", product) == 1) {
                // 경매상품일경우 경매로 insert되게해주는 분기
                if (auction) {
                    ss.insert("productMapper.insertAuction", product);
                }
                // 상품 INSERT의 selectKey가 채운 p_id로 사진 행을 연결한다.
                if (imagePath != null && ss.insert("productMapper.insertProductImage", product) != 1) {
                    request.setAttribute("error", "대표 이미지 정보를 저장하지 못했습니다.");
                    return false;
                }

                // 상품 정보와 사진 주소를 함께 저장한다.
                commitStarted = true;
                ss.commit();
                System.out.println("add complete");
                return true;
            }
        } catch (NumberFormatException e) {
            request.setAttribute("error", "카테고리 번호와 판매가는 정수로 입력해 주세요.");
            return false;
        } catch (IllegalArgumentException e) {
            request.setAttribute("error", e.getMessage());
            return false;
        } catch (Exception e) {
            e.printStackTrace();
        } finally {
            try {
                // 커밋되지 않은 변경은 세션을 닫을 때 롤백된다.
                if (ss != null) {
                    ss.close();
                }
            } finally {
                // 커밋을 시작하기 전에 실패했으면 이번에 올린 클라우드 사진을 정리한다.
                if (!commitStarted && uploadedPublicId != null) {
                    ProductRegisterImage.deleteUploadedImage(uploadedPublicId);
                }
                ProductRegisterImage.clearUploads(uploadDir);
            }
        }

        request.setAttribute("error", "상품을 저장하지 못했습니다. 다시 시도해 주세요.");
        return false;
    }

    public static void selectAllCategory(HttpServletRequest request) {
        try (SqlSession ss = MyBatisDB.connect()) {
            request.setAttribute("categories", ss.selectList("productMapper.selectAllCategory"));
        } catch (Exception e) {
            e.printStackTrace();
        }
    }
}