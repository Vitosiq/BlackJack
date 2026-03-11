import SwiftUI

struct ChangeNameVIew: View {
    @Binding var isPresented: Bool
    @Binding var cityName: String
    let onSave: (String) -> Void
    @FocusState private var isTextFieldFocused: Bool
    
    var body: some View {
        ZStack {
            Color.black.opacity(0.5)
                .ignoresSafeArea()
                .onTapGesture {
                    isTextFieldFocused = false
                }

            VStack(spacing: 20) {
                HStack {
                    Spacer()
                    Button(action: {
                        dismissAlert()
                    }) {
                        Image("close")
                            .resizable()
                            .scaledToFit()
                            .frame(width: 40, height: 40)
                    }
                }

                VStack() {
                    Text("Name City")
                        .font(.system(size: 24, weight: .bold))
                        .foregroundColor(.white)
                    TextField("City Name", text: $cityName)
                        .font(.system(size: 16))
                        .foregroundColor(.white)
                        .padding()
                        .background(
                            Color.white.opacity(0.1)
                        )
                        .cornerRadius(12)
                        .focused($isTextFieldFocused)
                        .padding(.horizontal)
                        .onChange(of: cityName) { newValue in
                            if newValue.count > 10 {
                                cityName = String(newValue.prefix(10))
                            }
                        }
                    Button(action: {
                        onSave(cityName)
                        isPresented = false
                    }) {
                        Text("Save")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(.white)
                            .frame(width: 130)
                            .frame(height: 50)
                            .background(Color.red)
                            .cornerRadius(12)
                    }
                    .padding(.horizontal)
                }
                .offset(y: -20)
            }            .background(Color.box)
            .cornerRadius(20)
            .overlay(
                RoundedRectangle(cornerRadius: 20)
                    .stroke(Color.gray, lineWidth: 2)
            )
            .padding(.horizontal)
        }
        .transition(.opacity.combined(with: .scale))
    }
    
    private func dismissAlert() {
        withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
            isPresented = false
        }
    }
}
