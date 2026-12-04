import SwiftUI
import Notion

// Junta a URL da foto com a tag que aparece embaixo dela.
// Nas referências a tag fica nil, então nenhuma etiqueta é desenhada.
private struct FotoItem: Identifiable, Hashable {
    let url: URL
    let tag: String?

    var id: URL { url }
}

struct EstiloDetailView: View {
    let estilo: NotionEstilos

    // Duas listas separadas: uma de peças e outra de referências.
    @State private var fotosPecas: [FotoItem]
    @State private var fotosReferencias: [FotoItem]

    // Esses booleanos dizem se a tela cheia está aberta ou não.
    @State private var mostrarTodasPecas = false
    @State private var mostrarTodasReferencias = false

    // Guarda a foto tocada (URL + tag). Quando deixa de ser nil, o PecaImagemView é empilhado.
    @State private var fotoSelecionada: FotoItem?

    init(estilo: NotionEstilos) {
        self.estilo = estilo
        _fotosPecas = State(initialValue: Self.fotosDasPecas(estilo.pecas))
        _fotosReferencias = State(initialValue: Self.fotosDasReferencias(estilo.referencia))
    }

    // Transforma cada imagem de uma peça em um FotoItem com a tag do tipo.
    private static func fotosDasPecas(_ pecas: [NotionPecas]) -> [FotoItem] {
        pecas.flatMap { peca in
            peca.imagePecas.map { url in
                FotoItem(url: url, tag: peca.tipo?.nomeAmigavel)
            }
        }
    }

    // Referências não têm tipo, então entram sem tag.
    private static func fotosDasReferencias(_ urls: [URL]) -> [FotoItem] {
        urls.map { FotoItem(url: $0, tag: nil) }
    }

    var body: some View {
        List {
            EstiloCapaView(nome: estilo.nome, url: estilo.referencia.first)
                .listRowInsets(EdgeInsets())
                .listRowSeparator(.hidden)

            SecaoFotos(
                titulo: "Peças relacionadas",
                fotos: Array(fotosPecas.prefix(4)),
                mensagemVazia: "Nenhuma peça cadastrada.",
                fotoSelecionada: $fotoSelecionada
            )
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
                mensagemVazia: "Nenhuma referência cadastrada.",
                fotoSelecionada: $fotoSelecionada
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
        .scrollContentBackground(.hidden)
        .navigationTitle(estilo.nome)
        .navigationBarTitleDisplayMode(.large)
        .navigationDestination(isPresented: $mostrarTodasPecas) {
            TodasFotosView(
                titulo: "Peças relacionadas",
                fotos: fotosPecas,
                fotoSelecionada: $fotoSelecionada
            )
        }
        .navigationDestination(isPresented: $mostrarTodasReferencias) {
            TodasFotosView(
                titulo: "Referências",
                fotos: fotosReferencias,
                fotoSelecionada: $fotoSelecionada
            )
        }
        .navigationDestination(item: $fotoSelecionada) { foto in
            PecaImagemView(url: foto.url, tag: foto.tag)
        }
        .task(id: estilo.id) {
            fotosPecas = Self.fotosDasPecas(estilo.pecas)
            fotosReferencias = Self.fotosDasReferencias(estilo.referencia)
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
        .clipped().clipShape(RoundedRectangle(cornerRadius: 16))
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
    let fotos: [FotoItem]
    let mensagemVazia: String
    @Binding var fotoSelecionada: FotoItem?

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
                    ForEach(fotos) { foto in
                        Button {
                            fotoSelecionada = foto
                        } label: {
                            FotoCard(url: foto.url)
                        }
                        .buttonStyle(.plain)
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
    let fotos: [FotoItem]
    @Binding var fotoSelecionada: FotoItem?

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
                    ForEach(fotos) { foto in
                        Button {
                            fotoSelecionada = foto
                        } label: {
                            FotoCard(url: foto.url, altura: 220)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding()
            }
        }
        .navigationTitle(titulo)
        .navigationBarTitleDisplayMode(.inline)
    }
}
