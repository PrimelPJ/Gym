import SwiftUI
import SceneKit

struct LegacyBodyHeatmapView: UIViewRepresentable {
    var scores: [MuscleGroup: Int]
    var onTap: (MuscleGroup) -> Void

    func makeUIView(context: Context) -> SCNView {
        let view = SCNView()
        view.scene = SCNScene()
        view.allowsCameraControl = true
        view.backgroundColor = UIColor.clear

        // Capsule placeholder
        let capsule = SCNCapsule(capRadius: 0.3, height: 1.6)
        let material = SCNMaterial()
        material.diffuse.contents = UIColor.systemBlue
        capsule.firstMaterial = material

        let node = SCNNode(geometry: capsule)
        node.name = "body"
        view.scene?.rootNode.addChildNode(node)

        // Camera
        let camera = SCNCamera()
        let cameraNode = SCNNode()
        cameraNode.camera = camera
        cameraNode.position = SCNVector3(0, 0, 3)
        view.scene?.rootNode.addChildNode(cameraNode)

        // Tap gesture
        let tap = UITapGestureRecognizer(target: context.coordinator, action: #selector(Coordinator.handleTap(_:)))
        view.addGestureRecognizer(tap)
        context.coordinator.view = view

        return view
    }

    func updateUIView(_ uiView: SCNView, context: Context) {}

    func makeCoordinator() -> Coordinator {
        Coordinator(onTap: onTap)
    }

    final class Coordinator: NSObject {
        var onTap: (MuscleGroup) -> Void
        weak var view: SCNView?

        init(onTap: @escaping (MuscleGroup) -> Void) {
            self.onTap = onTap
        }

        @objc func handleTap(_ gesture: UITapGestureRecognizer) {
            // For now, always open chest (until we add real body regions)
            onTap(.chest)
        }
    }
}
