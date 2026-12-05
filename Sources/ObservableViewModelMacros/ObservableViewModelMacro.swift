import SwiftSyntax
import SwiftSyntaxMacros

/// Generates dependency properties, an initializer, and `ViewModel` conformance.
public struct ObservableViewModelMacro {

    static func dependencyNames(of node: AttributeSyntax) throws -> [String] {
        guard let arguments = node.arguments?.as(LabeledExprListSyntax.self) else { return [] }
        return try arguments.map { argument in
            guard let keyPath = argument.expression.as(KeyPathExprSyntax.self),
                  let last = keyPath.components.last,
                  let property = last.component.as(KeyPathPropertyComponentSyntax.self)
            else {
                throw MacroError(
                    "@ObservableViewModel takes key paths, such as \\.someUseCase.",
                    id: "badKeyPath"
                )
            }
            return property.declName.baseName.text
        }
    }

    static func checkPreconditions(_ declaration: some DeclGroupSyntax) throws -> String {
        guard declaration.is(ClassDeclSyntax.self) else {
            throw MacroError("@ObservableViewModel requires a class.", id: "notAClass")
        }
        guard declaration.statedActor != nil else {
            throw MacroError(
                """
                @ObservableViewModel requires a global actor attribute on this class. \
                Add @ViewModelActor or another global actor.
                """,
                id: "missingActor"
            )
        }
        guard declaration.hasAttribute("Observable") else {
            throw MacroError(
                """
                @ObservableViewModel requires @Observable on this class. \
                Add @Observable explicitly so it can track the state property.
                """,
                id: "missingObservable"
            )
        }
        guard let state = declaration.property(named: "state") else {
            throw MacroError(
                """
                @ObservableViewModel requires a state property whose type conforms to ViewState.
                Declare @MainActor var state: MyState without a default value.
                """,
                id: "missingState"
            )
        }
        guard state.hasAttribute("MainActor") else {
            throw MacroError(
                """
                The state property needs @MainActor. SwiftUI reads it from \
                body, and body cannot await.
                """,
                id: "stateNotOnMain"
            )
        }
        // A state default produces conflicting actor isolation in Swift's synthesized initializer.
        // The macro supplies the default through its generated initializer instead.
        guard state.bindings.allSatisfy({ $0.initializer == nil }) else {
            throw MacroError(
                """
                The state property must not have a default value. Write \
                @MainActor var state: MyState, and the macro writes \
                init(initialState: MyState = MyState()) for you.
                """,
                id: "stateHasDefault"
            )
        }
        guard let stateType = state.resolvedTypeName else {
            throw MacroError(
                "Write the type of state, as in @MainActor var state: MyState.",
                id: "unreadableStateType"
            )
        }
        return stateType
    }
}

extension ObservableViewModelMacro: MemberMacro {

    public static func expansion(
        of node: AttributeSyntax,
        providingMembersOf declaration: some DeclGroupSyntax,
        conformingTo protocols: [TypeSyntax],
        in context: some MacroExpansionContext
    ) throws -> [DeclSyntax] {
        let stateType = try checkPreconditions(declaration)

        guard declaration.declaredInitializers.isEmpty else {
            throw MacroError(
                """
                @ObservableViewModel generates the initializer. Remove the initializer from this class. \
                Pass starting state through MyViewModel(initialState: MyState(...)).
                """,
                id: "declaredInitializer"
            )
        }

        // Macro expansion cannot resolve dependency types, so generated properties use type inference.
        let dependencies = try dependencyNames(of: node).map { name in
            "private let \(raw: name) = Container.shared.\(raw: name)()" as DeclSyntax
        }

        let initializer: DeclSyntax = """
            @MainActor init(initialState: \(raw: stateType) = \(raw: stateType)()) {
                self.state = initialState
            }
            """

        return dependencies + [initializer]
    }
}

extension ObservableViewModelMacro: ExtensionMacro {

    public static func expansion(
        of node: AttributeSyntax,
        attachedTo declaration: some DeclGroupSyntax,
        providingExtensionsOf type: some TypeSyntaxProtocol,
        conformingTo protocols: [TypeSyntax],
        in context: some MacroExpansionContext
    ) throws -> [ExtensionDeclSyntax] {
        guard !protocols.isEmpty else { return [] }
        return [try ExtensionDeclSyntax("extension \(raw: type.trimmedDescription): ViewModel {}")]
    }
}
