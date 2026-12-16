import Foundation
import SwiftUI

struct CardVisual {
    let emoji: String
    let symbol: String
    let gradientColors: [Color]
}

enum CardIllustrationResolver {
    private struct Rule {
        let keywords: [String]
        let emoji: String
        let symbol: String
        let colors: [Color]
    }

    private static let rules: [Rule] = [
        Rule(
            keywords: ["nỗ lực", "cố gắng", "thực lực", "thể lực", "dũng cảm", "dũng khí", "động lực", "mạnh lên", "tăng cường"],
            emoji: "💪", symbol: "figure.strengthtraining.traditional",
            colors: [Color(red: 0.90, green: 0.34, blue: 0.25), Color(red: 0.96, green: 0.58, blue: 0.30)]
        ),
        Rule(
            keywords: ["thành công", "chiến thắng", "thắng", "top", "cao nhất", "kỷ lục", "xuất chúng", "tuyệt vời", "tốt nhất"],
            emoji: "🏆", symbol: "trophy.fill",
            colors: [Color(red: 0.88, green: 0.62, blue: 0.12), Color(red: 0.96, green: 0.78, blue: 0.30)]
        ),
        Rule(
            keywords: ["thất bại", "thua", "sai", "lỗi", "nhầm", "hỏng", "vỡ", "gãy", "nứt", "thiệt hại", "phá sản"],
            emoji: "⚠️", symbol: "exclamationmark.triangle.fill",
            colors: [Color(red: 0.82, green: 0.25, blue: 0.25), Color(red: 0.92, green: 0.45, blue: 0.38)]
        ),
        Rule(
            keywords: ["cao tuổi", "bà", "ông", "lớn tuổi", "già"],
            emoji: "👴", symbol: "person.fill",
            colors: [Color(red: 0.48, green: 0.44, blue: 0.68), Color(red: 0.68, green: 0.64, blue: 0.84)]
        ),
        Rule(
            keywords: ["trẻ", "con", "em", "sinh ra", "ra đời", "đẻ", "nuôi dạy", "bế", "ẵm", "trưởng thành"],
            emoji: "🌱", symbol: "leaf.fill",
            colors: [Color(red: 0.18, green: 0.68, blue: 0.44), Color(red: 0.42, green: 0.82, blue: 0.58)]
        ),
        Rule(
            keywords: ["hơn tuổi", "bề trên", "tiền bối", "hậu bối", "cấp trên", "lãnh đạo", "giám đốc", "đại biểu", "chính chủ"],
            emoji: "👔", symbol: "person.badge.shield.checkmark.fill",
            colors: [Color(red: 0.22, green: 0.38, blue: 0.68), Color(red: 0.38, green: 0.56, blue: 0.85)]
        ),
        Rule(
            keywords: ["người quen", "bạn", "đối tác", "gặp", "hẹn", "liên lạc", "quan hệ", "hợp tác", "giao tiếp", "bắt tay", "mời", "rủ", "lẫn nhau"],
            emoji: "🤝", symbol: "person.2.fill",
            colors: [Color(red: 0.15, green: 0.55, blue: 0.78), Color(red: 0.36, green: 0.74, blue: 0.90)]
        ),
        Rule(
            keywords: ["tham gia", "tham dự", "có mặt", "vắng mặt", "tổ chức", "bầu cử", "đoàn thể", "tập hợp"],
            emoji: "🙋", symbol: "person.3.fill",
            colors: [Color(red: 0.36, green: 0.42, blue: 0.84), Color(red: 0.56, green: 0.62, blue: 0.94)]
        ),
        Rule(
            keywords: ["sinh nhật", "ngày tháng", "năm", "thế kỷ", "hiện đại", "thời hạn", "kỳ hạn", "cuối năm", "bắt đầu", "đầu tiên", "cuối cùng", "trôi qua", "kịp giờ", "muộn", "trễ", "sớm", "thời gian", "hạn cuối", "trước", "sau", "tuần"],
            emoji: "🗓️", symbol: "calendar",
            colors: [Color(red: 0.82, green: 0.34, blue: 0.44), Color(red: 0.93, green: 0.54, blue: 0.60)]
        ),
        Rule(
            keywords: ["quê hương", "nhà", "về nước", "về quê", "chuyển nhà", "gia đình", "ban công", "sàn", "vườn", "dọn dẹp", "căn phòng", "sống"],
            emoji: "🏠", symbol: "house.fill",
            colors: [Color(red: 0.86, green: 0.48, blue: 0.24), Color(red: 0.95, green: 0.68, blue: 0.42)]
        ),
        Rule(
            keywords: ["trường", "học", "thi đỗ", "trúng tuyển", "tốt nghiệp", "bằng cấp", "nghiên cứu", "đọc sách", "sách", "viết", "dịch", "phiên dịch", "thông dịch", "chỉ dạy", "dạy", "thư viện", "học lên", "bỏ học"],
            emoji: "📚", symbol: "books.vertical.fill",
            colors: [Color(red: 0.16, green: 0.56, blue: 0.64), Color(red: 0.34, green: 0.74, blue: 0.78)]
        ),
        Rule(
            keywords: ["kế hoạch", "sắp xếp", "chỉnh sửa", "kiểm điểm", "đề án", "đề xuất", "nội dung", "điều kiện", "chủ đề", "kết quả", "giải quyết", "thực hành", "xác nhận"],
            emoji: "📋", symbol: "list.clipboard.fill",
            colors: [Color(red: 0.24, green: 0.52, blue: 0.76), Color(red: 0.44, green: 0.68, blue: 0.88)]
        ),
        Rule(
            keywords: ["tìm việc", "nghỉ việc", "thất nghiệp", "làm thêm giờ", "công ty", "văn phòng", "làm thêm", "phỏng vấn", "hợp đồng", "kinh doanh", "buôn bán", "quản lý", "danh thiếp", "đăng ký", "ứng tuyển", "giấy phép", "bằng lái", "chứng minh"],
            emoji: "💼", symbol: "briefcase.fill",
            colors: [Color(red: 0.26, green: 0.36, blue: 0.56), Color(red: 0.44, green: 0.56, blue: 0.76)]
        ),
        Rule(
            keywords: ["đi làm", "tàu", "xe đạp", "xe buýt", "xe máy", "mô tô", "tắc đường", "kẹt xe", "con đường", "dốc", "đường tắt", "rẽ", "lái", "phanh", "mũ bảo hiểm", "đụng", "va vào"],
            emoji: "🚆", symbol: "tram.fill",
            colors: [Color(red: 0.18, green: 0.49, blue: 0.90), Color(red: 0.38, green: 0.68, blue: 0.96)]
        ),
        Rule(
            keywords: ["tham quan", "du lịch", "máy bay", "thành phố", "địa phương", "quốc tế", "quốc tịch", "phương đông", "phương tây", "thế giới", "chùa", "lễ hội", "phong cảnh"],
            emoji: "✈️", symbol: "airplane",
            colors: [Color(red: 0.14, green: 0.58, blue: 0.86), Color(red: 0.38, green: 0.78, blue: 0.94)]
        ),
        Rule(
            keywords: ["mặt trời", "nắng", "nóng", "ấm", "nhiệt độ", "oi bức", "chói", "chiếu"],
            emoji: "☀️", symbol: "sun.max.fill",
            colors: [Color(red: 0.92, green: 0.54, blue: 0.14), Color(red: 0.98, green: 0.74, blue: 0.26)]
        ),
        Rule(
            keywords: ["mưa", "mùa mưa", "ướt", "độ ẩm", "hơi ẩm", "nấm mốc", "bão", "tràn", "đổ", "chảy"],
            emoji: "🌧️", symbol: "cloud.rain.fill",
            colors: [Color(red: 0.24, green: 0.48, blue: 0.74), Color(red: 0.44, green: 0.66, blue: 0.88)]
        ),
        Rule(
            keywords: ["lạnh", "nguội", "mùa đông", "làm lạnh", "khô", "làm khô"],
            emoji: "❄️", symbol: "snowflake",
            colors: [Color(red: 0.24, green: 0.64, blue: 0.88), Color(red: 0.54, green: 0.82, blue: 0.96)]
        ),
        Rule(
            keywords: ["cháy", "đốt", "sôi", "nóng lên", "hâm", "năng lượng", "tàn", "tro"],
            emoji: "🔥", symbol: "flame.fill",
            colors: [Color(red: 0.88, green: 0.28, blue: 0.18), Color(red: 0.96, green: 0.52, blue: 0.22)]
        ),
        Rule(
            keywords: ["tiền", "tiết kiệm", "tiền lẻ", "thuế", "tăng giá", "giảm giá", "máy tính tiền", "hóa đơn", "kế toán", "tính toán", "chia đều", "cho mượn", "mượn", "vay", "lương", "tặng", "đắt", "giá cả"],
            emoji: "💰", symbol: "banknote.fill",
            colors: [Color(red: 0.14, green: 0.62, blue: 0.42), Color(red: 0.34, green: 0.78, blue: 0.56)]
        ),
        Rule(
            keywords: ["ăn", "uống", "món", "tiệc", "đồ ăn", "trái cây", "tráng miệng", "nấu", "luộc", "chiên", "rán", "nướng", "hấp", "ninh", "ngon", "chua", "tủ lạnh", "gọi món", "khát", "ngấy", "thịt", "cá", "vỏ", "ngửi", "cà phê"],
            emoji: "🍱", symbol: "fork.knife",
            colors: [Color(red: 0.88, green: 0.36, blue: 0.28), Color(red: 0.96, green: 0.58, blue: 0.44)]
        ),
        Rule(
            keywords: ["cửa hàng", "mua", "siêu thị", "sản phẩm", "đặt hàng", "gói", "nhãn", "thương hiệu", "thuê", "tái chế", "tiện ích", "tiêu dùng", "sản xuất"],
            emoji: "🛍️", symbol: "bag.fill",
            colors: [Color(red: 0.76, green: 0.28, blue: 0.54), Color(red: 0.90, green: 0.48, blue: 0.68)]
        ),
        Rule(
            keywords: ["chữa", "bệnh", "hồi phục", "thuốc", "máu", "kiểm tra", "triệu chứng", "dinh dưỡng", "phẫu thuật", "tử vong", "chết", "sinh mạng", "ngứa", "khỏe", "kính áp tròng", "đau", "bảo vệ"],
            emoji: "🏥", symbol: "cross.case.fill",
            colors: [Color(red: 0.84, green: 0.24, blue: 0.34), Color(red: 0.94, green: 0.46, blue: 0.54)]
        ),
        Rule(
            keywords: ["màn hình", "máy tính", "điện thoại", "kỹ thuật số", "virus", "tin nhắn", "micro", "ghi hình", "ảnh", "chụp", "lời nhắn", "báo cáo", "quảng cáo", "tuyên truyền", "truyền thông", "phóng sự", "kí sự", "thông báo"],
            emoji: "📱", symbol: "iphone",
            colors: [Color(red: 0.32, green: 0.36, blue: 0.82), Color(red: 0.52, green: 0.56, blue: 0.94)]
        ),
        Rule(
            keywords: ["nhạc", "biểu diễn", "nghệ thuật", "vẽ", "sơn", "trang trí", "nhảy", "câu chuyện", "tác giả", "tiêu đề", "chủ đề", "bảo tồn"],
            emoji: "🎨", symbol: "paintpalette.fill",
            colors: [Color(red: 0.62, green: 0.32, blue: 0.82), Color(red: 0.80, green: 0.52, blue: 0.94)]
        ),
        Rule(
            keywords: ["yêu", "hẹn hò", "hạnh phúc", "vui", "niềm vui", "cười", "cảm động", "cảm ơn", "cảm tạ", "xin lỗi", "tin tưởng", "mong muốn", "ước", "chúc mừng", "ăn mừng", "cầu nguyện", "ôm", "thân thiết"],
            emoji: "❤️", symbol: "heart.fill",
            colors: [Color(red: 0.88, green: 0.26, blue: 0.44), Color(red: 0.96, green: 0.50, blue: 0.62)]
        ),
        Rule(
            keywords: ["buồn", "giận", "tức", "sốc", "lo", "bất an", "căng thẳng", "nóng lòng", "ghen", "hối tiếc", "hối hận", "bắt nạt", "xấu tính", "phàn nàn", "khổ", "nhẫn nại", "làm phiền", "ngại", "khách khí", "thất lễ", "bất mãn"],
            emoji: "😥", symbol: "cloud.fill",
            colors: [Color(red: 0.42, green: 0.48, blue: 0.64), Color(red: 0.60, green: 0.66, blue: 0.80)]
        ),
        Rule(
            keywords: ["nói", "hỏi", "kêu", "gào", "im lặng", "đùa", "ý kiến", "suy nghĩ", "tưởng tượng", "hiểu", "nhớ", "quên", "tin đồn", "kể", "thổ lộ", "lời khuyên", "trả lời", "từ chối"],
            emoji: "💬", symbol: "bubble.left.and.bubble.right.fill",
            colors: [Color(red: 0.16, green: 0.58, blue: 0.72), Color(red: 0.36, green: 0.76, blue: 0.86)]
        ),
        Rule(
            keywords: ["ngủ", "thức dậy", "tỉnh", "nghỉ", "thong thả", "mệt", "thức suốt đêm", "đêm", "say"],
            emoji: "🌙", symbol: "moon.stars.fill",
            colors: [Color(red: 0.24, green: 0.28, blue: 0.62), Color(red: 0.44, green: 0.48, blue: 0.82)]
        ),
        Rule(
            keywords: ["tranh", "đấu", "bắt", "trộm", "giết", "đánh", "đấm", "đá", "cấm", "cảnh sát", "luật", "quy định", "trách nhiệm", "rút thăm", "xổ số", "chống"],
            emoji: "🛡️", symbol: "shield.fill",
            colors: [Color(red: 0.38, green: 0.42, blue: 0.52), Color(red: 0.56, green: 0.60, blue: 0.70)]
        ),
        Rule(
            keywords: ["đồng phục", "trang điểm", "thời trang", "lòe loẹt", "giản dị", "bảnh", "gấp", "lau", "rửa", "bột giặt", "rách", "bẩn", "sạch", "gương", "mũ"],
            emoji: "✨", symbol: "sparkles",
            colors: [Color(red: 0.72, green: 0.34, blue: 0.74), Color(red: 0.88, green: 0.54, blue: 0.88)]
        ),
        Rule(
            keywords: ["thiên nhiên", "môi trường", "tài nguyên", "rừng", "sông", "hoa", "nở", "tàn", "nuôi", "chó", "chim", "côn trùng", "cắn", "đào", "hố", "cỏ", "anh đào"],
            emoji: "🌿", symbol: "camera.macro",
            colors: [Color(red: 0.16, green: 0.64, blue: 0.46), Color(red: 0.38, green: 0.80, blue: 0.60)]
        ),
        Rule(
            keywords: ["tòa nhà", "xây dựng", "sửa chữa", "cửa", "mở", "đóng", "treo", "đèn", "mất điện", "dụng cụ", "chiều cao", "cân nặng", "khoảng cách", "chiều rộng", "độ", "sâu", "nông", "đếm", "thứ tự", "gấp đôi", "phần trăm", "trung bình"],
            emoji: "📐", symbol: "wrench.and.screwdriver.fill",
            colors: [Color(red: 0.82, green: 0.44, blue: 0.18), Color(red: 0.94, green: 0.64, blue: 0.36)]
        ),
        Rule(
            keywords: ["chơi", "thể thao", "tập thể dục", "cổ vũ", "vỗ tay", "trò chơi", "bơi", "chạy"],
            emoji: "🎯", symbol: "figure.run",
            colors: [Color(red: 0.18, green: 0.60, blue: 0.84), Color(red: 0.40, green: 0.76, blue: 0.94)]
        ),
    ]

    private static let fallbackPalettes: [(emoji: String, colors: [Color])] = [
        ("📘", [Color(red: 0.22, green: 0.48, blue: 0.86), Color(red: 0.42, green: 0.66, blue: 0.95)]),
        ("⚡", [Color(red: 0.84, green: 0.34, blue: 0.36), Color(red: 0.94, green: 0.56, blue: 0.48)]),
        ("💎", [Color(red: 0.14, green: 0.60, blue: 0.56), Color(red: 0.36, green: 0.78, blue: 0.72)]),
        ("🔖", [Color(red: 0.52, green: 0.36, blue: 0.82), Color(red: 0.72, green: 0.54, blue: 0.92)]),
        ("🌸", [Color(red: 0.86, green: 0.36, blue: 0.54), Color(red: 0.96, green: 0.58, blue: 0.72)]),
        ("🧭", [Color(red: 0.82, green: 0.50, blue: 0.18), Color(red: 0.94, green: 0.70, blue: 0.38)]),
    ]

    static func resolve(for card: FlashCard) -> CardVisual {
        let searchable = "\(card.vietnameseMeaning) \(card.japaneseWord) \(card.exampleVietnamese)".lowercased()
        for rule in rules {
            if rule.keywords.contains(where: { searchable.contains($0) }) {
                return CardVisual(
                    emoji: rule.emoji,
                    symbol: card.symbolFallback ?? rule.symbol,
                    gradientColors: rule.colors
                )
            }
        }

        // Fallback by WordType with deterministic color variation based on word scalar sum
        let scalarSum = card.japaneseWord.unicodeScalars.reduce(0) { $0 + Int($1.value) }
        let palette = fallbackPalettes[scalarSum % fallbackPalettes.count]

        let defaultEmoji: String
        let defaultSymbol: String
        switch card.wordType {
        case .noun:
            defaultEmoji = palette.emoji
            defaultSymbol = "character.book.closed.fill"
        case .verb1, .verb2, .verb3:
            defaultEmoji = "⚡"
            defaultSymbol = "bolt.fill"
        case .iAdjective, .naAdjective:
            defaultEmoji = "✨"
            defaultSymbol = "sparkles"
        case .adverb:
            defaultEmoji = "🧭"
            defaultSymbol = "wind"
        case .particle, .expression:
            defaultEmoji = "💬"
            defaultSymbol = "quote.bubble.fill"
        case .other:
            defaultEmoji = "🔖"
            defaultSymbol = "bookmark.fill"
        }

        return CardVisual(
            emoji: defaultEmoji,
            symbol: card.symbolFallback ?? defaultSymbol,
            gradientColors: [
                card.wordType.badgeColor.opacity(0.92),
                palette.colors[1].opacity(0.75)
            ]
        )
    }
}
