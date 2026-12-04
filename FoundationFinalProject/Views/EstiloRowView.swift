import SwiftUI
import Notion

struct EstiloRowView: View {
    let estilo: NotionEstilos
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
                EstiloCover(cover: estilo.referencia.first)
                Text(estilo.nome)
                .font(.title3)
                .fontWeight(.medium)
                .foregroundStyle(.black)
                
                
            }
            .frame(maxWidth: .infinity, alignment: .leading)
                }
                    
                }
        
