import SwiftUI

struct SearchBarView: View {
    @Binding var text: String
    let onSubmit: () -> Void
    let onLocationTap: () -> Void

    var body: some View {
        HStack(spacing: 12) {
            HStack(spacing: 10) {
                Image(systemName: "magnifyingglass")
                    .foregroundStyle(.white.opacity(0.8))

                TextField("Search city", text: $text)
                    .textInputAutocapitalization(.words)
                    .autocorrectionDisabled()
                    .submitLabel(.search)
                    .onSubmit(onSubmit)
                    .foregroundStyle(.white)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 14)
            .background(.white.opacity(0.16), in: Capsule())

            Button(action: onLocationTap) {
                Image(systemName: "location.fill")
                    .font(.headline)
                    .foregroundStyle(.white)
                    .frame(width: 48, height: 48)
                    .background(.white.opacity(0.16), in: Circle())
            }
            .buttonStyle(.plain)
        }
    }
}
