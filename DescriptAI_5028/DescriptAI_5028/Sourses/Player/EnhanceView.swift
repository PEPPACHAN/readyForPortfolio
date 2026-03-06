






import SwiftUI

struct EnhanceOption: Identifiable {
    let id = UUID()
    let title: String
    let description: String
    var isEnabled: Bool = false
}

struct EnhanceView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var options: [EnhanceOption] = [
        EnhanceOption(title: "Remove filler words", description: "Cleans up \"um\", \"uh\", \"like\" and similar", isEnabled: false),
        EnhanceOption(title: "Minimize extended pauses", description: "Cuts silences over 2-3 seconds", isEnabled: false),
        EnhanceOption(title: "Limit the repetition of words", description: "Removes repeated words or phrases", isEnabled: false),
        EnhanceOption(title: "Diminish background noise", description: "Softens ambient sounds and distractions", isEnabled: false),
        EnhanceOption(title: "Improve audio quality", description: "Enhances overall audio clarity and balance", isEnabled: false)
    ]
    
    let onEnhance: ([EnhanceOption]) -> Void
    
    var body: some View {
        VStack(spacing: 0) {

            Text("Enhance")
                .font(.system(size: 22, weight: .medium))
                .foregroundColor(.black)
                .padding(.top, 24)
                .padding(.bottom, 20)
            

            ScrollView {
                VStack(spacing: 8) {
                    ForEach($options) { $option in
                        EnhanceOptionRow(option: $option)
                            .frame(height: 85)
                            .padding(.horizontal)
                    }
                }
            }
            

            Button {
                onEnhance(options)
                dismiss()
            } label: {
                HStack(spacing: 8) {
                    Color.white
                        .frame(width: 20, height: 20)
                        .mask {
                            Image(.magicpen)
                                .resizable()
                                .frame(width: 20, height: 20)
                        }
                    
                    Text("Enhance")
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(.white)
                }
                .frame(maxWidth: .infinity)
                .frame(height: 56)
                .background(Color.accentColor)
                .cornerRadius(24)
            }
            .padding(.horizontal, 16)
            .padding(.top, 24)
            .padding(.bottom)
        }
        .frame(maxHeight: .infinity)
        .background(Color.white.ignoresSafeArea())
        .presentationDetents([.height(647)])
        .presentationDragIndicator(.visible)
        .presentationCornerRadius(40)
    }
}

struct EnhanceOptionRow: View {
    @Binding var option: EnhanceOption
    
    var body: some View {
        HStack(spacing: 8) {
            VStack(alignment: .leading, spacing: 8) {
                Text(option.title)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.durationFG)
                
                Text(option.description)
                    .font(.system(size: 15))
                    .foregroundColor(.durationFG)
                    .opacity(0.7)
                    .lineLimit(2)
                    .minimumScaleFactor(0.7)
            }
            .frame(width: 251, height: 61, alignment: .leading)
            
            Spacer()
            
            Toggle("", isOn: $option.isEnabled)
                .tint(.accentColor)
        }
        .padding(12)
        .background(Color.white)
        .overlay(
            RoundedRectangle(cornerRadius: 18)
                .stroke(Color.inactiveBorder, lineWidth: 1.25)
        )
        .cornerRadius(18)
        .shadow(color: .deleteBG, radius: 7, x: 0, y: 2)
    }
}

#Preview {
    EnhanceView(onEnhance: { _ in })
}

