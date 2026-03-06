






import SwiftUI

struct Generation: View {
    
    private let screen = UIScreen.main.bounds
    private let styles = ["No style", "Gothic Text", "Realism", "Geometric", "Japanese", "Minimalist", "Pop Art", "Horror", "New School", "Graffiti", "Keith Haring", "Chicano"]
    
    @AppStorage("isFirstAppear") private var isFirstAppear = true
    @Binding var prompt: String
    @State private var selectedStyle = "No style"
    @Binding var isLoading: Bool
    @FocusState private var promptFocus
    
    var body: some View {
        VStack {
            Rectangle()
                .clipShape(RoundedCorner(radius: 24, corners: [.bottomLeft, .bottomRight]))
                .frame(maxWidth: .infinity)
                .frame(height: screen.height/1.9)
                .foregroundStyle(Color(red: 0.12, green: 0.12, blue: 0.13))
                .ignoresSafeArea()
                .onTapGesture {
                    promptFocus = false
                }
                .overlay(alignment: .top) {
                    Rectangle()
                        .frame(width: screen.width-50, height: Int(screen.height) != 667 ? screen.height/6: 80)
                        .foregroundStyle(Color(red: 0.19, green: 0.19, blue: 0.21))
                        .cornerRadius(15)
                        .overlay {
                            if #available(iOS 16.0, *) {
                                TextEditor(text: $prompt)
                                    .frame(width: screen.width-72, height: Int(screen.height) != 667 ? screen.height/6: 80)
                                    .foregroundColor(Color(red: 0.88, green: 0.88, blue: 0.88))
                                    .background(Color.clear)
                                    .focused($promptFocus)
                                    .scrollContentBackground(.hidden)
                                    .cornerRadius(15)
                            } else {
                                TextEditor(text: $prompt)
                                    .frame(width: screen.width-72, height: Int(screen.height) != 667 ? screen.height/6: 80)
                                    .foregroundColor(Color(red: 0.88, green: 0.88, blue: 0.88))
                                    .background(Color.clear)
                                    .focused($promptFocus)
                                    .cornerRadius(15)
                            }
                        }
                        .overlay(alignment: .topLeading, content: {
                            if prompt.isEmpty {
                                Text("Write a description of the tattoo")
                                    .padding(.leading, 14)
                                    .padding(.top, 12)
                                    .foregroundColor(Color(red: 0.34, green: 0.34, blue: 0.34))
                            }
                        })
                        .overlay(alignment: .bottomTrailing) {
                            Text("\(prompt.count)/1000")
                                .padding(.trailing, 14)
                                .padding(.bottom, 9)
                                .foregroundColor(Color(red: 0.34, green: 0.34, blue: 0.34))
                        }
                        .padding(.horizontal, 27)
                        .padding(.top, Int(screen.height) != 667 ? 110: 60)
                    
                }
                .overlay(alignment: .bottom, content: {
                    VStack {
                        HStack {
                            Text("Select style")
                                .font(.system(size: 18, weight: .semibold))
                                .foregroundStyle(.white)
                                .padding(.horizontal, 27)
                            Spacer()
                        }
                        if #available(iOS 16.0, *) {                            ScrollView(.horizontal) {
                            HStack {
                                ForEach(styles, id: \.self) { item in
                                    VStack(spacing: 4) {
                                        Image(item)
                                            .resizable()
                                            .frame(width: 76, height: 76)
                                            .cornerRadius(10)
                                            .overlay(content: {
                                                RoundedRectangle(cornerRadius: 10)
                                                    .inset(by: 1)
                                                    .stroke(selectedStyle == item ? Color(red: 0.55, green: 0.3, blue: 0.98): Color.clear, lineWidth: 2)
                                            })
                                        Text(item)
                                            .font(.system(size: 14, weight: .medium))
                                            .foregroundStyle(.white)
                                    }
                                    .onTapGesture {
                                        withAnimation(.easeInOut(duration: 0.2)) {
                                            selectedStyle = item
                                        }
                                    }
                                }
                            }
                            .padding(.horizontal, 27)
                        }
                        .scrollIndicators(.hidden)
                        .frame(maxWidth: .infinity)
                        .padding(.bottom, 10)
                            
                        } else {
                            ScrollView(.horizontal) {
                                HStack {
                                    ForEach(styles, id: \.self) { item in
                                        VStack(spacing: 4) {
                                            Image(item)
                                                .resizable()
                                                .frame(width: 76, height: 76)
                                                .cornerRadius(10)
                                                .overlay(content: {
                                                    RoundedRectangle(cornerRadius: 10)
                                                        .inset(by: 1)
                                                        .stroke(selectedStyle == item ? Color(red: 0.55, green: 0.3, blue: 0.98): Color.clear, lineWidth: 2)
                                                })
                                            Text(item)
                                                .font(.system(size: 14, weight: .medium))
                                                .foregroundStyle(.white)
                                        }
                                        .onTapGesture {
                                            withAnimation(.easeInOut(duration: 0.2)) {
                                                selectedStyle = item
                                            }
                                        }
                                    }
                                }
                                .padding(.horizontal, 27)
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.bottom, 10)
                            
                        }
                        
                        HStack {
                            Spacer()
                            
                            Button {
                                withAnimation(.easeInOut(duration: 0.2)) {
                                    promptFocus = false
                                    selectedStyle = styles.randomElement() ?? "No style"
                                }
                            } label: {
                                Text("Random")
                                    .padding(.vertical, 8)
                                    .padding(.horizontal, 24)
                                    .font(.system(size: 14, weight: .medium))
                                    .foregroundStyle(.black)
                                    .background(Color.white)
                                    .cornerRadius(20)
                                    .padding(.bottom, 14)
                                    .padding(.trailing, 26)
                            }
                        }

                    }
                    .onTapGesture {
                        promptFocus = false
                    }
                    .frame(maxWidth: .infinity)
                })
                .position(x: screen.maxX/2, y: screen.minY+screen.height/4)
            
            Text("Create")
                .disabled(prompt.isEmpty)
                .font(.system(size: 18, weight: .medium))
                .foregroundStyle(!prompt.isEmpty ? .black: Color(red: 0.67, green: 0.68, blue: 0.69))
                .padding(.vertical, 14)
                .padding(.horizontal, 64)
                .background(.white)
                .cornerRadius(31)
                .padding(.bottom, Int(screen.height) != 667 ? screen.height/2.4: screen.height/2.5)
                .onTapGesture {
                    if !prompt.isEmpty {

                        promptFocus = false
                        isLoading = true
                    }
                }
                        
        }
        .frame(width: screen.width, height: screen.height)
        .background(Color(red: 0.09, green: 0.09, blue: 0.1))
        .onTapGesture {
            promptFocus = false
        }

    }
}

#Preview {
    ContentView()
}
