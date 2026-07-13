# Logic Tính năng Khám phá & Tìm kiếm (Explore & Search)

## Mục tiêu
Cho phép người dùng khám phá các chủ đề phổ biến và tìm kiếm bài viết theo từ khóa.

## Phân rã Component

### 1. `ExploreScreen`
- Chế độ mặc định: Hiển thị "Popular Categories" (dưới dạng Wrap chips) và "Trending Now" (danh sách hashtag).
- Chế độ tìm kiếm: Khi người dùng nhập vào thanh tìm kiếm, giao diện sẽ chuyển sang hiển thị danh sách kết quả (`ListView`).
- Tương tác:
  - Nhấn vào một Category Chip sẽ tự động điền tên Category đó vào thanh tìm kiếm và thực hiện Search.
  - Nhấn vào một Trending Topic (Hashtag) sẽ thực hiện tìm kiếm từ khóa đó.
  - Nhấn vào kết quả tìm kiếm sẽ dẫn đến trang Chi tiết bài viết (`ArticleDetailScreen`).

### 2. `SearchController` (Riverpod StateNotifier)
- **Trạng thái (`SearchState`):** Lưu trữ `query` (từ khóa hiện tại), `results` (danh sách bài viết khớp), và `isSearching` (trạng thái loading).
- **Hàm `search(String query)`:**
  - Nếu query trống: Xóa kết quả.
  - Nếu có query: Thực hiện lọc (filter) trên danh sách bài viết (tạm thời dùng Mock Data).
  - So khớp không phân biệt hoa thường (Case-insensitive) trên cả Tiêu đề (`title`) và Danh mục (`category`).

## Luồng hoạt động
1. Người dùng gõ vào TextField.
2. `onChanged` kích hoạt `searchController.search()`.
3. `ExploreScreen` lắng nghe (watch) `searchControllerProvider`.
4. Nếu `state.query` không trống, `buildSearchResults` được gọi để render danh sách kết quả.

## Ghi chú & Technical Debt
- **Data Source:** Hiện tại đang tìm kiếm trên danh sách giả lập (`_mockArticles`). Sau này cần kết nối với API thực tế (NewsAPI, GNews, v.v.).
- **Debounce:** Cần thêm logic Debounce (chờ người dùng gõ xong một khoảng thời gian mới gọi Search) để tối ưu hiệu năng và tiết kiệm lượt gọi API.
- **Search History:** Có thể thêm tính năng lưu lại các từ khóa đã tìm kiếm gần đây.
