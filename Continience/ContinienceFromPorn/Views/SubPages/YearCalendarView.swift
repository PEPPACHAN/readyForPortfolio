import SwiftUI

struct YearCalendarView: View {
    
    @Environment(\.presentationMode) var presentationMode
    
    @StateObject private var appProperties = AppProperties.shared
    
    @State private var selectedDate: Date?
    
    private var calendar: Calendar {
        var cal = Calendar.current
        cal.firstWeekday = 2
        return cal
    }
    
    private let weekdays = ["M", "T", "W", "T", "F", "S", "S"]
    private let colors = AppColors()
    private let screen = UIScreen.main.bounds
    
    @AppStorage("day") private var day = 1
    @AppStorage("month") private var month = 1
    @AppStorage("year") private var year = 1990
    
    var body: some View {
        VStack {
            
            RoundedRectangle(cornerRadius: 25)
                .foregroundStyle(colors.circleBG)
                .frame(height: 200)
                .overlay(alignment: .bottom) {

                    HStack {
                        ForEach(weekdays.indices, id: \.self) { index in
                            Text(weekdays[index])
                                .font(.custom("Kolobov Lineyka", size: 18.09))
                                .foregroundColor(getWeekdayColor(index: index))
                                .frame(maxWidth: .infinity)
                        }
                    }
                    .padding()
                }
                .padding(.bottom, 20)
                .offset(y: -screen.height/30)
            
            ScrollView {
                VStack(spacing: 20) {
                    
                    let currentYear = calendar.component(.year, from: Date())
                    

                    ForEach(1...12, id: \.self) { month in
                        VStack(alignment: .center) {
                            Text("\(monthName(month).changeLocale(lang: .lang))")
                                .font(.custom("Kolobov Lineyka", size: 18))
                                .foregroundColor(.white)
                                .padding(.leading, 15)
                            
                            let days = getDaysOfMonth(year: currentYear, month: month)
                            
                            LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 7), spacing: 10) {
                                ForEach(days, id: \.self) { date in
                                    if let date = date {
                                        VStack(spacing: 0) {

                                            if let selectedDate = selectedDate, calendar.isDate(date, inSameDayAs: selectedDate) {
                                                Text("Start".changeLocale(lang: .lang))
                                                    .font(.custom("Kolobov Lineyka", size: 13))
                                                    .frame(maxWidth: .infinity)
                                                    .lineLimit(1)
                                                    .minimumScaleFactor(0.7)
                                            }

                                            Text("\(calendar.component(.day, from: date))")
                                                .font(.custom("Kolobov Lineyka", size: 18.09))
                                                .foregroundColor(getTextColor(for: date))
                                                .frame(width: 40, height: 40)
                                                .background(getBackgroundColor(for: date))
                                                .clipShape(Circle())
                                        }
                                        .offset(y: -6)
                                    } else {
                                        Text("").frame(width: 40, height: 40)
                                    }
                                }
                            }
                            .padding(.horizontal)
                        }
                    }
                }
            }
            .frame(height: screen.height/1.3)
            .offset(y: -screen.height/30)
            .padding(.bottom, 60)
            
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(colors.mainBGColor)
        .onAppear{
            selectedDate = Calendar.current.date(from: DateComponents(year: year, month: month, day: day)) ?? Date()
        }
        .padding(.bottom, 20)
        .navigationBarBackButtonHidden(true)
        .toolbar {
            ToolbarItem(placement: .navigationBarLeading) {
                Button(action: {
                    presentationMode.wrappedValue.dismiss()
                }) {
                    Circle()
                        .frame(width: 43)
                        .foregroundStyle(colors.checkmarkCircleBG)
                        .overlay {
                            Image(systemName: "chevron.left")
                                .font(.system(size: 13, weight: .medium))
                                .foregroundColor(.white)
                        }
                }
            }
            
            ToolbarItem(placement: .principal) {
                Text("Calendar".changeLocale(lang: .lang))
                    .font(.custom("ActayWide-bold", size: 20))
                    .foregroundStyle(.white)
                    .frame(width: 101)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
            }
            
            ToolbarItem(placement: .navigationBarTrailing) {
                HStack {
                    Circle()
                        .foregroundStyle(.white.opacity(0.15))
                        .frame(width: 35)
                        .overlay {
                            Image("fire")
                                .resizable()
                                .frame(width: 27, height: 27)
                        }
                    Text("\(Int(appProperties.streak))")
                        .font(.custom("Kolobov Lineyka", size: 17.5))
                        .foregroundStyle(.white)
                        .padding(.horizontal, 8)
                }
                .frame(height: 35)
                .padding(.trailing, 19)
                .padding(2)
                .background(colors.accentColor)
                .cornerRadius(116.67)
                .padding(.top, 48)
                .offset(y: -25)
                
            }
            
        }
    }
    

    func getWeekdayColor(index: Int) -> Color {
        let todayWeekdayIndex = (calendar.component(.weekday, from: Date()) + 5) % 7
        return index == todayWeekdayIndex ? .white : colors.calendarWeekday
    }
    
    func getDaysOfMonth(year: Int, month: Int) -> [Date?] {
        let components = DateComponents(year: year, month: month)
        guard let firstDayOfMonth = calendar.date(from: components) else { return [] }
        
        let range = calendar.range(of: .day, in: .month, for: firstDayOfMonth)!
        let days = range.map { calendar.date(byAdding: .day, value: $0 - 1, to: firstDayOfMonth) }
        
        let weekday = (calendar.component(.weekday, from: firstDayOfMonth) + 5) % 7
        let emptyDays = weekday
        
        return Array(repeating: nil, count: emptyDays) + days
    }
    
    func getBackgroundColor(for date: Date) -> Color {
        let today = Date()
        if calendar.isDate(date, inSameDayAs: today) {
            return Color.purple
        }
        return Color.clear
    }
    
    func getTextColor(for date: Date) -> Color {
        let today = Date()
        if calendar.isDate(date, inSameDayAs: selectedDate ?? Date()) {
            return Color.white
        }
        
        if calendar.isDate(date, inSameDayAs: today) {
            return Color.white
        }
        
        return colors.calendarDays
    }
    
    func monthName(_ month: Int) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "LLLL"
        return formatter.monthSymbols[month - 1]
    }
}

struct YearCalendarView_Previews: PreviewProvider {
    static var previews: some View {
        YearCalendarView()
            .preferredColorScheme(.dark)
    }
}
