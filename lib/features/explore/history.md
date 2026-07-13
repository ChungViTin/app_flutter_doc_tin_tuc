# Lịch sử chỉnh sửa - Tính năng Khám phá (Explore)

## 27/04/2026 - Hoàn thiện Logic Tìm kiếm
- **Nội dung công việc:**
  - Chuyển `ExploreScreen` sang `ConsumerStatefulWidget` để quản lý logic tìm kiếm thời gian thực.
  - Xây dựng `SearchController` sử dụng Riverpod để quản lý kết quả tìm kiếm từ Mock Data.
  - Tích hợp logic tìm kiếm:
    - Tìm kiếm theo từ khóa nhập vào thanh Search.
    - Tìm kiếm nhanh bằng cách nhấn vào các Category Chips.
    - Tìm kiếm theo Trending Hashtags.
  - Hiển thị danh sách kết quả tìm kiếm dạng ListTile chuyên nghiệp.
  - Kết nối kết quả tìm kiếm với trang Chi tiết bài viết (`context.push('/article', extra: article)`).
  - Thêm nút "Xóa" (Clear) trên thanh Search khi đang có chữ.
