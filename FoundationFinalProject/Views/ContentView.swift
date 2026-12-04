import SwiftUI
import Notion

struct ContentView: View {
    
    @State var estilos: [NotionEstilos] = []
    
    let bearerToken = ProcessInfo.processInfo.environment["BEARER_TOKEN"]!
    
    var body: some View {
        
        NavigationStack {
            ScrollView {
                VStack(spacing: 0) {
                    // Cabeçalho: título roxo e ícone de pasta do lado direito.
                    HStack {
                        Text("Estilos")
                            .font(.system(size: 30, weight: .bold))
                            .foregroundStyle(Color(red: 0.29, green: 0.11, blue: 0.36))

                        Spacer()

                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 70)

                    // Grade com duas colunas, igual à referência.
                    LazyVGrid(columns: [
                        GridItem(.flexible(), spacing: 15),
                        GridItem(.flexible(), spacing: 15)
                    ], spacing: 15) {
                        ForEach(estilos) { estilo in
                            NavigationLink {
                                EstiloDetailView(estilo: estilo)
                            } label: {
                                EstiloRowView(estilo: estilo)
                            }
                            .buttonStyle(.automatic)
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 60)
                }
            }
            .task {
                do {
                    let client = NotionClient(
                        bearerToken: bearerToken
                    )
                    self.estilos = try await client.fetchPages(ofType: NotionEstilos.self)
                } catch {
                    print(error)
                }
                
            }
        }
    }
}

#Preview {
    ContentView()
}
