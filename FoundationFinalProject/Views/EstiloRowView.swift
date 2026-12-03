import SwiftUI
import Notion

struct EstiloRowView: View {
    let estilo: NotionEstilos
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
                // .first pega a primeira foto da lista (pode não haver nenhuma).
                EstiloCover(cover: estilo.referencia.first)
                Text(estilo.nome)
                .font(.footnote)
                .fontWeight(.regular)
                
                
            }
            .frame(maxWidth: .infinity, alignment: .leading)
                }
                    
                }
        
