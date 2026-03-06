






import SwiftUI

struct DeleteConfirmationView: View {
    @Environment(\.dismiss) private var dismiss
    let onDelete: () -> Void
    
    var body: some View {
        VStack(spacing: 0) {

            Text("Delete file?")
                .font(.system(size: 22, weight: .semibold))
                .foregroundColor(.black)
                .padding(.top, 24)
                .padding(.bottom, 8)
            

            Text("This action cannot be undone.")
                .font(.system(size: 16))
                .foregroundColor(.gray)
                .padding(.bottom, 24)
            

            VStack(spacing: 12) {

                Button {
                    dismiss()
                } label: {
                    HStack(spacing: 12) {
                        Image(.arrowBack)
                            .frame(width: 44, height: 44)
                            .background(Color.circleBG)
                            .clipShape(RoundedRectangle(cornerRadius: 14))
                            .padding(.leading, 4)
                        
                        Text("Cancel")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(.black)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .frame(height: 52)
                    .background(Color.white)
                    .overlay(
                        RoundedRectangle(cornerRadius: 18)
                            .stroke(Color.inactiveBorder, lineWidth: 1.25)
                    )
                    .cornerRadius(18)
                    .shadow(color: .black.opacity(0.05), radius: 7, x: 0, y: 2)
                }
                

                Button {
                    onDelete()
                    dismiss()
                } label: {
                    HStack(spacing: 12) {
                        Image(.trashRed)
                            .frame(width: 44, height: 44)
                            .background(Color.deleteBG)
                            .clipShape(RoundedRectangle(cornerRadius: 14))
                            .padding(.leading, 4)
                        
                        Text("Delete")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(.black)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .frame(height: 52)
                    .background(Color.white)
                    .overlay(
                        RoundedRectangle(cornerRadius: 18)
                            .stroke(Color.inactiveBorder, lineWidth: 1.25)
                    )
                    .cornerRadius(18)
                    .shadow(color: .black.opacity(0.05), radius: 7, x: 0, y: 2)
                }
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 24)
        }
        .frame(maxHeight: .infinity)
        .background(Color.white.ignoresSafeArea())
        .presentationDetents([.height(260)])
        .presentationDragIndicator(.visible)
        .presentationCornerRadius(40)
    }
}

#Preview {
    DeleteConfirmationView(onDelete: {})
}

