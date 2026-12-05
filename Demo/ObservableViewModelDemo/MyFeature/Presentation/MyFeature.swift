import SwiftUI
import ObservableViewModel

struct MyFeature: View {

    @State private var viewModel = MyFeatureViewModel()

    var body: some View {
        VStack(spacing: 16) {
            Text(viewModel.state.something)
                .font(.largeTitle)
                .fontWeight(.bold)

            Button("Generate") {
                viewModel.generate()
            }
            .font(.title)
            .fontWeight(.bold)
        }
        .padding()
        .animation(.default, value: viewModel.state)
        .observe(on: viewModel)
        .navigationTitle("Demo App")
        .navigationSubtitle("ObservableViewModel")
    }
}

#Preview {
    MyFeature()
}
