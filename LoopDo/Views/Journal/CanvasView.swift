import SwiftUI
import PencilKit

struct CanvasView: UIViewRepresentable {
    @Binding var drawing: Data

    func makeUIView(context: Context) -> PKCanvasView {
        let canvas = PKCanvasView()
        canvas.drawingPolicy = .anyInput
        canvas.tool = PKInkingTool(.pen, color: UIColor(Color.accent), width: 3)
        canvas.backgroundColor = .clear
        if !drawing.isEmpty, let pkDrawing = try? PKDrawing(data: drawing) {
            canvas.drawing = pkDrawing
        }
        canvas.delegate = context.coordinator
        return canvas
    }

    func updateUIView(_ uiView: PKCanvasView, context: Context) {
        if !drawing.isEmpty, let pkDrawing = try? PKDrawing(data: drawing) {
            if pkDrawing != uiView.drawing {
                uiView.drawing = pkDrawing
            }
        }
    }

    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }

    final class Coordinator: NSObject, PKCanvasViewDelegate {
        let parent: CanvasView
        init(_ parent: CanvasView) { self.parent = parent }

        func canvasViewDrawingDidChange(_ canvasView: PKCanvasView) {
            parent.drawing = canvasView.drawing.dataRepresentation()
        }
    }
}
