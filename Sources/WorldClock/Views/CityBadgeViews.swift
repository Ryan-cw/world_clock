import SwiftUI
import WorldClockKit

struct CityFlagView: View {
    let city: CityDefinition

    var body: some View {
        Text(flag)
            .font(.system(size: 17))
            .accessibilityHidden(true)
    }

    private var flag: String {
        switch city.country {
        case "中国": "🇨🇳"
        case "中国香港": "🇭🇰"
        case "中国台湾": "🇹🇼"
        case "英国": "🇬🇧"
        case "美国": "🇺🇸"
        case "日本": "🇯🇵"
        case "韩国": "🇰🇷"
        case "新加坡": "🇸🇬"
        case "泰国": "🇹🇭"
        case "马来西亚": "🇲🇾"
        case "印度尼西亚": "🇮🇩"
        case "菲律宾": "🇵🇭"
        case "越南": "🇻🇳"
        case "印度": "🇮🇳"
        case "孟加拉国": "🇧🇩"
        case "尼泊尔": "🇳🇵"
        case "斯里兰卡": "🇱🇰"
        case "缅甸": "🇲🇲"
        case "阿联酋": "🇦🇪"
        case "沙特阿拉伯": "🇸🇦"
        case "伊朗": "🇮🇷"
        case "以色列": "🇮🇱"
        case "土耳其": "🇹🇷"
        case "伊拉克": "🇮🇶"
        case "巴基斯坦": "🇵🇰"
        case "哈萨克斯坦": "🇰🇿"
        case "乌兹别克斯坦": "🇺🇿"
        case "俄罗斯": "🇷🇺"
        case "爱尔兰": "🇮🇪"
        case "法国": "🇫🇷"
        case "德国": "🇩🇪"
        case "荷兰": "🇳🇱"
        case "比利时": "🇧🇪"
        case "西班牙": "🇪🇸"
        case "葡萄牙": "🇵🇹"
        case "意大利": "🇮🇹"
        case "瑞士": "🇨🇭"
        case "奥地利": "🇦🇹"
        case "丹麦": "🇩🇰"
        case "挪威": "🇳🇴"
        case "瑞典": "🇸🇪"
        case "芬兰": "🇫🇮"
        case "希腊": "🇬🇷"
        case "波兰": "🇵🇱"
        case "捷克": "🇨🇿"
        case "匈牙利": "🇭🇺"
        case "罗马尼亚": "🇷🇴"
        case "乌克兰": "🇺🇦"
        case "塞尔维亚": "🇷🇸"
        case "加拿大": "🇨🇦"
        case "墨西哥": "🇲🇽"
        case "哥伦比亚": "🇨🇴"
        case "秘鲁": "🇵🇪"
        case "智利": "🇨🇱"
        case "阿根廷": "🇦🇷"
        case "巴西": "🇧🇷"
        case "委内瑞拉": "🇻🇪"
        case "埃及": "🇪🇬"
        case "南非": "🇿🇦"
        case "肯尼亚": "🇰🇪"
        case "尼日利亚": "🇳🇬"
        case "摩洛哥": "🇲🇦"
        case "加纳": "🇬🇭"
        case "埃塞俄比亚": "🇪🇹"
        case "澳大利亚": "🇦🇺"
        case "新西兰": "🇳🇿"
        case "斐济": "🇫🇯"
        default: "🌐"
        }
    }
}

struct CityDaypartBadge: View {
    let date: Date
    let timeZone: TimeZone
    var compact = false

    private var daypart: Daypart {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = timeZone
        let hour = calendar.component(.hour, from: date)
        return switch hour {
        case 6..<9: .dawn
        case 9..<16: .day
        case 16..<19: .evening
        default: .night
        }
    }

    var body: some View {
        HStack(spacing: 4) {
            Image(systemName: daypart.symbol)
            if !compact {
                Text(daypart.label)
            }
        }
        .font(.system(size: compact ? 9 : 10, weight: .semibold))
        .foregroundStyle(daypart.color)
        .padding(.horizontal, compact ? 6 : 8)
        .padding(.vertical, compact ? 3 : 4)
        .background(daypart.color.opacity(0.14), in: Capsule())
        .accessibilityLabel(daypart.label)
    }
}

private enum Daypart {
    case dawn
    case day
    case evening
    case night

    var label: String {
        switch self {
        case .dawn: "清晨"
        case .day: "白天"
        case .evening: "傍晚"
        case .night: "深夜"
        }
    }

    var symbol: String {
        switch self {
        case .dawn: "sunrise.fill"
        case .day: "sun.max.fill"
        case .evening: "sunset.fill"
        case .night: "moon.stars.fill"
        }
    }

    var color: Color {
        switch self {
        case .dawn: Color(red: 0.98, green: 0.52, blue: 0.28)
        case .day: Color(red: 0.98, green: 0.74, blue: 0.22)
        case .evening: Color(red: 0.97, green: 0.59, blue: 0.23)
        case .night: Color(red: 0.58, green: 0.61, blue: 0.98)
        }
    }
}
