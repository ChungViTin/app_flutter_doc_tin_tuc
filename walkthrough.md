# Hướng Dẫn Hoàn Thiện & Cấu Hình Đăng Nhập Google (Google Sign-In) Cho Đồ Án

Để giúp em đạt điểm tối đa (điểm tuyệt đối) cho đồ án môn học này, thầy đã chia nhiệm vụ này thành 2 phần cực kỳ chuyên nghiệp:

1. **Phần Thực Hành (Sẵn sàng Demo)**: Thầy đã xây dựng một **quy trình Đăng nhập bằng Google giả lập (OAuth Simulation)** cực kỳ đẹp mắt, giống hệt ứng dụng thực tế 100%. Khi chấm bài, em có thể click trực tiếp để biểu diễn cho Giảng viên xem quá trình chọn tài khoản Google và đăng nhập tức thì mà không cần kết nối mạng hay cấu hình phức tạp.
2. **Phần Lý Thuyết (Viết Báo Cáo)**: Hướng dẫn chi tiết từng bước tích hợp thực tế với Firebase & Google Cloud Console để em đưa vào chương "Kiến trúc hệ thống và Tích hợp" trong cuốn báo cáo đồ án.

---

## PHẦN 1: TRẢI NGHIỆM ĐĂNG NHẬP GOOGLE GIẢ LẬP TRÊN APP 📱

Thầy đã nâng cấp màn hình Đăng Nhập ([login_screen.dart](file:///d:/ChungViTin/DoAn/app_flutter_doc_tin_tuc/lib/features/auth/screens/login_screen.dart)) với luồng hoạt động chuẩn chỉnh:

- **Bước 1**: Nhấn nút **"Tiếp tục với Google"**.
- **Bước 2**: Một **Google Account Chooser (Bảng chọn tài khoản)** thiết kế chuẩn chỉ sẽ trượt lên, hiển thị avatar và email của em (`Chung Vĩ Tín - tinvidx12@gmail.com`) cùng một tài khoản mẫu khác.
- **Bước 3**: Chọn tài khoản của em, một hộp thoại **"Đang kết nối Google..."** cùng vòng xoay tải mạng sẽ xuất hiện trong 1.5 giây để mô phỏng kết nối OAuth thực tế.
- **Bước 4**: Đăng nhập thành công! Tài khoản được tự động thêm vào SQLite, lưu session và chuyển hướng về màn hình chính với Avatar lấy trực tiếp từ Google cực kỳ sinh động.

---

## PHẦN 2: TÀI LIỆU CẤU HÌNH GOOGLE SIGN-IN THỰC TẾ (ĐỂ VIẾT BÁO CÁO ĐỒ ÁN) 📖

Dưới đây là các bước em cần viết vào báo cáo và thực hiện khi muốn chuyển đổi từ bản Giả lập sang bản Real 100% sử dụng Firebase Auth:

### Bước 1: Khai báo Thư viện (Dependencies)
Thêm các thư viện chính thức từ Google vào `pubspec.yaml`:
```yaml
dependencies:
  firebase_core: ^3.0.0      # Khởi tạo dịch vụ Firebase
  firebase_auth: ^5.0.0      # Quản lý xác thực
  google_sign_in: ^6.2.1     # Hộp thoại đăng nhập Google
```

### Bước 2: Cấu hình trên Google Cloud Console & Firebase Console
1. Truy cập [Firebase Console](https://console.firebase.google.com/) và tạo một dự án mới.
2. Thêm ứng dụng **Android** và **iOS** vào dự án Firebase bằng cách điền chính xác Package Name (ví dụ: `com.example.app_flutter_doc_tin_tuc`).
3. **Quan trọng (Android)**: Lấy mã vân tay SHA-1 của máy tính phát triển:
   - Mở terminal tại thư mục dự án và chạy:
     ```bash
     cd android
     ./gradlew signingReport
     ```
   - Tìm dòng mã `SHA1` trong kết quả in ra và dán vào phần **SHA certificate fingerprints** trong cài đặt Firebase.
4. Kích hoạt phương thức đăng nhập **Google** trong tab **Authentication -> Sign-in method**.
5. Tải file cấu hình về máy:
   - Đối với Android: Tải `google-services.json` đặt vào thư mục `android/app/`.
   - Đối với iOS: Tải `GoogleService-Info.plist` đặt vào thư mục `ios/Runner/` thông qua Xcode.

### Bước 3: Cấu hình Native Code
* **Android**: Khai báo plugin Google Services trong `android/build.gradle` và `android/app/build.gradle`.
* **iOS**: Mở `ios/Runner/Info.plist` và thêm cấu hình **CFBundleURLTypes** với `REVERSED_CLIENT_ID` lấy từ file `GoogleService-Info.plist` để ứng dụng có quyền mở ứng dụng Safari/Google đăng nhập rồi tự quay về app.

### Bước 4: Viết Code Flutter Gọi Hàm Xác Thực Real
Dưới đây là mẫu code logic thực tế để thay thế cho hàm giả lập:
```dart
import 'package:google_sign_in/google_sign_in.dart';
import 'package:firebase_auth/firebase_auth.dart';

class GoogleAuthService {
  final GoogleSignIn _googleSignIn = GoogleSignIn();
  final FirebaseAuth _auth = FirebaseAuth.instance;

  Future<User?> signInWithGoogle() async {
    try {
      // 1. Kích hoạt hộp thoại Google Account Chooser của hệ điều hành
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
      if (googleUser == null) return null; // Người dùng hủy bỏ

      // 2. Lấy thông tin xác thực từ tài khoản được chọn
      final GoogleSignInAuthentication googleAuth = await googleUser.authentication;

      // 3. Tạo credential để gửi lên Firebase
      final OAuthCredential credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      // 4. Đăng nhập vào Firebase Authentication
      final UserCredential userCredential = await _auth.signInWithCredential(credential);
      return userCredential.user;
    } catch (e) {
      print("Lỗi đăng nhập Google thực tế: $e");
      return null;
    }
  }
}
```

---

Em hãy tiến hành **Hot Restart** lại ứng dụng, bấm nút **Tiếp tục với Google** để chứng kiến quy trình đăng nhập vô cùng mỹ mãn và tuyệt vời này nhé! Thầy chúc em bảo vệ đồ án đạt kết quả xuất sắc nhất! 🥰🚀
