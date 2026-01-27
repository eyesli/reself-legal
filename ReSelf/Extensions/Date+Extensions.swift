//
//  Date+Extensions.swift
//  ReSelf
//
//  Date 扩展
//

import Foundation

extension Date {
    /// 获取今天的开始时间
    var startOfDay: Date {
        Calendar.current.startOfDay(for: self)
    }
    
    /// 获取今天的结束时间
    var endOfDay: Date {
        var components = DateComponents()
        components.day = 1
        components.second = -1
        return Calendar.current.date(byAdding: components, to: startOfDay)!
    }
    
    /// 获取本周的开始时间
    var startOfWeek: Date {
        let calendar = Calendar.current
        let components = calendar.dateComponents([.yearForWeekOfYear, .weekOfYear], from: self)
        return calendar.date(from: components)!
    }
    
    /// 获取本月的开始时间
    var startOfMonth: Date {
        let calendar = Calendar.current
        let components = calendar.dateComponents([.year, .month], from: self)
        return calendar.date(from: components)!
    }
    
    /// 获取本年的开始时间
    var startOfYear: Date {
        let calendar = Calendar.current
        let components = calendar.dateComponents([.year], from: self)
        return calendar.date(from: components)!
    }
    
    /// 是否是今天
    var isToday: Bool {
        Calendar.current.isDateInToday(self)
    }
    
    /// 是否是昨天
    var isYesterday: Bool {
        Calendar.current.isDateInYesterday(self)
    }
    
    /// 是否是本周
    var isThisWeek: Bool {
        Calendar.current.isDate(self, equalTo: Date(), toGranularity: .weekOfYear)
    }
    
    /// 是否是本月
    var isThisMonth: Bool {
        Calendar.current.isDate(self, equalTo: Date(), toGranularity: .month)
    }
    
    /// 是否是本年
    var isThisYear: Bool {
        Calendar.current.isDate(self, equalTo: Date(), toGranularity: .year)
    }
    
    /// 距离现在的天数
    var daysFromNow: Int {
        let calendar = Calendar.current
        let components = calendar.dateComponents([.day], from: self, to: Date())
        return components.day ?? 0
    }
    
    /// 距离现在的小时数
    var hoursFromNow: Int {
        let calendar = Calendar.current
        let components = calendar.dateComponents([.hour], from: self, to: Date())
        return components.hour ?? 0
    }
    
    /// 距离现在的分钟数
    var minutesFromNow: Int {
        let calendar = Calendar.current
        let components = calendar.dateComponents([.minute], from: self, to: Date())
        return components.minute ?? 0
    }
    
    /// 格式化为相对时间字符串
    var relativeString: String {
        let formatter = RelativeDateTimeFormatter()
        formatter.locale = Locale(identifier: "zh_CN")
        formatter.unitsStyle = .full
        return formatter.localizedString(for: self, relativeTo: Date())
    }
    
    /// 格式化为日期字符串
    func formatted(_ format: String) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = format
        formatter.locale = Locale(identifier: "zh_CN")
        return formatter.string(from: self)
    }
    
    /// 简短日期格式
    var shortDateString: String {
        formatted("M月d日")
    }
    
    /// 完整日期格式
    var fullDateString: String {
        formatted("yyyy年M月d日")
    }
    
    /// 时间格式
    var timeString: String {
        formatted("HH:mm")
    }
    
    /// 日期时间格式
    var dateTimeString: String {
        formatted("M月d日 HH:mm")
    }
    
    /// 获取小时 (0-23)
    var hour: Int {
        Calendar.current.component(.hour, from: self)
    }
    
    /// 获取星期几 (1-7, 1是周日)
    var weekday: Int {
        Calendar.current.component(.weekday, from: self)
    }
    
    /// 获取星期几的中文名称
    var weekdayName: String {
        let weekdays = ["周日", "周一", "周二", "周三", "周四", "周五", "周六"]
        return weekdays[weekday - 1]
    }
    
    /// 添加天数
    func addingDays(_ days: Int) -> Date {
        Calendar.current.date(byAdding: .day, value: days, to: self)!
    }
    
    /// 添加小时
    func addingHours(_ hours: Int) -> Date {
        Calendar.current.date(byAdding: .hour, value: hours, to: self)!
    }
    
    /// 获取两个日期之间的所有日期
    static func dates(from startDate: Date, to endDate: Date) -> [Date] {
        var dates: [Date] = []
        var currentDate = startDate
        
        while currentDate <= endDate {
            dates.append(currentDate)
            currentDate = currentDate.addingDays(1)
        }
        
        return dates
    }
}

// MARK: - Time Interval Extensions

extension TimeInterval {
    /// 转换为天数
    var days: Int {
        Int(self / 86400)
    }
    
    /// 转换为小时数
    var hours: Int {
        Int(self / 3600) % 24
    }
    
    /// 转换为分钟数
    var minutes: Int {
        Int(self / 60) % 60
    }
    
    /// 转换为秒数
    var seconds: Int {
        Int(self) % 60
    }
    
    /// 格式化为时间字符串 (天:时:分:秒)
    var formattedDuration: String {
        if days > 0 {
            return String(format: "%d天 %02d:%02d:%02d", days, hours, minutes, seconds)
        } else if hours > 0 {
            return String(format: "%02d:%02d:%02d", hours, minutes, seconds)
        } else {
            return String(format: "%02d:%02d", minutes, seconds)
        }
    }
}
