






import SwiftUI

struct DiagnoseDetail: View {
    
    @Environment(\.presentationMode) private var presentationMode
    @AppStorage("language") private var language = "en"
    @AppStorage("showBottomBar") private var showBar = true
    private let titleArr = ["Dark leaves", "Powdery mildew", "Gray mold", "Root rot", "Anthracnose", "Blackleg"]
    private let bodyArr = ["", " is one of the most common types of mycosis of indoor plants. The disease is caused by erysifid or powdery mildew microfungi. This is a group of widespread ectoparasites that live exclusively on the surface of above-ground parts", " on flowers is a common disease that often occurs with high air humidity, frequent rains, watering and poor ventilation, even in winter when flowers are covered with covering material. It affects leaves, stems, shoots and even buds.", " is a disease that attacks the roots of plants when the soil it is in remains too wet for a long period of time. Because the disease spreads through the soil, it can sometimes be difficult to control and often results in death.", " is an infection native to the tropics, and appeared in temperate latitudes relatively recently. Residents of Russia first encountered anthracnose in 1901, when it devastated cucumber and pumpkin beds in the Novgorod province. The scourge was described under the name \"bitter rot\", and took an \"honorable\" place in the list of the main enemies of open-ground crops. Where it still remains, despite all the tricks of agronomists and the achievements of the chemical industry.", " is a fungal disease that affects seedlings of vegetable and flower crops. The disease can manifest itself at different stages of development: when the plants have only cotyledon leaves or already several true leaves."]
    private let symptomsArr = ["", "White powdery coating on leaves, stems and flowers.", "Gray fluffy coating on leaves, stems and flowers, rotting of tissues.", "Root rot, wilting and yellowing of leaves.", "Brown spots on leaves with yellow border.", "Blackening and rotting of the base of the stem."]
    private let causesArr = ["", "High humidity, poor ventilation.", "Over-watering of the soil, high air humidity.", "Overwatering, poor drainage.", "High air humidity, contaminated soil.", "Over-watering of the soil, poor ventilation."]
    private let treatmentArr = ["", "Remove affected parts of the plant. Treat the plant with a soda solution (1 teaspoon per 1 liter of water) or special fungicides.", "Remove the affected parts of the plant. Treat the plant with fungicides, reduce watering and improve ventilation.", "Repot the plant in fresh soil with good drainage. Reduce watering and treat the roots with fungicides.", "Remove affected leaves. Treat the plant with copper-containing preparations or fungicides.", "Remove affected plants. Treat the soil with a solution of potassium permanganate or fungicides."]
    private let readingTimeArr = ["", "2 min", "2 min", "2 min", "3 min", "3 min"]
    
    var diagnoseIndex: Int
    private let screen = UIScreen.main.bounds
    
    var body: some View {
        if diagnoseIndex == 0 {
            DarkLeavesDetail()
        } else {
            VStack {
                Image(titleArr[diagnoseIndex])
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .frame(width: screen.width-32)
                    .overlay(alignment: .bottomLeading, content: {
                        HStack(spacing: 12) {
                            HStack(spacing: 8) {
                                Image("Clock Circle")
                                Text(readingTimeArr[diagnoseIndex])
                                    .font(.custom("Geologica", size: 12))
                                    .fontWeight(.light)
                                    .foregroundStyle(Color(red: 56/255, green: 147/255, blue: 83/255))
                            }
                            .padding(.vertical, 6)
                            .padding(.horizontal, 10)
                            .background(Color(red: 234/255, green: 247/255, blue: 234/255))
                            .cornerRadius(39)
                            
                            HStack(spacing: 8) {
                                Image("Stethoscope")
                                Text("Diagnose")
                                    .font(.custom("Geologica", size: 12))
                                    .fontWeight(.light)
                                    .foregroundStyle(Color(red: 56/255, green: 147/255, blue: 83/255))
                            }
                            .padding(.vertical, 6)
                            .padding(.horizontal, 10)
                            .background(Color(red: 234/255, green: 247/255, blue: 234/255))
                            .cornerRadius(39)
                            
                        }
                        .padding([.leading, .bottom], 10)
                    })
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
                    .padding(.top, Int(screen.height) != 667 ? screen.height/7.28: 60)
                    .overlay(alignment: .top, content: {
                        Text("Plant Up".changeLocale(lang: language))
                            .font(.custom("Geologica", size: 18))
                            .fontWeight(.bold)
                            .foregroundStyle(.white)
                            .frame(maxWidth: .infinity)
                            .overlay(alignment: .leading, content: {
                                HStack {
                                    Image("BackArrow")
                                    Text("Back")
                                        .font(.custom("Geologica", size: 18))
                                        .fontWeight(.medium)
                                        .foregroundStyle(Color(red: 32/255, green: 69/255, blue: 83/255))
                                }
                                .padding(4)
                                .padding(.trailing, 6)
                                .background {
                                    Color.white
                                }
                                .cornerRadius(42)
                                .onTapGesture {
                                    presentationMode.wrappedValue.dismiss()
                                }
                            })
                            .overlay(alignment: .trailing) {
                                Image("trashbin")
                                
                            }
                            .padding(.top, Int(screen.height) != 667 ? 60: 10)
                            .padding(.horizontal, 17)
                        
                    })
                    .overlay(alignment: .top) {
                        Rectangle()
                            .foregroundStyle(.white)
                            .overlay {
                                ScrollView {
                                    VStack(spacing: 0) {
                                        VStack(spacing: 0) {
                                            Text(titleArr[diagnoseIndex])
                                                .font(.custom("Geologica", size: 18))
                                                .fontWeight(.medium)
                                                .padding(.bottom, 24)
                                            
                                            Group {
                                                HStack {
                                                    Text(titleArr[diagnoseIndex])
                                                        .font(.custom("Geologica", size: 14))
                                                        .fontWeight(.medium) +
                                                    
                                                    Text(bodyArr[diagnoseIndex])
                                                        .font(.custom("Geologica", size: 14))
                                                        .fontWeight(.light)
                                                }
                                            }
                                            .frame(maxWidth: .infinity, alignment: .leading)
                                            .padding(.bottom, 30)
                                            
                                            Group {
                                                VStack(alignment: .leading, spacing: 16) {
                                                    if #available(iOS 17.0, *) {
                                                        Text("Symptoms: ")
                                                            .font(.custom("Geologica", size: 14))
                                                            .fontWeight(.light)
                                                            .foregroundStyle(Color(red: 56/255, green: 147/255, blue: 83/255)) +
                                                        Text(symptomsArr[diagnoseIndex])
                                                            .font(.custom("Geologica", size: 14))
                                                            .fontWeight(.light)
                                                    } else {
                                                        Text("**Symptoms:** "+symptomsArr[diagnoseIndex])
                                                            .font(.custom("Geologica", size: 14))
                                                            .fontWeight(.light)
                                                    }
                                                    
                                                    if #available(iOS 17.0, *) {
                                                        Text("Causes: ")
                                                            .font(.custom("Geologica", size: 14))
                                                            .fontWeight(.light)
                                                            .foregroundStyle(Color(red: 56/255, green: 147/255, blue: 83/255)) +
                                                        Text(causesArr[diagnoseIndex])
                                                            .font(.custom("Geologica", size: 14))
                                                            .fontWeight(.light)
                                                    } else {
                                                        Text("**Causes:** "+causesArr[diagnoseIndex])
                                                            .font(.custom("Geologica", size: 14))
                                                            .fontWeight(.light)
                                                    }
                                                    
                                                    if #available(iOS 17.0, *) {
                                                        Text("Treatment: ")
                                                            .font(.custom("Geologica", size: 14))
                                                            .fontWeight(.light)
                                                            .foregroundStyle(Color(red: 56/255, green: 147/255, blue: 83/255)) +
                                                        Text(treatmentArr[diagnoseIndex])
                                                            .font(.custom("Geologica", size: 14))
                                                            .fontWeight(.light)
                                                    } else {
                                                        Text("**Treatment:** "+treatmentArr[diagnoseIndex])
                                                            .font(.custom("Geologica", size: 14))
                                                            .fontWeight(.light)
                                                    }
                                                    
                                                    
                                                }
                                            }
                                            .padding(.bottom, 4)
                                            
                                        }
                                        .padding(.top, 20)
                                        .padding(.horizontal)
                                        
                                        HStack(spacing: 1) {
                                            Image("diagnoseDetail")
                                            
                                            VStack(spacing: 0) {
                                                Text("Prevention")
                                                    .font(.custom("Geologica", size: 14))
                                                    .fontWeight(.medium)
                                                    .padding(.bottom, 11)
                                                
                                                Text("Prevention is the best way to protect plants from diseases:")
                                                    .font(.custom("Geologica", size: 14))
                                                    .fontWeight(.light)
                                                    .foregroundStyle(Color(red: 56/255, green: 147/255, blue: 83/255))
                                                    .padding(.bottom, 14)
                                                
                                                Text(
                                                    "- follow the watering regime, avoid over-wetting the soil;\n - provide plants with good ventilation, especially in winter;\n - regularly inspect plants for symptoms of diseases;\n - use high-quality soil and replant   plants in a timely manner;\n - remove fallen leaves and flowers to prevent the development of fungi."
                                                )
                                                .font(.custom("Geologica", size: 14))
                                                .fontWeight(.light)
                                                
                                            }
                                            
                                        }
                                        .padding(.trailing)
                                        
                                    }
                                    .padding(.bottom, 100)
                                    
                                }
                                .foregroundStyle(Color(red: 32/255, green: 69/255, blue: 83/255))
                            }
                            .clipShape(RoundedCorner(radius: 35, corners: [.topLeft, .topRight]))
                            .frame(width: screen.width, height: screen.height/1.59)
                            .padding(.top, screen.height/2.7)
                            .ignoresSafeArea()
                    }
                
            }
            .navigationBarBackButtonHidden()
            .frame(width: screen.width, height: screen.height)
            .background(Color(red: 56/255, green: 147/255, blue: 83/255))
            .onAppear {
                withAnimation(.spring(duration: 0.2)) {
                    showBar = false
                }
            }
            .onDisappear {
                withAnimation(.spring(duration: 0.2)) {
                    showBar = true
                }
            }
        }
    }
}


#Preview {
    Diagnose()
}
