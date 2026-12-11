import SwiftUI

// 妊娠期计算工具
enum Gestation {
    static let days = 114

    static func dueDate(from date: Date) -> Date {
        Calendar.current.date(byAdding: .day, value: days, to: date) ?? date
    }

    static let formatter: DateFormatter = {
        let f = DateFormatter()
        f.locale = Locale(identifier: "zh_CN")
        f.dateFormat = "yyyy年M月d日 EEEE"
        return f
    }()

    static func format(_ date: Date) -> String { formatter.string(from: date) }

    static func daysBetween(_ from: Date, _ to: Date) -> Int {
        let cal = Calendar.current
        return cal.dateComponents([.day],
                                  from: cal.startOfDay(for: from),
                                  to: cal.startOfDay(for: to)).day ?? 0
    }
}

// 页面底部署名
struct Signature: ViewModifier {
    func body(content: Content) -> some View {
        content.safeAreaInset(edge: .bottom) {
            Text("郑泽川私人专用")
                .font(.footnote)
                .foregroundColor(.secondary)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 6)
                .background(Color(.systemGroupedBackground))
        }
    }
}

struct ContentView: View {
    var body: some View {
        TabView {
            HomeView()
                .tabItem { Label("产期", systemImage: "calendar") }
            QueryView()
                .tabItem { Label("查询", systemImage: "magnifyingglass") }
        }
        .accentColor(.pink)
        .environment(\.locale, Locale(identifier: "zh_CN"))
    }
}

// 首页：配种日期 + 预计分娩日期（配种日期会自动保存）
struct HomeView: View {
    @AppStorage("breedingDate") private var breedingTime: Double = Date().timeIntervalSince1970

    private var breedingDate: Date { Date(timeIntervalSince1970: breedingTime) }
    private var dueDate: Date { Gestation.dueDate(from: breedingDate) }

    private var binding: Binding<Date> {
        Binding(get: { breedingDate },
                set: { breedingTime = $0.timeIntervalSince1970 })
    }

    private var countdown: String {
        let left = Gestation.daysBetween(Date(), dueDate)
        if left > 0 { return "距预产期还有 \(left) 天" }
        if left == 0 { return "今天就是预产期" }
        return "已超过预产期 \(-left) 天"
    }

    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("配种日期")) {
                    DatePicker("选择日期", selection: binding, displayedComponents: .date)
                    Text(Gestation.format(breedingDate))
                        .font(.headline)
                }
                Section(header: Text("预计分娩日期（\(Gestation.days)天后）")) {
                    Text(Gestation.format(dueDate))
                        .font(.title2.bold())
                        .foregroundColor(.pink)
                    Text(countdown)
                        .foregroundColor(.secondary)
                }
                Section {
                    Button("配种日期设为今天") {
                        breedingTime = Date().timeIntervalSince1970
                    }
                }
            }
            .modifier(Signature())
            .navigationTitle("母猪产期")
        }
        .navigationViewStyle(.stack)
    }
}

// 查询页：任意日期 + 114 天
struct QueryView: View {
    @State private var date = Date()

    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("输入日期")) {
                    DatePicker("日期", selection: $date, displayedComponents: .date)
                        .datePickerStyle(.graphical)
                }
                Section(header: Text("\(Gestation.days)天后是")) {
                    Text(Gestation.format(Gestation.dueDate(from: date)))
                        .font(.title2.bold())
                        .foregroundColor(.pink)
                }
            }
            .modifier(Signature())
            .navigationTitle("日期查询")
        }
        .navigationViewStyle(.stack)
    }
}
