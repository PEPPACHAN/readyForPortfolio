






import SwiftUI

struct PhotoEditing: View {
    @Environment(\.presentationMode) private var presentationMode
    @State var page: Page = .generated
    @State var image: String
    @State private var isEdit = false
    @State private var isEditAppear = false
    @State private var isCanvas = false
    @State private var isBar = false
    @State private var currentPath = Path()
    @State private var lastPath = Path()
    @State private var drawnPoints: [CGPoint] = []
    
    private let screen = UIScreen.main.bounds
    
    var body: some View {
        VStack {
            Image(image)
                .resizable()
                .aspectRatio(contentMode: .fit)
                .overlay {
                    Canvas { context, size in
                        if !currentPath.isEmpty {
                            context.fill(currentPath, with: .color(Color.purple.opacity(0.5)))
                        } else {
                            context.fill(lastPath, with: .color(Color.purple.opacity(0.5)))
                        }
                    }
                }
                .gesture(
                    DragGesture(minimumDistance: 0)
                        .onChanged { value in
                            if isCanvas {
                                if currentPath.isEmpty {
                                    currentPath.move(to: value.location)
                                    drawnPoints = [value.location]
                                } else {
                                    currentPath.addLine(to: value.location)
                                    drawnPoints.append(value.location)
                                }
                            }
                        }
                        .onEnded { _ in
                            if isCanvas {
                                lastPath = currentPath
                                currentPath = Path()
                                sendToAI(drawnPoints)
                            }
                        }
                )
                .frame(width: screen.width-50, height: screen.height/2.135)
                .position(x: screen.midX, y: screen.midY/1.4)
            
            if page == .generated {
                HStack {
                    Spacer()
                    
                    VStack(spacing: 2) {
                        Image("edit")
                            .padding(8)
                            .background(isEditAppear ? Color(red: 0.55, green: 0.3, blue: 0.98): Color(red: 0.3, green: 0.3, blue: 0.3))
                            .clipShape(Circle())
                        
                        Text("Edit")
                            .font(.system(size: 12, weight: .medium))
                            .foregroundStyle(.white)
                        
                    }
                    .onTapGesture {
                        isEdit.toggle()
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                            withAnimation(.spring(duration: 0.2)) {
                                isEditAppear.toggle()
                                isCanvas = false
                            }
                        }
                    }
                    
                    Spacer()
                    
                    VStack(spacing: 2) {
                        Image("profile")
                            .padding(8)
                            .background(Color(red: 0.3, green: 0.3, blue: 0.3))
                            .clipShape(Circle())
                        
                        Text("Try on")
                            .font(.system(size: 12, weight: .medium))
                            .foregroundStyle(.white)
                    }
                    
                    Spacer()
                    
                    VStack(spacing: 2) {
                        Image("receive-square")
                            .padding(8)
                            .background(Color(red: 0.3, green: 0.3, blue: 0.3))
                            .clipShape(Circle())
                        
                        Text("Save")
                            .font(.system(size: 12, weight: .medium))
                            .foregroundStyle(.white)
                    }
                    
                    Spacer()
                    
                    VStack(spacing: 2) {
                        Image("share")
                            .padding(8)
                            .background(Color(red: 0.3, green: 0.3, blue: 0.3))
                            .clipShape(Circle())
                        
                        Text("Share")
                            .font(.system(size: 12, weight: .medium))
                            .foregroundStyle(.white)
                    }
                    
                    Spacer()
                    
                }
                .frame(width: screen.width-76)
                .padding(.vertical, 12)
                .background(Color(red: 0.16, green: 0.16, blue: 0.17))
                .cornerRadius(50)
                .overlay(alignment: .topLeading) {
                    HStack(spacing: 15) {
                        HStack(spacing: 10) {
                            Image("eraser")
                            Text("Eraser")
                        }
                        .padding(10)
                        .background(isCanvas ? Color(red: 0.55, green: 0.3, blue: 0.98): Color(red: 0.16, green: 0.16, blue: 0.17))
                        .cornerRadius(40)
                        .onTapGesture {
                            withAnimation(.easeInOut(duration: 0.2)) {
                                isCanvas.toggle()
                            }
                        }

                        HStack(spacing: 10) {
                            Image("add-circle")
                            Text("Add promt")
                        }
                        .padding(10)
                        .background(Color(red: 0.16, green: 0.16, blue: 0.17))
                        .cornerRadius(40)
                        
                    }
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(.white)
                    .offset(y: -50)
                    .opacity(isEditAppear ? 1: 0)
                    
                }
                .position(x: screen.midX, y: screen.maxY/3)
                .opacity(isBar ? 0: 1)
                
            }
        }
        .frame(width: screen.width, height: screen.height)
        .background(Color(red: 0.09, green: 0.09, blue: 0.1))
        .navigationBarBackButtonHidden()
        .toolbar {
            ToolbarItem(placement: .topBarLeading) {
                Image("arrow-left")
                    .onTapGesture {
                        presentationMode.wrappedValue.dismiss()
                    }
            }
            
            ToolbarItem(placement: .principal) {
                Text("Tattoo")
                    .font(.system(size: 20, weight: .medium))
                    .foregroundStyle(.white)
            }
            
        }
        
    }
}

extension PhotoEditing {
    enum Page {
        case generated
        case edit
    }
    
    private func sendToAI(_ points: [CGPoint]) {
        guard !points.isEmpty else { return }
        

        print("Отправка области в ИИ: \(points)")
    }
}

#Preview {
    ContentView()
}
