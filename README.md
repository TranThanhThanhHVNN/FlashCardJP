# FlashCard JP - iOS Flashcard & Widget App

Ứng dụng học từ vựng tiếng Nhật cho iPhone (iOS 17+) kèm **Widget ngang (`systemMedium`) tương tác trực tiếp trên màn hình chính**, được cấu hình để **build file `.ipa` miễn phí trên GitHub Actions** từ máy Windows.

## Tính năng

- **Thẻ Flashcard tiếng Nhật đầy đủ**:
  - Từ tiếng Nhật (Kanji / Kana) + Cách đọc (Furigana / Hiragana)
  - Nghĩa tiếng Việt
  - Từ loại (Danh từ, Động từ nhóm 1/2/3, Tính từ -い / -な, Phó từ, Trợ từ, Cụm từ...)
  - Ảnh minh họa (chọn trực tiếp từ thư viện ảnh iPhone, tự động nén tối ưu cho WidgetKit)
  - Câu ví dụ tiếng Nhật + Nghĩa tiếng Việt
- **Widget ngang màn hình chính (`systemMedium` & `systemLarge`)**:
  - Hiển thị ảnh minh họa bên trái, từ vựng / từ loại / nghĩa / ví dụ bên phải.
  - Có nút tương tác trực tiếp trên Widget (iOS 17+): **Đánh dấu đã thuộc**, **Lật xem nghĩa & ví dụ**, và **Đổi thẻ tiếp theo**.
- **Trong ứng dụng**:
  - Quản lý nhiều bộ thẻ, thêm/sửa/xoá thẻ, ghim thẻ lên Widget.
  - Import hàng loạt bằng văn bản (`Từ Nhật | Cách đọc | Nghĩa Việt | Từ loại | Ví dụ JP | Nghĩa ví dụ`).
  - Chế độ ôn tập toàn màn hình kèm phát âm tiếng Nhật (`AVSpeechSynthesizer`).
  - Tự động nhận diện App Group từ `embedded.mobileprovision` để tương thích với SideStore / AltStore.

---

## Cách build file `.ipa` miễn phí trên GitHub

1. Tạo một repository mới trên GitHub (khuyên dùng **Public** để chạy GitHub Actions macOS miễn phí không giới hạn).
2. Mở terminal tại thư mục dự án trên Windows và đẩy code lên GitHub:
   ```bash
   git init
   git add .
   git commit -m "Initial FlashCard JP app and widget"
   git branch -M main
   git remote add origin https://github.com/<ten-tai-khoan>/<ten-repo>.git
   git push -u origin main
   ```
3. Vào tab **Actions** trên GitHub -> chọn workflow **Build Unsigned iOS IPA** (tự chạy khi push, hoặc bấm **Run workflow**).
4. Sau khi build xong (~2–4 phút), kéo xuống mục **Artifacts** và tải `FlashCardJP-unsigned-ipa.zip` về máy, giải nén ra file `FlashCardJP-unsigned.ipa`.

---

## Cách cài file `.ipa` lên iPhone miễn phí (không cần Apple Developer $99/năm)

### Khuyên dùng: SideStore (hoặc AltStore)
1. Cài **SideStore** lên iPhone theo hướng dẫn trên trang chủ SideStore (chỉ cần cắm máy tính Windows lần đầu).
2. Chuyển file `FlashCardJP-unsigned.ipa` vào iPhone (qua iCloud Drive / Telegram / AirDrop / Files).
3. Mở **SideStore** -> chọn `+` -> chọn file `FlashCardJP-unsigned.ipa` -> nhập Apple ID thường của bạn để tự ký và cài đặt.
   - Khi SideStore hỏi về **App Extensions / App Groups**, hãy chọn **giữ nguyên App Extensions** để cả App chính và Widget đều được cài và dùng chung dữ liệu.
4. Sau khi cài xong:
   - Mở app **FlashCard JP** ít nhất 1 lần trước khi thêm Widget.
   - Vào tab **Widget** trong app để kiểm tra trạng thái *App Group đang hoạt động*.
   - Ra màn hình chính iPhone -> nhấn giữ -> **Thêm tiện ích (+)** -> tìm **FlashCard Tiếng Nhật** -> chọn cỡ ngang.

> **Lưu ý về giới hạn Apple ID miễn phí:** Apple giới hạn tối đa **3 App ID** hoạt động cùng lúc và cần gia hạn mỗi 7 ngày (SideStore có thể tự gia hạn qua Wi-Fi ngay trên iPhone). App này gồm 2 target (App chính + Widget Extension) nên sẽ dùng 2 App ID.
