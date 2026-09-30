import Foundation

public struct CityDefinition: Identifiable, Codable, Hashable, Sendable {
    public let id: String
    public let name: String
    public let englishName: String
    public let country: String
    public let timeZoneIdentifier: String

    public init(id: String, name: String, englishName: String, country: String, timeZoneIdentifier: String) {
        self.id = id
        self.name = name
        self.englishName = englishName
        self.country = country
        self.timeZoneIdentifier = timeZoneIdentifier
    }

    public var timeZone: TimeZone {
        TimeZone(identifier: timeZoneIdentifier) ?? .current
    }
}

public enum CityCatalog {
    public static func localCity() -> CityDefinition {
        CityDefinition(
            id: "local",
            name: "本地时间",
            englishName: "Local time",
            country: "当前时区",
            timeZoneIdentifier: TimeZone.current.identifier
        )
    }

    public static let all: [CityDefinition] = [
        CityDefinition(id: "beijing", name: "北京", englishName: "Beijing", country: "中国", timeZoneIdentifier: "Asia/Shanghai"),
        CityDefinition(id: "shanghai", name: "上海", englishName: "Shanghai", country: "中国", timeZoneIdentifier: "Asia/Shanghai"),
        CityDefinition(id: "shenzhen", name: "深圳", englishName: "Shenzhen", country: "中国", timeZoneIdentifier: "Asia/Shanghai"),
        CityDefinition(id: "guangzhou", name: "广州", englishName: "Guangzhou", country: "中国", timeZoneIdentifier: "Asia/Shanghai"),
        CityDefinition(id: "chengdu", name: "成都", englishName: "Chengdu", country: "中国", timeZoneIdentifier: "Asia/Shanghai"),
        CityDefinition(id: "hong-kong", name: "香港", englishName: "Hong Kong", country: "中国香港", timeZoneIdentifier: "Asia/Hong_Kong"),
        CityDefinition(id: "taipei", name: "台北", englishName: "Taipei", country: "中国台湾", timeZoneIdentifier: "Asia/Taipei"),
        CityDefinition(id: "tokyo", name: "东京", englishName: "Tokyo", country: "日本", timeZoneIdentifier: "Asia/Tokyo"),
        CityDefinition(id: "osaka", name: "大阪", englishName: "Osaka", country: "日本", timeZoneIdentifier: "Asia/Tokyo"),
        CityDefinition(id: "seoul", name: "首尔", englishName: "Seoul", country: "韩国", timeZoneIdentifier: "Asia/Seoul"),
        CityDefinition(id: "singapore", name: "新加坡", englishName: "Singapore", country: "新加坡", timeZoneIdentifier: "Asia/Singapore"),
        CityDefinition(id: "bangkok", name: "曼谷", englishName: "Bangkok", country: "泰国", timeZoneIdentifier: "Asia/Bangkok"),
        CityDefinition(id: "kuala-lumpur", name: "吉隆坡", englishName: "Kuala Lumpur", country: "马来西亚", timeZoneIdentifier: "Asia/Kuala_Lumpur"),
        CityDefinition(id: "jakarta", name: "雅加达", englishName: "Jakarta", country: "印度尼西亚", timeZoneIdentifier: "Asia/Jakarta"),
        CityDefinition(id: "manila", name: "马尼拉", englishName: "Manila", country: "菲律宾", timeZoneIdentifier: "Asia/Manila"),
        CityDefinition(id: "ho-chi-minh", name: "胡志明市", englishName: "Ho Chi Minh City", country: "越南", timeZoneIdentifier: "Asia/Ho_Chi_Minh"),
        CityDefinition(id: "new-delhi", name: "新德里", englishName: "New Delhi", country: "印度", timeZoneIdentifier: "Asia/Kolkata"),
        CityDefinition(id: "dhaka", name: "达卡", englishName: "Dhaka", country: "孟加拉国", timeZoneIdentifier: "Asia/Dhaka"),
        CityDefinition(id: "kathmandu", name: "加德满都", englishName: "Kathmandu", country: "尼泊尔", timeZoneIdentifier: "Asia/Kathmandu"),
        CityDefinition(id: "colombo", name: "科伦坡", englishName: "Colombo", country: "斯里兰卡", timeZoneIdentifier: "Asia/Colombo"),
        CityDefinition(id: "yangon", name: "仰光", englishName: "Yangon", country: "缅甸", timeZoneIdentifier: "Asia/Yangon"),
        CityDefinition(id: "dubai", name: "迪拜", englishName: "Dubai", country: "阿联酋", timeZoneIdentifier: "Asia/Dubai"),
        CityDefinition(id: "riyadh", name: "利雅得", englishName: "Riyadh", country: "沙特阿拉伯", timeZoneIdentifier: "Asia/Riyadh"),
        CityDefinition(id: "tehran", name: "德黑兰", englishName: "Tehran", country: "伊朗", timeZoneIdentifier: "Asia/Tehran"),
        CityDefinition(id: "jerusalem", name: "耶路撒冷", englishName: "Jerusalem", country: "以色列", timeZoneIdentifier: "Asia/Jerusalem"),
        CityDefinition(id: "istanbul", name: "伊斯坦布尔", englishName: "Istanbul", country: "土耳其", timeZoneIdentifier: "Europe/Istanbul"),
        CityDefinition(id: "baghdad", name: "巴格达", englishName: "Baghdad", country: "伊拉克", timeZoneIdentifier: "Asia/Baghdad"),
        CityDefinition(id: "karachi", name: "卡拉奇", englishName: "Karachi", country: "巴基斯坦", timeZoneIdentifier: "Asia/Karachi"),
        CityDefinition(id: "almaty", name: "阿拉木图", englishName: "Almaty", country: "哈萨克斯坦", timeZoneIdentifier: "Asia/Almaty"),
        CityDefinition(id: "tashkent", name: "塔什干", englishName: "Tashkent", country: "乌兹别克斯坦", timeZoneIdentifier: "Asia/Tashkent"),
        CityDefinition(id: "moscow", name: "莫斯科", englishName: "Moscow", country: "俄罗斯", timeZoneIdentifier: "Europe/Moscow"),
        CityDefinition(id: "vladivostok", name: "符拉迪沃斯托克", englishName: "Vladivostok", country: "俄罗斯", timeZoneIdentifier: "Asia/Vladivostok"),

        CityDefinition(id: "london", name: "伦敦", englishName: "London", country: "英国", timeZoneIdentifier: "Europe/London"),
        CityDefinition(id: "dublin", name: "都柏林", englishName: "Dublin", country: "爱尔兰", timeZoneIdentifier: "Europe/Dublin"),
        CityDefinition(id: "paris", name: "巴黎", englishName: "Paris", country: "法国", timeZoneIdentifier: "Europe/Paris"),
        CityDefinition(id: "berlin", name: "柏林", englishName: "Berlin", country: "德国", timeZoneIdentifier: "Europe/Berlin"),
        CityDefinition(id: "amsterdam", name: "阿姆斯特丹", englishName: "Amsterdam", country: "荷兰", timeZoneIdentifier: "Europe/Amsterdam"),
        CityDefinition(id: "brussels", name: "布鲁塞尔", englishName: "Brussels", country: "比利时", timeZoneIdentifier: "Europe/Brussels"),
        CityDefinition(id: "madrid", name: "马德里", englishName: "Madrid", country: "西班牙", timeZoneIdentifier: "Europe/Madrid"),
        CityDefinition(id: "lisbon", name: "里斯本", englishName: "Lisbon", country: "葡萄牙", timeZoneIdentifier: "Europe/Lisbon"),
        CityDefinition(id: "rome", name: "罗马", englishName: "Rome", country: "意大利", timeZoneIdentifier: "Europe/Rome"),
        CityDefinition(id: "zurich", name: "苏黎世", englishName: "Zurich", country: "瑞士", timeZoneIdentifier: "Europe/Zurich"),
        CityDefinition(id: "vienna", name: "维也纳", englishName: "Vienna", country: "奥地利", timeZoneIdentifier: "Europe/Vienna"),
        CityDefinition(id: "stockholm", name: "斯德哥尔摩", englishName: "Stockholm", country: "瑞典", timeZoneIdentifier: "Europe/Stockholm"),
        CityDefinition(id: "oslo", name: "奥斯陆", englishName: "Oslo", country: "挪威", timeZoneIdentifier: "Europe/Oslo"),
        CityDefinition(id: "copenhagen", name: "哥本哈根", englishName: "Copenhagen", country: "丹麦", timeZoneIdentifier: "Europe/Copenhagen"),
        CityDefinition(id: "helsinki", name: "赫尔辛基", englishName: "Helsinki", country: "芬兰", timeZoneIdentifier: "Europe/Helsinki"),
        CityDefinition(id: "athens", name: "雅典", englishName: "Athens", country: "希腊", timeZoneIdentifier: "Europe/Athens"),
        CityDefinition(id: "warsaw", name: "华沙", englishName: "Warsaw", country: "波兰", timeZoneIdentifier: "Europe/Warsaw"),
        CityDefinition(id: "prague", name: "布拉格", englishName: "Prague", country: "捷克", timeZoneIdentifier: "Europe/Prague"),
        CityDefinition(id: "budapest", name: "布达佩斯", englishName: "Budapest", country: "匈牙利", timeZoneIdentifier: "Europe/Budapest"),
        CityDefinition(id: "bucharest", name: "布加勒斯特", englishName: "Bucharest", country: "罗马尼亚", timeZoneIdentifier: "Europe/Bucharest"),
        CityDefinition(id: "kyiv", name: "基辅", englishName: "Kyiv", country: "乌克兰", timeZoneIdentifier: "Europe/Kyiv"),
        CityDefinition(id: "belgrade", name: "贝尔格莱德", englishName: "Belgrade", country: "塞尔维亚", timeZoneIdentifier: "Europe/Belgrade"),

        CityDefinition(id: "new-york", name: "纽约", englishName: "New York", country: "美国", timeZoneIdentifier: "America/New_York"),
        CityDefinition(id: "boston", name: "波士顿", englishName: "Boston", country: "美国", timeZoneIdentifier: "America/New_York"),
        CityDefinition(id: "washington", name: "华盛顿", englishName: "Washington, D.C.", country: "美国", timeZoneIdentifier: "America/New_York"),
        CityDefinition(id: "chicago", name: "芝加哥", englishName: "Chicago", country: "美国", timeZoneIdentifier: "America/Chicago"),
        CityDefinition(id: "denver", name: "丹佛", englishName: "Denver", country: "美国", timeZoneIdentifier: "America/Denver"),
        CityDefinition(id: "los-angeles", name: "洛杉矶", englishName: "Los Angeles", country: "美国", timeZoneIdentifier: "America/Los_Angeles"),
        CityDefinition(id: "san-francisco", name: "旧金山", englishName: "San Francisco", country: "美国", timeZoneIdentifier: "America/Los_Angeles"),
        CityDefinition(id: "phoenix", name: "凤凰城", englishName: "Phoenix", country: "美国", timeZoneIdentifier: "America/Phoenix"),
        CityDefinition(id: "anchorage", name: "安克雷奇", englishName: "Anchorage", country: "美国", timeZoneIdentifier: "America/Anchorage"),
        CityDefinition(id: "honolulu", name: "檀香山", englishName: "Honolulu", country: "美国", timeZoneIdentifier: "Pacific/Honolulu"),
        CityDefinition(id: "toronto", name: "多伦多", englishName: "Toronto", country: "加拿大", timeZoneIdentifier: "America/Toronto"),
        CityDefinition(id: "vancouver", name: "温哥华", englishName: "Vancouver", country: "加拿大", timeZoneIdentifier: "America/Vancouver"),
        CityDefinition(id: "montreal", name: "蒙特利尔", englishName: "Montreal", country: "加拿大", timeZoneIdentifier: "America/Montreal"),
        CityDefinition(id: "mexico-city", name: "墨西哥城", englishName: "Mexico City", country: "墨西哥", timeZoneIdentifier: "America/Mexico_City"),
        CityDefinition(id: "bogota", name: "波哥大", englishName: "Bogota", country: "哥伦比亚", timeZoneIdentifier: "America/Bogota"),
        CityDefinition(id: "lima", name: "利马", englishName: "Lima", country: "秘鲁", timeZoneIdentifier: "America/Lima"),
        CityDefinition(id: "santiago", name: "圣地亚哥", englishName: "Santiago", country: "智利", timeZoneIdentifier: "America/Santiago"),
        CityDefinition(id: "buenos-aires", name: "布宜诺斯艾利斯", englishName: "Buenos Aires", country: "阿根廷", timeZoneIdentifier: "America/Argentina/Buenos_Aires"),
        CityDefinition(id: "sao-paulo", name: "圣保罗", englishName: "São Paulo", country: "巴西", timeZoneIdentifier: "America/Sao_Paulo"),
        CityDefinition(id: "caracas", name: "加拉加斯", englishName: "Caracas", country: "委内瑞拉", timeZoneIdentifier: "America/Caracas"),

        CityDefinition(id: "cairo", name: "开罗", englishName: "Cairo", country: "埃及", timeZoneIdentifier: "Africa/Cairo"),
        CityDefinition(id: "johannesburg", name: "约翰内斯堡", englishName: "Johannesburg", country: "南非", timeZoneIdentifier: "Africa/Johannesburg"),
        CityDefinition(id: "cape-town", name: "开普敦", englishName: "Cape Town", country: "南非", timeZoneIdentifier: "Africa/Johannesburg"),
        CityDefinition(id: "nairobi", name: "内罗毕", englishName: "Nairobi", country: "肯尼亚", timeZoneIdentifier: "Africa/Nairobi"),
        CityDefinition(id: "lagos", name: "拉各斯", englishName: "Lagos", country: "尼日利亚", timeZoneIdentifier: "Africa/Lagos"),
        CityDefinition(id: "casablanca", name: "卡萨布兰卡", englishName: "Casablanca", country: "摩洛哥", timeZoneIdentifier: "Africa/Casablanca"),
        CityDefinition(id: "accra", name: "阿克拉", englishName: "Accra", country: "加纳", timeZoneIdentifier: "Africa/Accra"),
        CityDefinition(id: "addis-ababa", name: "亚的斯亚贝巴", englishName: "Addis Ababa", country: "埃塞俄比亚", timeZoneIdentifier: "Africa/Addis_Ababa"),

        CityDefinition(id: "sydney", name: "悉尼", englishName: "Sydney", country: "澳大利亚", timeZoneIdentifier: "Australia/Sydney"),
        CityDefinition(id: "melbourne", name: "墨尔本", englishName: "Melbourne", country: "澳大利亚", timeZoneIdentifier: "Australia/Melbourne"),
        CityDefinition(id: "brisbane", name: "布里斯班", englishName: "Brisbane", country: "澳大利亚", timeZoneIdentifier: "Australia/Brisbane"),
        CityDefinition(id: "perth", name: "珀斯", englishName: "Perth", country: "澳大利亚", timeZoneIdentifier: "Australia/Perth"),
        CityDefinition(id: "adelaide", name: "阿德莱德", englishName: "Adelaide", country: "澳大利亚", timeZoneIdentifier: "Australia/Adelaide"),
        CityDefinition(id: "auckland", name: "奥克兰", englishName: "Auckland", country: "新西兰", timeZoneIdentifier: "Pacific/Auckland"),
        CityDefinition(id: "fiji", name: "苏瓦", englishName: "Suva", country: "斐济", timeZoneIdentifier: "Pacific/Fiji"),
        CityDefinition(id: "guam", name: "关岛", englishName: "Guam", country: "美国", timeZoneIdentifier: "Pacific/Guam")
    ]
}
