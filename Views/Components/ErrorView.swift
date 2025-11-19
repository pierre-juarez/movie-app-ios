//
//  ErrorView.swift
//  MovieApp
//
//  Created by Pierre Juarez U. on 19/11/25.
//
    
import SwiftUI

struct ErrorView: View {
    let message: String
    let retryAction: () -> Void
    
    var body: some View {
        VStack(spacing: 24) {
            // Icon with background
            ZStack {
                Circle()
                    .fill(Color.orange.opacity(0.1))
                    .frame(width: 100, height: 100)
                
                Image(systemName: "exclamationmark.triangle")
                    .font(.system(size: 40))
                    .foregroundStyle(.orange)
            }
            
            // Text content
            VStack(spacing: 8) {
                Text("¡Algo salió mal!")
                    .font(.title2)
                    .fontWeight(.bold)
                
                Text(message)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 20)
            }
            
            // Retry button
            Button {
                retryAction()
            } label: {
                Label("Reintentar", systemImage: "arrow.clockwise")
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .padding(.horizontal, 24)
                    .padding(.vertical, 12)
            }
            .buttonStyle(.borderedProminent)
            .tint(.blue)
        }
        .padding(40)
    }
}

#Preview {
    ErrorView(message: "No se pudo conectar al servidor. Verifica tu conexión a internet.") {
        print("Retry tapped")
    }
}
