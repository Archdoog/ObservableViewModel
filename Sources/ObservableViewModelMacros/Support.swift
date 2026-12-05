import SwiftSyntax
import SwiftDiagnostics

struct MacroError: Error, DiagnosticMessage {
    let message: String
    let diagnosticID: MessageID
    let severity: DiagnosticSeverity = .error

    init(_ message: String, id: String) {
        self.message = message
        self.diagnosticID = MessageID(domain: "ObservableViewModel", id: id)
    }
}

// Macro expansion cannot resolve attribute types. Treat unrecognized attributes as possible global actors.
private let nonIsolationAttributes: Set<String> = [
    "Observable", "ObservableViewModel", "Inject", "Sendable", "unchecked",
    "retroactive", "available", "objc", "objcMembers", "nonobjc", "inlinable",
    "usableFromInline", "frozen", "discardableResult", "dynamicMemberLookup",
    "preconcurrency", "propertyWrapper", "resultBuilder", "warn_unqualified_access"
]

extension DeclGroupSyntax {

    var attributeNames: [String] {
        attributes.compactMap { attribute in
            guard case .attribute(let attribute) = attribute else { return nil }
            return attribute.attributeName.trimmedDescription
        }
    }

    var statedActor: String? {
        attributeNames.first { !nonIsolationAttributes.contains($0) }
    }

    func hasAttribute(_ name: String) -> Bool {
        attributeNames.contains(name)
    }

    var declaredInitializers: [InitializerDeclSyntax] {
        memberBlock.members.compactMap { $0.decl.as(InitializerDeclSyntax.self) }
    }

    func property(named name: String) -> VariableDeclSyntax? {
        memberBlock.members
            .compactMap { $0.decl.as(VariableDeclSyntax.self) }
            .first { declaration in
                declaration.bindings.contains { binding in
                    binding.pattern.as(IdentifierPatternSyntax.self)?.identifier.text == name
                }
            }
    }
}

extension VariableDeclSyntax {

    func hasAttribute(_ name: String) -> Bool {
        attributes.contains { attribute in
            guard case .attribute(let attribute) = attribute else { return false }
            return attribute.attributeName.trimmedDescription == name
        }
    }

    var resolvedTypeName: String? {
        guard let binding = bindings.first else { return nil }
        if let annotation = binding.typeAnnotation {
            return annotation.type.trimmedDescription
        }
        guard let call = binding.initializer?.value.as(FunctionCallExprSyntax.self),
              let callee = call.calledExpression.as(DeclReferenceExprSyntax.self)
        else { return nil }
        return callee.baseName.text
    }
}
