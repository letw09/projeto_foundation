import SwiftUI
import Notion

struct EstiloDetailView: View {
    let estilo: NotionEstilos

    // Duas listas separadas: uma de peças e outra de referências.
    @State private var fotosPecas: [URL]
    @State private var fotosReferencias: [URL]

    // Esses booleanos dizem se a tela cheia está aberta ou não.
    @State private var mostrarTodasPecas = false
    @State private var mostrarTodasReferencias = false

    init(estilo: NotionEstilos) {
        self.estilo = estilo
        _fotosPecas = State(initialValue: estilo.pecas.flatMap(\.imagePecas))
        _fotosReferencias = State(initialValue: estilo.referencia)
    }

    var body: some View {
        // Usamos List porque o gesto de arrastar (swipeActions) funciona nela.
        // Com .listStyle(.plain) ela continua com cara de tela rolável comum.
        List {
            // Capa: primeira foto de referência com o nome do estilo em cima.
            EstiloCapaView(nome: estilo.nome, url: estilo.referencia.first)
                .listRowInsets(EdgeInsets())
                .listRowSeparator(.hidden)

            SecaoFotos(
                titulo: "Peças relacionadas",
                fotos: Array(fotosPecas.prefix(4)), // aqui mostramos só as 4 primeiras
                mensagemVazia: "Nenhuma peça cadastrada."
            )
            // Arrastar da direita para a esquerda revela o botão do lado direito.
            .swipeActions(edge: .trailing) {
                Button {
                    mostrarTodasPecas = true
                } label: {
                    Text("Ver mais")
                        .font(.caption)
                        .foregroundStyle(.black)
                }
                .tint(.white)
            }
            .listRowInsets(EdgeInsets())
            .listRowSeparator(.hidden)

            SecaoFotos(
                titulo: "Referências",
                fotos: Array(fotosReferencias.prefix(4)),
                mensagemVazia: "Nenhuma referência cadastrada."
            )
            .swipeActions(edge: .trailing) {
                Button {
                    mostrarTodasReferencias = true
                }label: {
                    Text("Ver mais")
                            .font(.caption)
                            .foregroundStyle(.black)
                }
                .tint(.white)
            }
            .listRowInsets(EdgeInsets())
            .listRowSeparator(.hidden)
        }
        .listStyle(.plain)
        .navigationTitle(estilo.nome)
        .navigationBarTitleDisplayMode(.large)
        // Cada booleano abre a sua tela completa.
        .navigationDestination(isPresented: $mostrarTodasPecas) {
            TodasFotosView(titulo: "Peças relacionadas", fotos: fotosPecas)
        }
        .navigationDestination(isPresented: $mostrarTodasReferencias) {
            TodasFotosView(titulo: "Referências", fotos: fotosReferencias)
        }
        .task(id: estilo.id) {
            // Recarrega se os dados do Notion tiverem mudado.
            fotosPecas = estilo.pecas.flatMap(\.imagePecas)
            fotosReferencias = estilo.referencia
        }
    }
}

// MARK: - Capa do estilo

private struct EstiloCapaView: View {
    let nome: String
    let url: URL?

    var body: some View {
        ZStack {
            if let url = url {
                AsyncImage(url: url) { phase in
                    switch phase {
                    case .empty:
                        ProgressView()
                    case .success(let image):
                        image
                            .resizable()
                            .scaledToFill()
                    case .failure:
                        imagemPadrao
                    @unknown default:
                        EmptyView()
                    }
                }
            } else {
                imagemPadrao
            }
        }
        .frame(maxWidth: .infinity, minHeight: 220, maxHeight: 220)
        .clipped()
        // overlay coloca o texto em cima da imagem sem empurrar nada.
        
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .padding(.horizontal)
        .padding(.top, 8)
    }

    private var imagemPadrao: some View {
        Image(systemName: "photo")
            .font(.system(size: 40))
            .foregroundStyle(.secondary)
    }
}

// MARK: - Bloco com título e 4 fotos

private struct SecaoFotos: View {
    let titulo: String
    let fotos: [URL]
    let mensagemVazia: String

    private let colunas = [GridItem(.flexible()), GridItem(.flexible())]

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(titulo)
                .font(.headline)
                .padding(.horizontal)

            if fotos.isEmpty {
                Text(mensagemVazia)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .padding(.horizontal)
            } else {
                LazyVGrid(columns: colunas, spacing: 12) {
                    ForEach(fotos, id: \.self) { url in
                        FotoCard(url: url)
                    }
                }
                .padding(.horizontal)
            }
        }
        .padding(.vertical, 12)
    }
}

// MARK: - Card de uma foto (reaproveitado nas duas seções)

private struct FotoCard: View {
    let url: URL
    var altura: CGFloat = 120
    
    var body: some View {
        AsyncImage(url: url) { phase in
            switch phase {
            case .empty:
                ProgressView()
            case .success(let image):
                image
                    .resizable()
                    .scaledToFill()
            case .failure:
                Image(systemName: "photo")
                    .font(.title2)
                    .foregroundStyle(.secondary)
            @unknown default:
                EmptyView()
            }
        }
        .frame(maxWidth: .infinity, minHeight: altura, maxHeight: altura)
        .clipped()
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}

// MARK: - Tela com todas as fotos de um bloco

private struct TodasFotosView: View {
    let titulo: String
    let fotos: [URL]

    private let colunas = [GridItem(.flexible()), GridItem(.flexible())]

    var body: some View {
        ScrollView {
            if fotos.isEmpty {
                ContentUnavailableView(
                    "Sem fotos",
                    systemImage: "photo",
                    description: Text("Não há fotos para mostrar aqui.")
                )
                .padding(.top, 40)
            } else {
                LazyVGrid(columns: colunas, spacing: 12) {
                    ForEach(fotos, id: \.self) { url in
                        FotoCard(url: url, altura: 220)
                    }
                }
                .padding()
            }
        }
        .navigationTitle(titulo)
        .navigationBarTitleDisplayMode(.inline)
    }
}
