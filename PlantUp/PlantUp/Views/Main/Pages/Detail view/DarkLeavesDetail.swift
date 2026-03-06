






import SwiftUI

struct DarkLeavesDetail: View {
    
    @Environment(\.presentationMode) private var presentationMode
    @AppStorage("language") private var language = "en"
    @AppStorage("showBottomBar") private var showBar = true
    
    private let titleListArr = ["1. Under or over watering", "2. Dry air", "3. Lack of nutrients", "4. Excessive lighting", "5. Incorrect temperature", "6. Diseases and pests"]
    private let reasonsArr = ["plants lack moisture, which is why leaves start to deteriorate and turn brown. Or, on the contrary, the flower gets too much water.", "Low air humidity can cause the tips of the leaves to dry out and brown spots to appear. This is especially true in winter when the heating is on.", "lack of micro- and `macroelements in the soil can cause brown spots on the leaves. This happens especially often when there is a long absence of fertilizing.", "Leaves are burned by direct sunlight.", "Too high or low a temperature can negatively affect the condition of plants and cause brown spots to appear on the leaves.", "The plant is infected with a fungus or has become a victim of pests."]
    private let solutionArr = ["set a comfortable watering schedule for the plant, do not do it too often or rarely. If the flower needs drainage, do it.", "Do not place the pot near a radiator or in direct sunlight. Do not forget to spray.", "regularly fertilize the plants with complex fertilizers containing all the necessary elements. Do not forget about the manufacturer's recommendations for dosage.", "Move the plant to a place where the rays will not damage it, or create diffused lighting.", "Avoid sudden changes in temperature and drafts, they negatively affect the health of plants.", "Try to find the cause of the disease, carefully examine the flower, add spraying with protective agents to regular care, for example, Purshat biospray against insects for indoor plants is suitable here."]
    
    private let screen = UIScreen.main.bounds
    
    var body: some View {
        VStack {
            Image("Dark leaves")
                .resizable()
                .aspectRatio(contentMode: .fit)
                .frame(width: screen.width-32)
                .overlay(alignment: .bottomLeading, content: {
                    HStack(spacing: 12) {
                        HStack(spacing: 8) {
                            Image("Clock Circle")
                            Text("5 min")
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
                                        Text("Dark leaves")
                                            .font(.custom("Geologica", size: 18))
                                            .fontWeight(.medium)
                                            .padding(.bottom, 24)
                                        
                                        Text(
                                            "Houseplants not only add coziness to your home, but are also living creatures that require proper care. One of the common problems that plant lovers face is the appearance of brown spots on the leaves. This may be a sign of various care violations. In this article, we will look at the main causes of brown spots on the leaves and methods for eliminating them."
                                        )
                                        .font(.custom("Geologica", size: 14))
                                        .fontWeight(.light)
                                        .padding(.horizontal)
                                        .padding(.bottom, 30)
                                        
                                        Group {
                                            ForEach(0..<titleListArr.count) { index in
                                                HStack(spacing: 0) {
                                                    VStack(alignment: .leading, spacing: 16) {
                                                        Text(titleListArr[index])
                                                            .font(.custom("Geologica", size: 14))
                                                            .fontWeight(.medium)
                                                        
                                                        if #available(iOS 17.0, *) {
                                                            Text("Reason: ")
                                                                .font(.custom("Geologica", size: 14))
                                                                .fontWeight(.light)
                                                                .foregroundStyle(Color(red: 56/255, green: 147/255, blue: 83/255)) +
                                                            
                                                            Text(
                                                                reasonsArr[index]
                                                            )
                                                            .font(.custom("Geologica", size: 14))
                                                            .fontWeight(.light)
                                                            
                                                        } else {
                                                            Text(
                                                                "**Reason:** "+reasonsArr[index]
                                                            )
                                                            .font(.custom("Geologica", size: 14))
                                                            .fontWeight(.light)
                                                        }
                                                        
                                                        if #available(iOS 17.0, *) {
                                                            Text("Solution: ")
                                                                .font(.custom("Geologica", size: 14))
                                                                .fontWeight(.light)
                                                                .foregroundStyle(Color(red: 56/255, green: 147/255, blue: 83/255)) +
                                                            
                                                            Text(
                                                                solutionArr[index]
                                                            )
                                                            .font(.custom("Geologica", size: 14))
                                                            .fontWeight(.light)
                                                            
                                                        } else {
                                                            Text("**Solution:** "+solutionArr[index])
                                                                .font(.custom("Geologica", size: 14))
                                                                .fontWeight(.light)
                                                        }
                                                        
                                                    }
                                                    
                                                    Image(index == 2 ? "DarkLeavesObj": "")
                                                    
                                                }
                                                .padding(.bottom, 30)
                                                .padding(.leading)
                                                .padding(.trailing, index == 2 ? -5 : 16)
                                                .padding(.trailing, index > 2 ? 16: 0)
                                                
                                            }
                                        }
                                        .padding(.bottom, 4)
                                        
                                    }
                                    .padding(.top, 20)
                                                              
                                }
                                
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


#Preview {
    DarkLeavesDetail()
}
