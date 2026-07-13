/thư_mục_gốc_dự_án
├── assets/                     # Các tài nguyên tĩnh
│   ├── images/                 # Hình ảnh app (logo, icons, onboarding, vv.)
│   └── fonts/                  # Phông chữ tùy chỉnh
├── lib/                        # Thư mục mã nguồn chính (đối với Flutter) hoặc src/ (đối với React Native)
│   ├── main.dart               # Điểm khởi chạy ứng dụng
│   ├── app.dart                # Cấu hình widget chính (tuyến đường, chủ đề, ngôn ngữ)
│
│   ├── core/                   # Các thành phần chung và cốt lõi của ứng dụng
│   │   ├── constants/          # Các giá trị không đổi (màu sắc, kích thước, API endpoints, chuỗi văn bản)
│   │   ├── models/             # Các mô hình dữ liệu chung (ví dụ: User, Article)
│   │   ├── themes/             # Cấu hình chủ đề (màu sáng/tối, kiểu chữ)
│   │   ├── utils/              # Các hàm tiện ích (ví dụ: định dạng ngày, thời gian đọc, tiền tệ)
│   │   ├── widgets/            # Các thành phần giao diện dùng chung (Nút, InputField, LoadingIndicator, AppBar chung)
│   │   └── services/           # Các dịch vụ cốt lõi (ví dụ: API service, quản lý bộ nhớ cục bộ)
│
│   ├── features/               # Tổ chức code theo từng tính năng của app
│   │   ├── auth/               # Tính năng XÁC THỰC (Đăng nhập, Đăng ký, Quên mật khẩu)
│   │   │   ├── controllers/    # Xử lý logic nghiệp vụ cho xác thực (bình luận 3)
│   │   │   ├── models/         # Mô hình dữ liệu riêng cho auth (AuthRequest, AuthResponse)
│   │   │   ├── screens/        # Chứa các màn hình giao diện
│   │   │   │   ├── login_screen.dart      # Màn hình Đăng nhập (với nút "Đăng nhập" trong hình 7)
│   │   │   │   └── register_screen.dart   # Màn hình ĐĂNG KÝ (tính năng bạn yêu cầu thêm)
│   │   │   ├── services/       # Giao tiếp với API xác thực (ví dụ: đăng ký người dùng mới)
│   │   │   └── widgets/        # Các widget đặc thù cho auth
│
│   │   ├── home/               # Tính năng TRANG CHỦ
│   │   │   ├── controllers/    # Xử lý logic lấy bài viết, lọc theo danh mục
│   │   │   ├── models/         # Mô hình dữ liệu cho bài viết trên trang chủ (bình luận 1)
│   │   │   ├── screens/        # Giao diện chính của trang chủ
│   │   │   └── widgets/        # Các thành phần giao diện (Thẻ bài viết "For You", Chíp danh mục)
│
│   │   ├── explore/            # Tính năng KHÁM PHÁ/TÌM KIẾM (hình 5)
│   │   │   ├── controllers/    # Logic tìm kiếm, lọc theo thẻ (tags), lấy xu hướng
│   │   │   ├── screens/        # Giao diện màn hình tìm kiếm (bình luận 1)
│   │   │   └── widgets/        # Thành phần giao diện (Thanh tìm kiếm, Thẻ tags phổ biến)
│
│   │   ├── saved/              # Tính năng ĐÃ LƯU/BOOKMARK (hình 6)
│   │   │   ├── controllers/    # Quản lý danh sách bài viết đã lưu
│   │   │   ├── screens/        # Màn hình danh sách bài viết đã lưu
│   │   │   └── widgets/        # Thành phần giao diện (Ví dụ: Trạng thái "No saved articles")
│
│   │   ├── profile/            # Tính năng HỒ SƠ NGƯỜI DÙNG & CÀI ĐẶT (hình 7, 8)
│   │   │   ├── controllers/    # Quản lý thông tin người dùng, cài đặt ưu tiên
│   │   │   ├── screens/        # Màn hình Hồ sơ (với thông tin "Khách" trong hình 7) và Màn hình Cài đặt
│   │   │   └── widgets/        # Thành phần giao diện (Thẻ thống kê, Nút chuyển đổi Dark Mode, Lựa chọn Ngôn ngữ)
│
│   │   └── article_detail/     # Tính năng CHI TIẾT BÀI VIẾT (hình 3, 4)
│   │       ├── controllers/    # Logic lấy chi tiết bài viết, quản lý bình luận (bình luận 4)
│   │       ├── screens/        # Màn hình hiển thị toàn bộ nội dung bài viết
│   │       └── widgets/        # Thành phần giao diện (Phần tác giả, Khu vực bình luận, Phím chia sẻ)                                
└── routes/                 # Quản lý điều hướng giữa các màn hình
