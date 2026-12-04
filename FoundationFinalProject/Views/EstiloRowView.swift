import SwiftUI
import Notion

struct EstiloRowView: View {
    let estilo: NotionEstilos

    var body: some View {
        // A foto é a base. Em cima dela vêm a camada escura e o nome do estilo.
        AsyncImage(url: estilo.referencia.first) { phase in
            switch phase {
            case .empty:
                Color.gray.opacity(0.2)
            case .success(let image):
                image
                    .resizable()
                    .scaledToFill()
            case .failure:
                Color.gray.opacity(0.2)
                Image(systemName: "photo")
                    .font(.title2)
                    .foregroundStyle(.white)
            @unknown default:
                Color.gray.opacity(0.2)
            }
        }
        .frame(height: 120)
        .clipped()
        // Essa camada escura deixa o texto branco legível sobre qualquer foto.
        .overlay {
            Color.black.opacity(0.35)
        }
        // alignment: .top prende o texto no topo do cartão.
        .overlay(alignment: .top) {
            Text(estilo.nome)
                .font(.system(size: 17, weight: .semibold))
                .foregroundStyle(.white)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 8)
                .padding(.top, 18)
        }
        .clipShape(RoundedRectangle(cornerRadius: 14))
    }
}
