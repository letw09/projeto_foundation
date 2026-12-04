import SwiftUI

struct PecaImagemView: View {
    let url: URL
    var tag: String? = nil

    var body: some View {
        ZStack {

            VStack(alignment: .leading, spacing: 12) {
                AsyncImage(url: url) { phase in
                    switch phase {
                    case .empty:
                        ProgressView()

                    case .success(let image):
                        image
                            .resizable()
                            .scaledToFit()
                            .clipShape(RoundedRectangle(cornerRadius: 20))

                    case .failure:
                        ContentUnavailableView(
                            "Imagem indisponível",
                            systemImage: "photo",
                            description: Text("Não foi possível carregar esta foto.")
                        )

                    @unknown default:
                        EmptyView()
                    }
                }

                // A etiqueta aparece só nesta tela, logo abaixo da imagem.
                if let tag {
                    Text(tag)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 6)
                        .background(Color.gray.opacity(0.15))
                        .clipShape(Capsule())
                }
            }
            .padding(.horizontal, 24)
            .padding(.top, 24)
            // Mais espaço embaixo mantém a imagem um pouco acima do centro.
            .padding(.bottom, 80)
        }
        .navigationTitle("Peça")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                ShareLink(item: url)
            }
        }
    }
}
