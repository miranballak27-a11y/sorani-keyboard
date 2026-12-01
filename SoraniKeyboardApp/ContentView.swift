import SwiftUI

struct ContentView: View {
    @State private var testText: String = ""

    var body: some View {
        NavigationView {
            List {
                Section {
                    VStack(spacing: 12) {
                        Image("KeyboardPreview")
                            .resizable()
                            .scaledToFit()
                            .cornerRadius(12)
                            .shadow(color: .black.opacity(0.12), radius: 6, y: 2)

                        Text("کیبۆردی کوردی سۆرانی")
                            .font(.headline)
                        Text("Apple-style native Sorani Kurdish keyboard")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                    .padding(.vertical, 6)
                }

                Section(header: Text("چۆنیەتی چالاککردن • Setup")) {
                    Label("1. Open iPhone Settings", systemImage: "gear")
                    Label("2. Go to General → Keyboard → Keyboards", systemImage: "keyboard")
                    Label("3. Tap Add New Keyboard…", systemImage: "plus.circle")
                    Label("4. Select کوردی (سۆرانی)", systemImage: "checkmark.circle.fill")
                }

                Section(header: Text("تاقیکردنەوە • Test Keyboard")) {
                    TextField("لێرە بنووسە... / Type here...", text: $testText)
                        .environment(\.layoutDirection, .rightToLeft)
                        .padding(.vertical, 8)
                }
            }
            .navigationTitle("Sorani Keyboard")
        }
    }
}
